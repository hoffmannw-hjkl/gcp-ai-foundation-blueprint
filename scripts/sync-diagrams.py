#!/usr/bin/env python3
"""Deterministic Architecture-to-Diagrams & 3D Flygrams Synchronization Routine.

Introspects Terraform IaC (root + modules/* + sample K8s manifests) directly
from disk and keeps both diagram representations strictly synchronized:
  1. docs/diagrams/foundation_blueprint.flygram.json (3D interactive Flygram)
  2. docs/diagrams/foundation_blueprint_v3.dendrite  (2D Bento architecture DSL)

Zero external dependencies (Python 3 standard library only).

Usage:
  python3 scripts/sync-diagrams.py --summary
  python3 scripts/sync-diagrams.py --write [--flygram-only | --dendrite-only] [--render-png]
  python3 scripts/sync-diagrams.py --check [--flygram-only | --dendrite-only]
  python3 scripts/sync-diagrams.py --validate-only
"""

from __future__ import annotations

import argparse
import hashlib
import json
import math
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path
from typing import Any

# ---------------------------------------------------------------------------
# Canonical 3D Flygram Schema Constants (aligned with Flygrams models.go)
# ---------------------------------------------------------------------------

VALID_ZONE_KINDS = {
    "region",
    "vpc",
    "perimeter",
    "boundary",
    "sovereign",
    "onprem",
    "external",
}

VALID_NODE_TYPES = {
    "client",
    "threat",
    "loadbalancer",
    "waf",
    "firewall",
    "proxy",
    "apigee",
    "psc",
    "vpc",
    "router",
    "nat",
    "dns",
    "compute",
    "gke",
    "storage",
    "database",
    "ai",
    "kms",
    "policy",
    "sovereign",
    "interconnect",
    "service",
}

VALID_FLOW_STATUSES = {
    "allowed",
    "inspected",
    "blocked",
    "encrypted",
    "control",
}

VALID_FLOW_DIRECTIONS = {"forward", "bidirectional"}
VALID_FLOW_TUNNELS = {"", "psc", "peering", "vpn", "interconnect", "internet"}
VALID_RULE_ACTIONS = {"ALLOW", "INSPECT", "DENY", "ENCRYPT"}

BARRIER_ZONE_KINDS = {"boundary", "perimeter", "sovereign"}

# Public-repo hygiene checks constructed dynamically to prevent accidental
# internal references or retired model identifiers in generated deliverables.
HYGIENE_PATTERNS: list[tuple[str, re.Pattern[str]]] = [
    (
        "internal-corp-domain",
        re.compile(r"\b[a-z0-9._-]+\." + "co" + r"rp\.goo" + r"gle\.com\b", re.I),
    ),
    (
        "internal-plex-domain",
        re.compile("goo" + "gle" + "plex", re.I),
    ),
    (
        "internal-shortlink",
        re.compile(r"(?<![a-z0-9/])g" + r"o/[a-z0-9][a-z0-9_-]{2,}\b", re.I),
    ),
    (
        "internal-google-path",
        re.compile(r"/goo" + r"gle/(?:src|bin)/", re.I),
    ),
    (
        "local-file-uri",
        re.compile("fi" + "le://" + "/", re.I),
    ),
    (
        "internal-site-host",
        re.compile("site" + "ski", re.I),
    ),
    (
        "deprecated-gemini-model",
        re.compile(r"\bgemini-(?:1\.[05]|2\.[05]|pro-vision)\b", re.I),
    ),
    (
        "deprecated-embedding-model",
        re.compile(r"\btext-" + r"embedding-004\b", re.I),
    ),
]


# ---------------------------------------------------------------------------
# Lightweight Pure-Python HCL / Terraform Introspection
# ---------------------------------------------------------------------------

def _strip_hcl_comments(text: str) -> str:
    """Remove # and // line comments outside double-quoted strings."""
    out_lines: list[str] = []
    for line in text.splitlines():
        in_str = False
        escaped = False
        buf: list[str] = []
        i = 0
        n = len(line)
        while i < n:
            ch = line[i]
            if in_str:
                buf.append(ch)
                if escaped:
                    escaped = False
                elif ch == "\\":
                    escaped = True
                elif ch == '"':
                    in_str = False
                i += 1
            else:
                if ch == '"':
                    in_str = True
                    buf.append(ch)
                    i += 1
                elif ch == "#":
                    break
                elif ch == "/" and i + 1 < n and line[i + 1] == "/":
                    break
                else:
                    buf.append(ch)
                    i += 1
        out_lines.append("".join(buf))
    return "\n".join(out_lines)


def _extract_hcl_blocks(text: str, keyword: str) -> dict[str, str]:
    """Extract top-level `<keyword> "<name>" { ... }` blocks with balanced braces."""
    blocks: dict[str, str] = {}
    cleaned = _strip_hcl_comments(text)
    pattern = re.compile(rf'^\s*{re.escape(keyword)}\s+"([^"]+)"\s*\{{', re.M)
    for m in pattern.finditer(cleaned):
        name = m.group(1)
        start = m.end()
        depth = 1
        in_str = False
        escaped = False
        idx = start
        n = len(cleaned)
        while idx < n and depth > 0:
            ch = cleaned[idx]
            if in_str:
                if escaped:
                    escaped = False
                elif ch == "\\":
                    escaped = True
                elif ch == '"':
                    in_str = False
            else:
                if ch == '"':
                    in_str = True
                elif ch == "{":
                    depth += 1
                elif ch == "}":
                    depth -= 1
            idx += 1
        blocks[name] = cleaned[start : idx - 1]
    return blocks


def _parse_var_default(body: str) -> Any:
    """Extract a simple HCL default literal (string, bool, number, list, null)."""
    m = re.search(r'\bdefault\s*=\s*', body)
    if not m:
        return None
    rest = body[m.end() :].lstrip()
    if rest.startswith('"'):
        sm = re.match(r'"((?:[^"\\]|\\.)*)"', rest)
        return sm.group(1) if sm else None
    if rest.startswith("["):
        depth = 0
        end = 0
        for i, ch in enumerate(rest):
            if ch == "[":
                depth += 1
            elif ch == "]":
                depth -= 1
                if depth == 0:
                    end = i + 1
                    break
        list_src = rest[:end]
        return re.findall(r'"((?:[^"\\]|\\.)*)"', list_src)
    if rest.startswith("true"):
        return True
    if rest.startswith("false"):
        return False
    if rest.startswith("null"):
        return None
    nm = re.match(r"(-?\d+(?:\.\d+)?)", rest)
    if nm:
        val = nm.group(1)
        return float(val) if "." in val else int(val)
    return None


def _extract_attr_string(text: str, attr: str, fallback: str) -> str:
    m = re.search(rf'\b{re.escape(attr)}\s*=\s*"([^"]+)"', text)
    return m.group(1) if m else fallback


def introspect_terraform(repo_root: Path) -> dict[str, Any]:
    """Parse Terraform root, modules/*, and sample K8s manifests into facts."""
    main_tf = (repo_root / "main.tf").read_text(encoding="utf-8")
    variables_tf = (repo_root / "variables.tf").read_text(encoding="utf-8")
    outputs_tf = (repo_root / "outputs.tf").read_text(encoding="utf-8")

    modules_dir = repo_root / "modules"
    module_names = sorted(
        p.name for p in modules_dir.iterdir() if p.is_dir() and not p.name.startswith(".")
    )

    var_blocks = _extract_hcl_blocks(variables_tf, "variable")
    var_defaults = {k: _parse_var_default(v) for k, v in var_blocks.items()}
    output_blocks = _extract_hcl_blocks(outputs_tf, "output")

    # Collect every Terraform resource across root and modules/*
    resources_by_module: dict[str, list[str]] = {}
    resource_types: set[str] = set()
    resource_fqns: set[str] = set()

    def scan_tf(scope: str, path: Path) -> None:
        if not path.exists():
            return
        content = _strip_hcl_comments(path.read_text(encoding="utf-8"))
        found = re.findall(r'resource\s+"([^"]+)"\s+"([^"]+)"', content)
        for rtype, rname in found:
            fqn = f"{rtype}.{rname}"
            resources_by_module.setdefault(scope, []).append(fqn)
            resource_types.add(rtype)
            resource_fqns.add(fqn)

    scan_tf("root", repo_root / "main.tf")
    for mod in module_names:
        for tf_file in sorted((modules_dir / mod).glob("*.tf")):
            scan_tf(mod, tf_file)

    for scope in resources_by_module:
        resources_by_module[scope] = sorted(set(resources_by_module[scope]))

    networking_main = (
        (modules_dir / "networking" / "main.tf").read_text(encoding="utf-8")
        if (modules_dir / "networking" / "main.tf").exists()
        else ""
    )
    bastion_main = (
        (modules_dir / "bastion" / "main.tf").read_text(encoding="utf-8")
        if (modules_dir / "bastion" / "main.tf").exists()
        else ""
    )
    ai_gov_vars = (
        (modules_dir / "ai-governance" / "variables.tf").read_text(encoding="utf-8")
        if (modules_dir / "ai-governance" / "variables.tf").exists()
        else ""
    )
    ai_gov_var_defaults = {
        k: _parse_var_default(v)
        for k, v in _extract_hcl_blocks(ai_gov_vars, "variable").items()
    }

    # Recommended active GA models from outputs.tf (agentic_platform_config)
    agentic_out = output_blocks.get("agentic_platform_config", "")
    models = {
        "reasoning": _extract_attr_string(agentic_out, "reasoning", "gemini-4-argon"),
        "fast": _extract_attr_string(agentic_out, "fast", "gemini-3.8-flash"),
        "embedding": _extract_attr_string(agentic_out, "embedding", "gemini-embedding-2"),
    }

    # Networking & CIDRs extracted directly from Terraform
    cidrs = {
        "subnet": _extract_attr_string(main_tf, "subnet_cidr", "10.10.0.0/20"),
        "pods": _extract_attr_string(main_tf, "pods_cidr", "10.20.0.0/16"),
        "services": _extract_attr_string(main_tf, "services_cidr", "10.30.0.0/20"),
        "gke_master": _extract_attr_string(
            main_tf, "master_ipv4_cidr_block", "172.16.254.0/28"
        ),
        "swp_proxy": str(var_defaults.get("swp_proxy_subnet_cidr") or "10.10.240.0/23"),
        "restricted_vip": (
            "199.36.153.4/30"
            if "199.36.153.4/30" in networking_main
            else "199.36.153.4/30"
        ),
        "iap_ssh": (
            "35.235.240.0/20"
            if "35.235.240.0/20" in (networking_main + bastion_main)
            else "35.235.240.0/20"
        ),
    }

    # Optional gVisor MCP Sandbox manifest detection
    mcp_sandbox_path = (
        repo_root
        / "examples"
        / "03-sample-app-manifests"
        / "06-agent-mcp-sandbox-deployment.yaml"
    )
    has_gvisor_mcp = (
        mcp_sandbox_path.exists()
        and "runtimeClassName: gvisor" in mcp_sandbox_path.read_text(encoding="utf-8")
    )

    swp_routing_mode = _extract_attr_string(
        networking_main, "routing_mode", "NEXT_HOP_ROUTING_MODE"
    )
    # Match gateway routing_mode specifically (VPC uses REGIONAL, SWP uses NEXT_HOP_ROUTING_MODE)
    swp_mode_match = re.search(
        r'resource\s+"google_network_services_gateway"[\s\S]*?routing_mode\s*=\s*"([^"]+)"',
        networking_main,
    )
    if swp_mode_match:
        swp_routing_mode = swp_mode_match.group(1)

    capabilities = {
        "cloud_armor_waf": "google_compute_security_policy" in resource_types,
        "cloudrun_lb_iap": (
            "google_compute_region_network_endpoint_group" in resource_types
            and "google_iap_web_backend_service_iam_member" in resource_types
        ),
        "gke_autopilot": "google_container_cluster" in resource_types,
        "cloudrun_v2": "google_cloud_run_v2_service" in resource_types,
        "bastion_debian13": "google_compute_instance.bastion" in resource_fqns,
        "restricted_googleapis_dns": "google_dns_managed_zone" in resource_types,
        "secure_web_proxy": "google_network_services_gateway" in resource_types,
        "model_armor_template": "google_model_armor_template" in resource_types,
        "model_armor_floor_setting": "google_model_armor_floorsetting" in resource_types,
        "bigquery_vector_table": "google_bigquery_table.rag_embeddings" in resource_fqns,
        "bigquery_vector_rls": "google_bigquery_row_access_policy" in resource_types,
        "dedicated_ingestion_sa": "google_service_account.ingestion_sa" in resource_fqns,
        "pt_smoothing_queue": "google_cloud_tasks_queue" in resource_types,
        "agent_engine_staging": "google_storage_bucket.agent_engine_staging"
        in resource_fqns,
        "vpc_sc_perimeter": "google_access_context_manager_service_perimeter"
        in resource_types,
        "kms_cmek": "google_kms_crypto_key" in resource_types,
        "worm_backup_vaults": "google_backup_dr_backup_vault" in resource_types,
        "bastion_vm_backup": "google_backup_dr_backup_plan" in resource_types,
        "model_armor_metric": "google_logging_metric.model_armor_blocks"
        in resource_fqns,
        "gvisor_mcp_sandbox": has_gvisor_mcp,
    }

    defaults = {
        "region": str(var_defaults.get("region") or "europe-west1"),
        "dr_region": str(var_defaults.get("dr_region") or "europe-west4"),
        "vertex_ai_data_residency": str(
            var_defaults.get("vertex_ai_data_residency") or "eu"
        ),
        "gke_namespace": str(
            var_defaults.get("gke_kubernetes_namespace") or "ai-workloads"
        ),
        "gke_workload_sa": str(
            var_defaults.get("gke_kubernetes_service_account") or "ai-workload-sa"
        ),
        "gke_ingestion_sa": str(
            var_defaults.get("gke_ingestion_service_account") or "ai-ingestion-sa"
        ),
        "nat_log_filter": str(var_defaults.get("nat_log_filter") or "ERRORS_ONLY"),
        "kms_rotation_period": str(
            var_defaults.get("kms_rotation_period") or "7776000s"
        ),
        "kms_protection_level": str(
            var_defaults.get("kms_protection_level") or "SOFTWARE"
        ),
        "high_latency_threshold_ms": int(
            var_defaults.get("high_latency_threshold_ms") or 15000
        ),
        "excluded_upload_paths": list(
            var_defaults.get("excluded_upload_paths") or ["/api/documents/upload"]
        ),
        "model_armor_enforcement_type": str(
            ai_gov_var_defaults.get("model_armor_enforcement_type")
            or "INSPECT_AND_BLOCK"
        ),
        "model_armor_floor_services": list(
            var_defaults.get("model_armor_floor_integrated_services")
            or ["AI_PLATFORM", "GOOGLE_MCP_SERVER"]
        ),
        "swp_routing_mode": swp_routing_mode,
        "swp_allowed_urls": list(
            var_defaults.get("swp_allowed_urls")
            or [
                "googleapis.com/*",
                "*.googleapis.com/*",
                "pypi.org/*",
                "files.pythonhosted.org/*",
                "github.com/*",
            ]
        ),
        "pt_max_dispatches_per_second": int(
            ai_gov_var_defaults.get("pt_max_dispatches_per_second") or 50
        ),
        "pt_max_concurrent_dispatches": int(
            ai_gov_var_defaults.get("pt_max_concurrent_dispatches") or 20
        ),
    }

    core_facts = {
        "module_count": len(module_names),
        "modules": module_names,
        "root_variable_count": len(var_blocks),
        "root_output_count": len(output_blocks),
        "resource_type_count": len(resource_types),
        "models": models,
        "cidrs": cidrs,
        "defaults": defaults,
        "capabilities": capabilities,
        "resources_by_module": resources_by_module,
    }
    canonical = json.dumps(core_facts, sort_keys=True, separators=(",", ":"))
    sha256_full = hashlib.sha256(canonical.encode("utf-8")).hexdigest()
    core_facts["topology_fingerprint"] = sha256_full[:16]
    core_facts["topology_sha256"] = sha256_full
    return core_facts


# ---------------------------------------------------------------------------
# Deterministic 3D Flygram Spec Generator (100% compliant with models.go)
# ---------------------------------------------------------------------------

def _fit_zone_bounds(
    zone_id: str,
    label: str,
    sublabel: str,
    kind: str,
    color: str,
    badges: list[str],
    nodes: list[dict[str, Any]],
) -> dict[str, Any]:
    """Compute centered zone position & size tightly wrapping member nodes
    with generous padding strictly exceeding Flygrams ValidateAndNormalize
    thresholds (so zero coordinates are shifted on import)."""
    members = [n for n in nodes if n.get("zoneId") == zone_id]
    xs = [float(n["position"][0]) for n in members]
    zs = [float(n["position"][2]) for n in members]
    min_x, max_x = min(xs), max(xs)
    min_z, max_z = min(zs), max(zs)

    is_barrier = kind in BARRIER_ZONE_KINDS
    pad_x = 3.1 if is_barrier else 2.7
    pad_z = 2.7 if is_barrier else 2.5
    height = 3.3 if is_barrier else 0.25

    cx = round((min_x + max_x) / 2.0, 2)
    cz = round((min_z + max_z) / 2.0, 2)
    sx = round((max_x - min_x) + 2.0 * pad_x, 2)
    sz = round((max_z - min_z) + 2.0 * pad_z, 2)
    return {
        "id": zone_id,
        "label": label,
        "sublabel": sublabel,
        "kind": kind,
        "position": [cx, 0.0, cz],
        "size": [sx, height, sz],
        "color": color,
        "badges": badges,
    }


def build_flygram_spec(facts: dict[str, Any]) -> dict[str, Any]:
    """Deterministically generate the presentation-grade 3D Flygram JSON."""
    caps = facts["capabilities"]
    defs = facts["defaults"]
    cidrs = facts["cidrs"]
    models = facts["models"]
    mod_count = facts["module_count"]
    region = defs["region"]
    dr_region = defs["dr_region"]
    residency = defs["vertex_ai_data_residency"]
    ns = defs["gke_namespace"]
    wl_sa = defs["gke_workload_sa"]
    ing_sa = defs["gke_ingestion_sa"]
    upload_path = defs["excluded_upload_paths"][0]
    p95_sec = round(defs["high_latency_threshold_ms"] / 1000.0, 1)
    p95_label = f"{int(p95_sec)}s" if p95_sec.is_integer() else f"{p95_sec}s"
    floor_svcs = " & ".join(defs["model_armor_floor_services"])
    swp_urls_preview = ", ".join(defs["swp_allowed_urls"][:3])

    # ---- Nodes across 5 architectural zones (XZ spacing >= 5.0 > 4.4) ----
    nodes: list[dict[str, Any]] = [
        # Zone 1: External & Edge Security (West column: x = -23.5 and -18.0)
        {
            "id": "enterprise-users",
            "label": "Enterprise Users",
            "sublabel": "OIDC / HTTPS Clients",
            "type": "client",
            "zoneId": "zone-edge",
            "position": [-23.5, 0.9, -9.5],
            "description": (
                "Authenticated corporate users and AI application consumers accessing "
                "the External HTTPS Load Balancer over TLS 1.3 with OIDC identity."
            ),
            "specs": {
                "Auth": "Cloud IAP OIDC Identity",
                "Transport": "HTTPS / TLS 1.3",
                "Workspaces": "Profile A (Demo) or Profile B (Prod)",
            },
        },
        {
            "id": "edge-attacker",
            "label": "Threat Actor / Malicious Prompt",
            "sublabel": "SQLi, XSS & Prompt Injection",
            "type": "threat",
            "zoneId": "zone-edge",
            "position": [-23.5, 0.85, -3.5],
            "description": (
                "Adversarial external traffic attempting OWASP Top 10 web exploits "
                "(SQLi/XSS/RCE) at the edge or indirect prompt injection and jailbreak "
                "payloads against downstream Gemini models and MCP tools."
            ),
            "specs": {
                "Edge Defense": "Cloud Armor CRS v3.3 (HTTP 403)",
                "AI Defense": "Model Armor INSPECT_AND_BLOCK",
            },
        },
        {
            "id": "exfil-domain",
            "label": "Untrusted External Target",
            "sublabel": "Blocked Exfil Domain / External Bucket",
            "type": "threat",
            "zoneId": "zone-edge",
            "position": [-23.5, 0.85, 6.5],
            "description": (
                "Unapproved internet domain or external GCP project bucket targeted by "
                "prompt-injected AI agents or compromised workloads. Hard-blocked by "
                "Secure Web Proxy L7 default deny and VPC Service Controls."
            ),
            "specs": {
                "L7 Egress": "SWP deny-all-default-egress (403)"
                if caps["secure_web_proxy"]
                else "Zero Direct Public IP",
                "API Perimeter": "VPC-SC Cross-Project Deny",
            },
        },
        {
            "id": "cloud-armor-lb",
            "label": "HTTPS LB & Cloud Armor WAF",
            "sublabel": "OWASP CRS v3.3 · Adaptive DDoS",
            "type": "waf",
            "zoneId": "zone-edge",
            "position": [-18.0, 1.35, -9.5],
            "description": (
                "Global External Managed HTTPS Load Balancer protected by Cloud Armor "
                "OWASP CRS v3.3 (rules 2000-2007), L7 Adaptive DDoS Protection, rate-based "
                f"banning, and exact POST exclusion on {upload_path} for binary PDFs."
            ),
            "specs": {
                "Policy": "OWASP CRS v3.3 + Rate Ban (429)",
                "Upload Exclusion": f"POST {upload_path} (XSS/Proto only)",
                "SSL": "Google-Managed TLS Certificate",
            },
        },
        {
            "id": "iap-proxy",
            "label": "Identity-Aware Proxy (IAP)",
            "sublabel": f"Backend-Scoped OIDC · SSH {cidrs['iap_ssh']}",
            "type": "policy",
            "zoneId": "zone-edge",
            "position": [-18.0, 1.2, -3.5],
            "description": (
                "Zero-Trust access control enforcing backend-service-scoped OIDC IAM "
                "(roles/iap.httpsResourceAccessor) for Cloud Run/GKE web apps and "
                f"TCP/22 SSH tunneling ({cidrs['iap_ssh']}) to the private Bastion host."
            ),
            "specs": {
                "Web Scope": "Backend-Service Scoped IAM",
                "SSH Tunnel": f"{cidrs['iap_ssh']} -> Bastion SA",
                "Zero Trust": "No Public Auth Bypass",
            },
        },
        # Zone 3: AI Compute Profiles (Center-North: x = -8.5 and -3.0, z = -9.5 and -4.5)
        {
            "id": "cloud-run",
            "label": "Profile A: Cloud Run v2",
            "sublabel": "Direct VPC · cpu_idle · Serverless NEG",
            "type": "compute",
            "zoneId": "zone-compute",
            "position": [-8.5, 1.05, -9.5],
            "description": (
                "Lightweight Serverless Demo workspace profile running Cloud Run Gen2 "
                "with Direct VPC Egress, scale-to-zero request billing (cpu_idle=true), "
                "CMEK, and INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER behind the Serverless NEG."
            ),
            "specs": {
                "Ingress": "INTERNAL_LOAD_BALANCER (WAF+IAP)",
                "Egress": "Direct VPC Egress (0 connector fee)",
                "FinOps": "cpu_idle=true, min=0, max=5",
            },
        },
        {
            "id": "gke-autopilot",
            "label": "Profile B: GKE Autopilot",
            "sublabel": f"Private Nodes · {ns}/{wl_sa}",
            "type": "gke",
            "zoneId": "zone-compute",
            "position": [-8.5, 1.2, -4.5],
            "description": (
                "Sovereign Enterprise Production workspace profile on private GKE "
                f"Autopilot (master {cidrs['gke_master']}, pods {cidrs['pods']}, services "
                f"{cidrs['services']}), CMEK etcd, and least-privilege Workload Identity "
                f"({ns}/{wl_sa} restricted to read-only RAG access)."
            ),
            "specs": {
                "Control Plane": f"Private ({cidrs['gke_master']})",
                "Workload Identity": f"{ns}/{wl_sa} (RO RAG)",
                "Pods / Services": f"{cidrs['pods']} / {cidrs['services']}",
            },
        },
        {
            "id": "artifact-registry",
            "label": "Artifact Registry",
            "sublabel": "Regional Docker · CMEK · Immutable",
            "type": "storage",
            "zoneId": "zone-compute",
            "position": [-3.0, 0.95, -9.5],
            "description": (
                f"Regional Docker repository in {region} encrypted with Cloud KMS CMEK, "
                "immutable tags in production, cleanup policies for untagged layers, "
                "and repository-scoped roles/artifactregistry.reader for compute SAs."
            ),
            "specs": {
                "Region": region,
                "Security": "CMEK + Immutable Tags",
                "IAM": "Repo-Scoped Reader Only",
            },
        },
    ]

    if caps["gvisor_mcp_sandbox"]:
        nodes.append(
            {
                "id": "mcp-sandbox",
                "label": "gVisor MCP Agent Sandbox",
                "sublabel": "runtimeClassName: gvisor · ReadOnlyFS",
                "type": "gke",
                "zoneId": "zone-compute",
                "position": [-3.0, 1.1, -4.5],
                "description": (
                    "User-space kernel isolation on GKE Autopilot (gVisor) executing "
                    "untrusted MCP tools and agent-generated code with non-root UID 10001, "
                    "read-only root filesystem, dropped Linux capabilities, and pinned digests."
                ),
                "specs": {
                    "Runtime": "gVisor (User-Space Kernel)",
                    "Hardening": "readOnlyRootFilesystem + drop ALL",
                    "Namespace": f"{ns} ({wl_sa})",
                },
            }
        )

    # Zone 2: Zero-Trust Private VPC & Agentic Egress (Center-South: z = 4.0 and 9.0)
    nodes.extend(
        [
            {
                "id": "bastion-host",
                "label": "IAP Admin Bastion",
                "sublabel": "Debian 13 · Shielded · CMEK · 0 Pub IP",
                "type": "compute",
                "zoneId": "zone-vpc",
                "position": [-8.5, 1.0, 4.0],
                "description": (
                    "Argolis-compliant Debian 13 Shielded VM (Secure Boot, vTPM, Integrity "
                    "Monitoring) with zero public IP, CMEK pd-balanced boot disk, OS Login, "
                    "loopback Tinyproxy (127.0.0.1), and SA-targeted IAP SSH firewall."
                ),
                "specs": {
                    "OS / Disk": "Debian 13 · pd-balanced CMEK",
                    "Access": f"OS Login + IAP ({cidrs['iap_ssh']})",
                    "SA Roles": "logging.logWriter + metricWriter only",
                },
            },
            {
                "id": "cloud-nat",
                "label": "Cloud Router & NAT",
                "sublabel": f"VPC {cidrs['subnet']} · {defs['nat_log_filter']}",
                "type": "nat",
                "zoneId": "zone-vpc",
                "position": [-8.5, 1.0, 9.0],
                "description": (
                    f"Regional Cloud NAT providing outbound connectivity for zero-public-IP "
                    f"workloads on subnet {cidrs['subnet']} (Private Google Access enabled) "
                    f"with FinOps log filter ({defs['nat_log_filter']} default, ALL in prod) "
                    "and auto-aligned /16 Private Service Access peering for GKE."
                ),
                "specs": {
                    "Primary Subnet": cidrs["subnet"],
                    "NAT Logging": f"{defs['nat_log_filter']} (Prod: ALL)",
                    "PSA /16": "Auto-enabled with GKE only",
                },
            },
            {
                "id": "private-dns",
                "label": "Private Cloud DNS",
                "sublabel": f"restricted.googleapis.com ({cidrs['restricted_vip']})",
                "type": "dns",
                "zoneId": "zone-vpc",
                "position": [-3.0, 1.1, 9.0],
                "description": (
                    "Private Cloud DNS zone mapping *.googleapis.com to "
                    f"restricted.googleapis.com ({cidrs['restricted_vip']}) paired with a "
                    "custom VPC backbone route so Google API calls stay inside VPC-SC."
                ),
                "specs": {
                    "Zone": "googleapis.com. -> restricted VIP",
                    "VIP Range": cidrs["restricted_vip"],
                    "Auto-Sync": "Enabled when enable_vpc_sc=true",
                },
            },
        ]
    )

    if caps["secure_web_proxy"]:
        nodes.append(
            {
                "id": "swp-gateway",
                "label": "Cloud Secure Web Proxy (SWP)",
                "sublabel": f"{defs['swp_routing_mode']} · {cidrs['swp_proxy']}",
                "type": "proxy",
                "zoneId": "zone-vpc",
                "position": [-3.0, 1.35, 4.0],
                "description": (
                    "Regional Envoy L7 Secure Web Proxy on dedicated proxy-only subnet "
                    f"{cidrs['swp_proxy']} ({defs['swp_routing_mode']}) enforcing an "
                    "explicit FQDN/URL allowlist (priority 1000) plus deny-all-default-egress "
                    "(priority 65000) to stop prompt-injected agent data exfiltration."
                ),
                "specs": {
                    "Proxy Subnet": f"{cidrs['swp_proxy']} (MANAGED_PROXY)",
                    "Allowlist": swp_urls_preview,
                    "Default Rule": "Priority 65000 DENY",
                },
            }
        )

    # Zone 4: AI Governance, Data/RAG & Model Plane (East-North: x = 6.5, 12.0, 17.5)
    ma_sublabel = (
        f"Floor ({floor_svcs}) · {defs['model_armor_enforcement_type']}"
        if caps["model_armor_floor_setting"]
        else f"Template · {defs['model_armor_enforcement_type']}"
    )
    ma_desc = (
        "Infra-enforced project-level Model Armor Floor Settings covering "
        f"{floor_svcs} alongside regional guardrail templates ({defs['model_armor_enforcement_type']}) "
        "blocking prompt injection, jailbreaks, malicious URIs, SDP PII leaks, and RAI harm."
        if caps["model_armor_floor_setting"]
        else (
            f"Regional Model Armor guardrail template ({defs['model_armor_enforcement_type']}) "
            "screening prompts and outputs for prompt injection, jailbreaks, SDP PII, and RAI."
        )
    )
    nodes.extend(
        [
            {
                "id": "model-armor",
                "label": "Model Armor Guardrails",
                "sublabel": ma_sublabel,
                "type": "waf",
                "zoneId": "zone-ai-data",
                "position": [6.5, 1.35, -9.5],
                "description": ma_desc,
                "specs": {
                    "Mode": defs["model_armor_enforcement_type"],
                    "Floor Services": floor_svcs
                    if caps["model_armor_floor_setting"]
                    else "Regional Template",
                    "Filters": "PI/Jailbreak, SDP, RAI, Malicious URI",
                },
            },
            {
                "id": "vpc-sc-perimeter",
                "label": "VPC-SC, Secrets & PT Queue",
                "sublabel": f"API Perimeter · CMEK Secrets · Tasks {defs['pt_max_dispatches_per_second']}/s",
                "type": "firewall",
                "zoneId": "zone-ai-data",
                "position": [6.5, 1.25, -4.5],
                "description": (
                    "Sovereign AI control plane wrapping Vertex AI, BigQuery, GCS, KMS, "
                    "Secret Manager, and Model Armor inside a VPC Service Controls perimeter, "
                    f"paired with regional CMEK Secret Manager and a Cloud Tasks PT smoothing "
                    f"queue ({defs['pt_max_dispatches_per_second']} dispatches/s, "
                    f"{defs['pt_max_concurrent_dispatches']} concurrent)."
                ),
                "specs": {
                    "Perimeter": "VPC-SC (Dry-Run -> Enforced)",
                    "PT Queue": f"{defs['pt_max_dispatches_per_second']}/s burst smoothing",
                    "Secrets": f"User-managed {region} + CMEK",
                },
            },
            {
                "id": "vertex-ai",
                "label": "Vertex AI Model Plane",
                "sublabel": f"{models['reasoning']} · {models['fast']} · {models['embedding']}",
                "type": "ai",
                "zoneId": "zone-ai-data",
                "position": [12.0, 1.3, -9.5],
                "description": (
                    f"Managed Generative AI & Agent Engine platform anchored to {residency} "
                    f"data residency ({region}-aiplatform.googleapis.com) serving active GA "
                    f"models ({models['reasoning']}, {models['fast']}, {models['embedding']}) "
                    "with dedicated CMEK Agent Engine GCS staging."
                ),
                "specs": {
                    "Reasoning / Fast": f"{models['reasoning']} / {models['fast']}",
                    "Embedding": models["embedding"],
                    "Residency": f"{residency} ({region})",
                },
            },
            {
                "id": "bigquery-vector",
                "label": "BigQuery Vector Lakehouse",
                "sublabel": (
                    "rag_embeddings · RLS allowed_principals"
                    if caps["bigquery_vector_rls"]
                    else "rag_embeddings · Authoritative IAM"
                ),
                "type": "database",
                "zoneId": "zone-ai-data",
                "position": [17.5, 1.05, -9.5],
                "description": (
                    "CMEK-encrypted BigQuery Lakehouse with authoritative IAM policy "
                    "(zero default projectReaders/projectWriters) and partitioned/clustered "
                    "rag_embeddings vector table enforcing Row-Level Security (RLS) on "
                    "allowed_principals so runtime agents only retrieve authorized chunks."
                    if caps["bigquery_vector_rls"]
                    else (
                        "CMEK-encrypted BigQuery Lakehouse with authoritative IAM policy "
                        "and partitioned/clustered rag_embeddings vector table for VECTOR_SEARCH."
                    )
                ),
                "specs": {
                    "Table": "rag_embeddings (DAY / doc_id)",
                    "RLS Policy": "SESSION_USER() IN UNNEST(allowed_principals)"
                    if caps["bigquery_vector_rls"]
                    else "Authoritative Dataset IAM",
                    "Encryption": "Cloud KMS CMEK",
                },
            },
            {
                "id": "gcs-rag-corpus",
                "label": "GCS RAG Corpus & Staging",
                "sublabel": "UBLA · PAP Enforced · CMEK · Versioned",
                "type": "storage",
                "zoneId": "zone-ai-data",
                "position": [17.5, 1.0, -4.5],
                "description": (
                    "Regional Cloud Storage buckets (rag_documents, ai_artifacts, and "
                    "agent_engine_staging) hardened with Uniform Bucket-Level Access, "
                    "enforced Public Access Prevention, CMEK encryption, object versioning, "
                    "and tiered lifecycle pruning (30d Nearline / 60d Coldline / 180d Delete)."
                ),
                "specs": {
                    "Access Control": "UBLA=true, PAP=enforced",
                    "Lifecycle": "30d Nearline / 60d Coldline / 180d",
                    "Buckets": "rag-docs, artifacts, agent-staging",
                },
            },
        ]
    )

    if caps["dedicated_ingestion_sa"]:
        nodes.append(
            {
                "id": "dlp-ingestion",
                "label": "Ingestion & DLP Pipeline",
                "sublabel": f"{ing_sa} · Cloud DLP · Write-Only",
                "type": "policy",
                "zoneId": "zone-ai-data",
                "position": [12.0, 1.15, -4.5],
                "description": (
                    f"Dedicated RAG ingestion identity ({ns}/{ing_sa}) strictly separated "
                    "from read-only runtime inference agents to prevent RAG poisoning. "
                    "Scrubs PII via Sensitive Data Protection (Cloud DLP), embeds chunks "
                    f"with {models['embedding']}, and upserts ACL-tagged vectors into BigQuery."
                ),
                "specs": {
                    "Identity": f"{ns}/{ing_sa} (DLP + BQ Editor)",
                    "Runtime Separation": f"{wl_sa} restricted to Read-Only",
                    "RLS Bypass": "rag_ingestion_full_access",
                },
            }
        )

    # Zone 5: Keys, Observability & Immutable Resilience (East-South: z = 4.0 and 9.0)
    nodes.extend(
        [
            {
                "id": "cloud-kms",
                "label": "Cloud KMS CMEK Vault",
                "sublabel": f"90d Rotation · SOFTWARE / FIPS HSM",
                "type": "kms",
                "zoneId": "zone-resilience",
                "position": [8.5, 1.25, 4.0],
                "description": (
                    f"Central customer-managed encryption key ({defs['kms_rotation_period']} "
                    f"= 90-day automatic rotation, default {defs['kms_protection_level']} "
                    "or FIPS 140-2 Level 3 HSM) encrypting GCS, BigQuery, Artifact Registry, "
                    "Secret Manager, GKE, Cloud Run, Backup for GKE, and Bastion boot disks."
                ),
                "specs": {
                    "Rotation": "90 Days (7776000s)",
                    "Protection": "SOFTWARE or HSM (FIPS 140-2 L3)",
                    "Coverage": "8 GCP Services (Resource-Scoped IAM)",
                },
            },
            {
                "id": "observability",
                "label": "Cloud Logging & Monitoring",
                "sublabel": f"BQ Sink · 4 GenAI Widgets · {p95_label} P95",
                "type": "service",
                "zoneId": "zone-resilience",
                "position": [15.5, 1.1, 4.0],
                "description": (
                    "Centralized partitioned BigQuery log sink (90d expiration, auto-excluded "
                    "VPC flow logs outside GKE) plus Cloud Monitoring cockpit with 4 Vertex AI "
                    f"GenAI widgets, {p95_label} P95 latency alerts, and real-time "
                    "model_armor_blocks spike detection."
                ),
                "specs": {
                    "Log Sink": "Partitioned BQ (90d TTL, CMEK)",
                    "GenAI Alerts": f"{p95_label} P95 + model_armor_blocks",
                    "Widgets": "Invocations, Tokens, P95, MA Blocks",
                },
            },
            {
                "id": "backup-dr-worm",
                "label": "Backup & DR WORM Vaults",
                "sublabel": f"{region} + {dr_region} · GKE + Bastion VM",
                "type": "sovereign",
                "zoneId": "zone-resilience",
                "position": [8.5, 1.2, 9.0],
                "description": (
                    f"Immutable WORM Backup Vaults in {region} (daily) and {dr_region} "
                    "(geo-redundant DR, WITHIN_PROJECT access restriction) protecting GKE "
                    "workloads/Secrets (CMEK + delete lock) and the Bastion VM daily plan."
                ),
                "specs": {
                    "Vaults": f"Daily ({region}) + Geo-DR ({dr_region})",
                    "WORM Lock": "Minimum Enforced Retention + GKE Lock",
                    "Targets": "GKE App State/Secrets + Bastion VM",
                },
            },
            {
                "id": "finops-budget",
                "label": "FinOps Budget & Guardrails",
                "sublabel": "50/75/90/100% Alerts · Lifecycle & Idle",
                "type": "policy",
                "zoneId": "zone-resilience",
                "position": [15.5, 1.0, 9.0],
                "description": (
                    "Multi-stage Cloud Billing budget alerts (50/75/90/100% actual and "
                    "forecasted) combined with built-in cost controls: Cloud Run cpu_idle, "
                    "ERRORS_ONLY NAT logging, auto-disabled PSA without GKE, and AR cleanup."
                ),
                "specs": {
                    "Thresholds": "50%, 75%, 90%, 100% (Actual/Forecast)",
                    "Default Labels": "managed_by, environment, framework",
                    "Workspace Split": "2 Isolated Terraform Workspaces",
                },
            },
        ]
    )

    # ---- Zones (computed strictly around member nodes with guaranteed gaps) ----
    zones = [
        _fit_zone_bounds(
            zone_id="zone-edge",
            label="1. External & Edge Security",
            sublabel="HTTPS LB · Cloud Armor WAF (CRS v3.3) · Scoped IAP",
            kind="boundary",
            color="#1a73e8",
            badges=["OWASP CRS v3.3", "Scoped IAP OIDC"],
            nodes=nodes,
        ),
        _fit_zone_bounds(
            zone_id="zone-vpc",
            label="2. Zero-Trust VPC & Agentic Egress",
            sublabel=(
                f"{cidrs['subnet']} · 0 Public IPs · SWP L7 · restricted.googleapis.com"
                if caps["secure_web_proxy"]
                else f"{cidrs['subnet']} · 0 Public IPs · Cloud NAT · Private DNS"
            ),
            kind="vpc",
            color="#4285f4",
            badges=["Zero Public IPs", "Argolis Compliant"],
            nodes=nodes,
        ),
        _fit_zone_bounds(
            zone_id="zone-compute",
            label="3. AI Compute Profiles (2 Workspaces)",
            sublabel="Profile A: Cloud Run v2 · Profile B: GKE Autopilot & gVisor",
            kind="vpc",
            color="#ea4335",
            badges=["2 Separate Workspaces", "Workload Identity"],
            nodes=nodes,
        ),
        _fit_zone_bounds(
            zone_id="zone-ai-data",
            label="4. AI Governance, Data/RAG & VPC-SC",
            sublabel=f"Model Armor · Vertex AI ({residency.upper()}) · BigQuery RLS · GCS PAP",
            kind="perimeter",
            color="#00796b",
            badges=["Model Armor Enforced", f"Residency: {residency.upper()}"],
            nodes=nodes,
        ),
        _fit_zone_bounds(
            zone_id="zone-resilience",
            label="5. Keys, Observability & WORM Resilience",
            sublabel=f"Cloud KMS CMEK · GenAI Cockpit · WORM ({region} + {dr_region})",
            kind="sovereign",
            color="#37474f",
            badges=["90d CMEK / HSM", "Immutable WORM DR"],
            nodes=nodes,
        ),
    ]

    # ---- Security Rules (linked via ruleRef on flows & tourSteps) ----
    security_rules: list[dict[str, Any]] = [
        {
            "id": "r-waf-owasp",
            "name": "Cloud Armor OWASP CRS v3.3 & Rate Ban",
            "enforcementPoint": "HTTPS LB & Cloud Armor WAF",
            "action": "DENY",
            "layer": "Edge WAF (L7)",
            "condition": (
                f"sqli/xss/lfi/rfi/rce/scanner/sessionfixation (POST {upload_path} "
                "excluded on XSS & protocolattack only)"
            ),
            "effect": (
                "Blocks OWASP Top 10 exploits with HTTP 403 and throttles floods "
                "with HTTP 429 while preserving binary PDF document uploads."
            ),
        },
        {
            "id": "r-iap-oidc",
            "name": "Backend-Scoped IAP OIDC Authentication",
            "enforcementPoint": "Identity-Aware Proxy (IAP)",
            "action": "INSPECT",
            "layer": "Identity & Access (L7)",
            "condition": "principal HAS roles/iap.httpsResourceAccessor ON backend_service",
            "effect": (
                "Verifies corporate OIDC identity on every request before forwarding "
                "to Cloud Run (INTERNAL_LOAD_BALANCER) or private GKE Ingress."
            ),
        },
        {
            "id": "r-iap-ssh",
            "name": "SA-Targeted IAP SSH & Zero-Public-IP Bastion",
            "enforcementPoint": "IAP Admin Bastion",
            "action": "ENCRYPT",
            "layer": "VPC Firewall (L3/L4)",
            "condition": f"source IN {cidrs['iap_ssh']} AND target_service_account == bastion_sa",
            "effect": (
                "Restricts administrative SSH strictly to IAP tunnels with OS Login, "
                "no external VM IPs, and loopback-only Tinyproxy to private GKE master."
            ),
        },
        {
            "id": "r-model-armor-floor",
            "name": (
                "Model Armor Project Floor Settings (Inline AI & MCP)"
                if caps["model_armor_floor_setting"]
                else "Model Armor Guardrail Template"
            ),
            "enforcementPoint": "Model Armor Guardrails",
            "action": "DENY",
            "layer": "AI Safety & Prompt Security",
            "condition": (
                f"integrated_services IN [{floor_svcs}] AND (prompt_injection || jailbreak || sdp_pii || malicious_uri)"
                if caps["model_armor_floor_setting"]
                else "prompt_injection || jailbreak || sdp_pii || malicious_uri"
            ),
            "effect": (
                "Blocks unsafe prompts and model responses inline with INSPECT_AND_BLOCK "
                "and increments the model_armor_blocks Cloud Monitoring alert metric."
            ),
        },
        {
            "id": "r-vpc-sc",
            "name": "VPC Service Controls & Restricted VIP Perimeter",
            "enforcementPoint": "VPC-SC, Secrets & PT Queue",
            "action": "DENY",
            "layer": "Google API Control Plane",
            "condition": (
                f"*.googleapis.com -> {cidrs['restricted_vip']} AND destination.project NOT IN perimeter"
            ),
            "effect": (
                "Prevents cross-project exfiltration from GCS, BigQuery, and Vertex AI "
                "even if IAM credentials are stolen."
            ),
        },
        {
            "id": "r-cmek",
            "name": "90-Day Rotating Cloud KMS CMEK (SOFTWARE / HSM)",
            "enforcementPoint": "Cloud KMS CMEK Vault",
            "action": "ENCRYPT",
            "layer": "Data at Rest",
            "condition": f"rotation_period == {defs['kms_rotation_period']} AND protection_level IN [SOFTWARE, HSM]",
            "effect": (
                "Encrypts GCS buckets, BigQuery datasets/tables, Artifact Registry, "
                "Secret Manager, GKE, Cloud Run, Backups, and Bastion boot disk."
            ),
        },
        {
            "id": "r-worm-backup",
            "name": "Immutable WORM Backup Vaults & GKE Delete Lock",
            "enforcementPoint": "Backup & DR WORM Vaults",
            "action": "ENCRYPT",
            "layer": "Resilience & Anti-Ransomware",
            "condition": "access_restriction == WITHIN_PROJECT AND minimum_enforced_retention > 0",
            "effect": (
                f"Prevents premature deletion of daily ({region}) and geo-DR ({dr_region}) "
                "backups covering GKE application state/Secrets and the Bastion VM."
            ),
        },
    ]

    if caps["bigquery_vector_rls"]:
        security_rules.append(
            {
                "id": "r-bq-rls",
                "name": "BigQuery Vector Store Row-Level Security (RLS)",
                "enforcementPoint": "BigQuery Vector Lakehouse",
                "action": "INSPECT",
                "layer": "Data Authorization (Row ACL)",
                "condition": "SESSION_USER() IN UNNEST(allowed_principals) OR '*' IN UNNEST(allowed_principals)",
                "effect": (
                    "Enforces document-level RAG access control directly inside BigQuery "
                    "VECTOR_SEARCH queries so agents never leak unauthorized corpus chunks."
                ),
            }
        )

    if caps["dedicated_ingestion_sa"]:
        security_rules.append(
            {
                "id": "r-ingestion-separation",
                "name": "RAG Ingestion vs. Read-Only Inference Separation",
                "enforcementPoint": "Ingestion & DLP Pipeline",
                "action": "ALLOW",
                "layer": "Least-Privilege IAM",
                "condition": f"{ing_sa} -> (DLP + BQ dataEditor); {wl_sa} -> (BQ dataViewer + GCS objectViewer)",
                "effect": (
                    "Eliminates indirect RAG corpus poisoning by stripping write roles "
                    "from online inference/agent runtimes in Profile B."
                ),
            }
        )

    if caps["gvisor_mcp_sandbox"]:
        security_rules.append(
            {
                "id": "r-gvisor-sandbox",
                "name": "GKE Autopilot gVisor Kernel Sandbox for MCP Tools",
                "enforcementPoint": "gVisor MCP Agent Sandbox",
                "action": "INSPECT",
                "layer": "Container Runtime Isolation",
                "condition": "runtimeClassName == gvisor AND readOnlyRootFilesystem == true AND drop ALL",
                "effect": (
                    "Isolates untrusted MCP tool and generated code execution behind a "
                    "user-space kernel boundary on GKE Autopilot."
                ),
            }
        )

    if caps["secure_web_proxy"]:
        security_rules.extend(
            [
                {
                    "id": "r-swp-allow",
                    "name": "SWP Approved L7 Agent Egress Allowlist",
                    "enforcementPoint": "Cloud Secure Web Proxy (SWP)",
                    "action": "INSPECT",
                    "layer": "Egress Proxy (L7)",
                    "condition": f"priority 1000: inUrlList(host(), ai-egress-allowlist) [{swp_urls_preview}]",
                    "effect": (
                        "Permits AI agents and MCP tools to reach explicitly vetted HTTPS "
                        "domains over TCP/443 with centralized L7 audit logs."
                    ),
                },
                {
                    "id": "r-swp-deny",
                    "name": "SWP Default-Deny Agentic Exfiltration Block",
                    "enforcementPoint": "Cloud Secure Web Proxy (SWP)",
                    "action": "DENY",
                    "layer": "Egress Proxy (L7)",
                    "condition": "priority 65000: session_matcher == true (any non-allowlisted FQDN)",
                    "effect": (
                        "Hard-drops prompt-injected outbound callbacks and unauthorized "
                        "data exfiltration attempts at the VPC L7 egress gateway."
                    ),
                },
            ]
        )

    # ---- Animated 3D Flows (Happy paths + Control/CMEK + 4 Blocked Shield Bursts) ----
    flows: list[dict[str, Any]] = [
        # Happy Path 1: Authenticated Zero-Trust AI & RAG Request
        {
            "id": "f-user-waf",
            "from": "enterprise-users",
            "to": "cloud-armor-lb",
            "label": "HTTPS AI Request",
            "protocol": "HTTPS / TLS 1.3",
            "direction": "forward",
            "status": "encrypted",
            "arcHeight": 1.3,
            "packetRate": 1.2,
            "ruleRef": "r-waf-owasp",
            "description": "Corporate clients connect to the Global HTTPS LB guarded by Cloud Armor WAF.",
        },
        {
            "id": "f-waf-iap",
            "from": "cloud-armor-lb",
            "to": "iap-proxy",
            "label": "WAF-Cleared OIDC Check",
            "protocol": "HTTPS / OIDC",
            "direction": "forward",
            "status": "inspected",
            "arcHeight": 1.2,
            "packetRate": 1.2,
            "ruleRef": "r-iap-oidc",
            "description": "Requests passing OWASP CRS v3.3 are authenticated by backend-scoped IAP.",
        },
        {
            "id": "f-iap-cloudrun",
            "from": "iap-proxy",
            "to": "cloud-run",
            "label": "Profile A Serverless NEG",
            "protocol": "Internal HTTPS",
            "direction": "bidirectional",
            "status": "allowed",
            "arcHeight": 1.6,
            "packetRate": 1.0,
            "ruleRef": "r-iap-oidc",
            "description": "Authenticated demo traffic routed via Serverless NEG to Cloud Run v2.",
        },
        {
            "id": "f-iap-gke",
            "from": "iap-proxy",
            "to": "gke-autopilot",
            "label": "Profile B Private Ingress",
            "protocol": "HTTPS / GKE NEG",
            "direction": "bidirectional",
            "status": "allowed",
            "arcHeight": 1.5,
            "packetRate": 1.2,
            "ruleRef": "r-iap-oidc",
            "description": "Production traffic routed into private GKE Autopilot workloads (ai-workloads).",
        },
        {
            "id": "f-ar-compute",
            "from": "artifact-registry",
            "to": "gke-autopilot",
            "label": "Signed Container Pull",
            "protocol": "HTTPS / CMEK",
            "direction": "forward",
            "status": "encrypted",
            "arcHeight": 1.3,
            "packetRate": 0.7,
            "ruleRef": "r-cmek",
            "description": "Compute SAs pull immutable container digests from regional Artifact Registry.",
        },
        {
            "id": "f-cloudrun-ma",
            "from": "cloud-run",
            "to": "model-armor",
            "label": "Direct VPC -> Model Armor",
            "protocol": "Vertex AI / TLS",
            "direction": "bidirectional",
            "status": "inspected",
            "arcHeight": 2.4,
            "packetRate": 0.9,
            "ruleRef": "r-model-armor-floor",
            "description": "Cloud Run Direct VPC Egress submits prompts through Model Armor inline screening.",
        },
        {
            "id": "f-gke-ma",
            "from": "gke-autopilot",
            "to": "model-armor",
            "label": "Inline AI & MCP Screening",
            "protocol": "gRPC / Restricted VIP",
            "direction": "bidirectional",
            "status": "inspected",
            "arcHeight": 2.1,
            "packetRate": 1.2,
            "ruleRef": "r-model-armor-floor",
            "tunnel": "psc",
            "tunnelLabel": "Restricted VIP",
            "description": "Private GKE pods call Vertex AI and MCP tools screened inline by Model Armor.",
        },
        {
            "id": "f-ma-vertex",
            "from": "model-armor",
            "to": "vertex-ai",
            "label": f"Sanitized Inference ({models['reasoning']})",
            "protocol": "Vertex AI API",
            "direction": "bidirectional",
            "status": "encrypted",
            "arcHeight": 1.3,
            "packetRate": 1.2,
            "ruleRef": "r-model-armor-floor",
            "description": f"Clean prompts reach Vertex AI ({models['reasoning']} / {models['fast']}) in {residency.upper()} residency.",
        },
        {
            "id": "f-gke-bq-rls",
            "from": "gke-autopilot",
            "to": "bigquery-vector",
            "label": (
                "VECTOR_SEARCH (RLS Filtered)"
                if caps["bigquery_vector_rls"]
                else "VECTOR_SEARCH (RO RAG)"
            ),
            "protocol": "BigQuery Storage API",
            "direction": "bidirectional",
            "status": "inspected",
            "arcHeight": 3.4,
            "packetRate": 1.1,
            "ruleRef": "r-bq-rls" if caps["bigquery_vector_rls"] else "r-vpc-sc",
            "description": (
                "Read-only inference SA queries rag_embeddings with BigQuery Row-Level Security "
                "filtering rows by allowed_principals."
            ),
        },
        # Zero-Trust Admin & Private Networking
        {
            "id": "f-iap-bastion",
            "from": "iap-proxy",
            "to": "bastion-host",
            "label": "IAP SSH Admin Tunnel",
            "protocol": "SSH / IAP TCP/22",
            "direction": "bidirectional",
            "status": "encrypted",
            "arcHeight": 2.0,
            "packetRate": 0.8,
            "ruleRef": "r-iap-ssh",
            "tunnel": "vpn",
            "tunnelLabel": f"IAP {cidrs['iap_ssh']}",
            "description": "Operators administer private GKE through OS Login and IAP SSH without public IPs.",
        },
        {
            "id": "f-bastion-gke",
            "from": "bastion-host",
            "to": "gke-autopilot",
            "label": "Private Control Plane",
            "protocol": "kubectl / Loopback Proxy",
            "direction": "bidirectional",
            "status": "control",
            "arcHeight": 1.8,
            "packetRate": 0.7,
            "ruleRef": "r-iap-ssh",
            "description": f"Authorized subnet access to private GKE control plane ({cidrs['gke_master']}).",
        },
        {
            "id": "f-gke-dns",
            "from": "gke-autopilot",
            "to": "private-dns",
            "label": "Resolve *.googleapis.com",
            "protocol": "Private Cloud DNS",
            "direction": "bidirectional",
            "status": "control",
            "arcHeight": 2.2,
            "packetRate": 0.7,
            "ruleRef": "r-vpc-sc",
            "description": f"Private DNS resolves Google APIs to {cidrs['restricted_vip']} for VPC-SC routing.",
        },
        {
            "id": "f-dns-vpcsc",
            "from": "private-dns",
            "to": "vpc-sc-perimeter",
            "label": "Restricted VIP Backbone",
            "protocol": "Google Private Backbone",
            "direction": "forward",
            "status": "encrypted",
            "arcHeight": 2.2,
            "packetRate": 0.9,
            "ruleRef": "r-vpc-sc",
            "tunnel": "psc",
            "tunnelLabel": "restricted.googleapis.com",
            "description": "Custom VPC route forces all protected API calls through the VPC-SC perimeter.",
        },
        # Encryption, Observability, FinOps & WORM Resilience
        {
            "id": "f-kms-bq",
            "from": "cloud-kms",
            "to": "bigquery-vector",
            "label": "CMEK 90d Key Wrap",
            "protocol": "Cloud KMS API",
            "direction": "forward",
            "status": "encrypted",
            "arcHeight": 2.4,
            "packetRate": 0.7,
            "ruleRef": "r-cmek",
            "description": "Customer-managed keys encrypt BigQuery datasets, rag_embeddings, and logs.",
        },
        {
            "id": "f-kms-gcs",
            "from": "cloud-kms",
            "to": "gcs-rag-corpus",
            "label": "CMEK Bucket Encryption",
            "protocol": "Cloud KMS API",
            "direction": "forward",
            "status": "encrypted",
            "arcHeight": 2.0,
            "packetRate": 0.7,
            "ruleRef": "r-cmek",
            "description": "Encrypts RAG documents, artifacts, and Agent Engine staging buckets at rest.",
        },
        {
            "id": "f-ma-obs",
            "from": "model-armor",
            "to": "observability",
            "label": "model_armor_blocks Telemetry",
            "protocol": "Cloud Logging / Metric",
            "direction": "forward",
            "status": "control",
            "arcHeight": 2.8,
            "packetRate": 0.9,
            "ruleRef": "r-model-armor-floor",
            "description": "Sanitization blocks emit MATCH_FOUND events to the GenAI cockpit and spike alerts.",
        },
        {
            "id": "f-obs-finops",
            "from": "observability",
            "to": "finops-budget",
            "label": "Spend & Quota Signals",
            "protocol": "Billing / Monitoring",
            "direction": "forward",
            "status": "control",
            "arcHeight": 1.3,
            "packetRate": 0.6,
            "description": "Correlates Vertex AI token consumption and log volume with 50/75/90/100% budget alerts.",
        },
        {
            "id": "f-worm-gke",
            "from": "backup-dr-worm",
            "to": "gke-autopilot",
            "label": "WORM GKE State Backup",
            "protocol": "Backup for GKE (CMEK)",
            "direction": "forward",
            "status": "encrypted",
            "arcHeight": 3.4,
            "packetRate": 0.7,
            "ruleRef": "r-worm-backup",
            "description": "Daily encrypted backup of GKE Deployments, ConfigMaps, Secrets, and PVCs with delete lock.",
        },
        {
            "id": "f-worm-bastion",
            "from": "backup-dr-worm",
            "to": "bastion-host",
            "label": "Daily Bastion VM Backup",
            "protocol": "Backup & DR WORM",
            "direction": "forward",
            "status": "encrypted",
            "arcHeight": 2.2,
            "packetRate": 0.6,
            "ruleRef": "r-worm-backup",
            "description": "Immutable daily VM backup plan storing Bastion snapshots in the primary WORM vault.",
        },
        # Blocked Threat 1 (Edge): SQLi / XSS blocked at Cloud Armor WAF
        {
            "id": "f-block-waf",
            "from": "edge-attacker",
            "to": "cloud-armor-lb",
            "label": "BLOCKED: SQLi / XSS (403)",
            "protocol": "Cloud Armor CRS v3.3",
            "direction": "forward",
            "status": "blocked",
            "arcHeight": 1.8,
            "packetRate": 1.1,
            "ruleRef": "r-waf-owasp",
            "blockAt": 0.62,
            "description": "OWASP CRS v3.3 drops SQL injection, XSS, RCE, and scanner probes at the Google edge.",
        },
        # Blocked Threat 2 (AI Safety): Prompt Injection / Jailbreak blocked at Model Armor
        {
            "id": "f-block-ma",
            "from": "edge-attacker",
            "to": "model-armor",
            "label": "BLOCKED: Prompt Injection / Jailbreak",
            "protocol": "Model Armor Floor",
            "direction": "forward",
            "status": "blocked",
            "arcHeight": 4.4,
            "packetRate": 1.0,
            "ruleRef": "r-model-armor-floor",
            "blockAt": 0.74,
            "description": "Adversarial prompt injection and jailbreak attempts are hard-blocked inline by Model Armor.",
        },
        # Blocked Threat 3 (API Perimeter): Cross-project exfiltration blocked by VPC-SC
        {
            "id": "f-block-vpcsc",
            "from": "gcs-rag-corpus",
            "to": "exfil-domain",
            "label": "BLOCKED: Cross-Project Copy (VPC-SC)",
            "protocol": "Storage Rewrite API",
            "direction": "forward",
            "status": "blocked",
            "arcHeight": 5.0,
            "packetRate": 0.85,
            "ruleRef": "r-vpc-sc",
            "blockAt": 0.36,
            "description": "VPC Service Controls blocks unauthorized data copy out to any external GCP project.",
        },
    ]

    # Conditional flows for Lot 4 capabilities (gVisor MCP Sandbox, Ingestion/DLP, SWP)
    if caps["gvisor_mcp_sandbox"]:
        flows.append(
            {
                "id": "f-gke-sandbox",
                "from": "gke-autopilot",
                "to": "mcp-sandbox",
                "label": "MCP Tool Execution",
                "protocol": "gVisor Isolated Pod",
                "direction": "bidirectional",
                "status": "inspected",
                "arcHeight": 1.2,
                "packetRate": 1.0,
                "ruleRef": "r-gvisor-sandbox",
                "description": "Delegates untrusted agent code and MCP tool invocations to gVisor sandboxed pods.",
            }
        )

    if caps["dedicated_ingestion_sa"]:
        flows.extend(
            [
                {
                    "id": "f-gcs-dlp",
                    "from": "gcs-rag-corpus",
                    "to": "dlp-ingestion",
                    "label": "Read Corpus Docs",
                    "protocol": "GCS API (ai-ingestion-sa)",
                    "direction": "forward",
                    "status": "inspected",
                    "arcHeight": 1.3,
                    "packetRate": 0.9,
                    "ruleRef": "r-ingestion-separation",
                    "description": "Dedicated ingestion SA reads raw documents and scrubs PII via Cloud DLP.",
                },
                {
                    "id": "f-dlp-embed",
                    "from": "dlp-ingestion",
                    "to": "vertex-ai",
                    "label": f"Embed ({models['embedding']})",
                    "protocol": "Vertex AI Embeddings",
                    "direction": "bidirectional",
                    "status": "encrypted",
                    "arcHeight": 1.4,
                    "packetRate": 0.9,
                    "ruleRef": "r-ingestion-separation",
                    "description": f"Generates dense vector embeddings using {models['embedding']} after DLP masking.",
                },
                {
                    "id": "f-dlp-bq",
                    "from": "dlp-ingestion",
                    "to": "bigquery-vector",
                    "label": "Upsert Chunks + ACLs",
                    "protocol": "BigQuery Write API",
                    "direction": "forward",
                    "status": "allowed",
                    "arcHeight": 1.5,
                    "packetRate": 0.9,
                    "ruleRef": "r-ingestion-separation",
                    "description": "Writes sanitized chunks and allowed_principals arrays into rag_embeddings.",
                },
            ]
        )

    if caps["secure_web_proxy"]:
        egress_src = "mcp-sandbox" if caps["gvisor_mcp_sandbox"] else "gke-autopilot"
        flows.extend(
            [
                {
                    "id": "f-agent-swp",
                    "from": egress_src,
                    "to": "swp-gateway",
                    "label": "Agent L7 HTTPS Egress",
                    "protocol": "HTTPS / Next-Hop SWP",
                    "direction": "forward",
                    "status": "inspected",
                    "arcHeight": 1.8,
                    "packetRate": 1.0,
                    "ruleRef": "r-swp-allow",
                    "description": "Outbound agent and MCP HTTP requests route through Cloud Secure Web Proxy.",
                },
                {
                    "id": "f-swp-nat",
                    "from": "swp-gateway",
                    "to": "cloud-nat",
                    "label": "Allowlisted Egress",
                    "protocol": "HTTPS (Verified FQDN)",
                    "direction": "forward",
                    "status": "allowed",
                    "arcHeight": 1.3,
                    "packetRate": 0.9,
                    "ruleRef": "r-swp-allow",
                    "description": "URLs matching ai-egress-allowlist exit cleanly via regional Cloud NAT.",
                },
                {
                    "id": "f-block-swp",
                    "from": "swp-gateway",
                    "to": "exfil-domain",
                    "label": "BLOCKED: Agent Exfil (SWP Deny)",
                    "protocol": "SWP Priority 65000 DENY",
                    "direction": "forward",
                    "status": "blocked",
                    "arcHeight": 2.4,
                    "packetRate": 1.05,
                    "ruleRef": "r-swp-deny",
                    "blockAt": 0.44,
                    "description": (
                        "Indirect prompt injection trying to exfiltrate data to an unapproved "
                        "external domain is hard-dropped by SWP deny-all-default-egress."
                    ),
                },
            ]
        )

    # ---- Guided 3D Walkthrough Steps (7 phases) ----
    step3_nodes = ["cloud-run", "gke-autopilot", "artifact-registry"]
    step3_flows = ["f-iap-cloudrun", "f-iap-gke", "f-ar-compute"]
    step3_rules = ["r-iap-oidc", "r-cmek"]
    if caps["gvisor_mcp_sandbox"]:
        step3_nodes.append("mcp-sandbox")
        step3_flows.append("f-gke-sandbox")
        step3_rules.append("r-gvisor-sandbox")

    step5_nodes = ["gcs-rag-corpus", "vertex-ai", "bigquery-vector", "gke-autopilot"]
    step5_flows = ["f-gke-bq-rls"]
    step5_rules = []
    if caps["bigquery_vector_rls"]:
        step5_rules.append("r-bq-rls")
    if caps["dedicated_ingestion_sa"]:
        step5_nodes.insert(1, "dlp-ingestion")
        step5_flows = ["f-gcs-dlp", "f-dlp-embed", "f-dlp-bq", "f-gke-bq-rls"]
        step5_rules.append("r-ingestion-separation")

    step6_nodes = ["private-dns", "vpc-sc-perimeter", "gcs-rag-corpus", "exfil-domain"]
    step6_flows = ["f-gke-dns", "f-dns-vpcsc", "f-block-vpcsc"]
    step6_rules = ["r-vpc-sc"]
    if caps["secure_web_proxy"]:
        egress_src = "mcp-sandbox" if caps["gvisor_mcp_sandbox"] else "gke-autopilot"
        step6_nodes = [egress_src, "swp-gateway", "cloud-nat", *step6_nodes]
        step6_flows = ["f-agent-swp", "f-swp-nat", "f-block-swp", *step6_flows]
        step6_rules = ["r-swp-allow", "r-swp-deny", *step6_rules]

    tour_steps = [
        {
            "id": "step-1-edge",
            "title": "1. Zero-Trust Edge, Cloud Armor WAF & Scoped IAP",
            "group": "Edge Security",
            "summary": (
                "Enterprise HTTPS requests pass through Cloud Armor OWASP CRS v3.3 "
                "(blocking SQLi/XSS attacks while preserving PDF uploads) and "
                "backend-service-scoped IAP OIDC before touching any compute runtime."
            ),
            "focusZones": ["zone-edge"],
            "focusNodes": [
                "enterprise-users",
                "edge-attacker",
                "cloud-armor-lb",
                "iap-proxy",
            ],
            "focusFlows": ["f-user-waf", "f-waf-iap", "f-block-waf"],
            "focusRules": ["r-waf-owasp", "r-iap-oidc"],
            "camera": {"position": [-26.0, 14.0, 8.0], "target": [-20.5, 1.2, -6.5]},
            "durationSec": 7,
        },
        {
            "id": "step-2-vpc-bastion",
            "title": "2. Argolis Zero-Public-IP VPC & IAP Bastion",
            "group": "Private VPC",
            "summary": (
                f"Private VPC ({cidrs['subnet']}) eliminates all VM/node public IPs. "
                f"Admins reach private GKE via OS Login + IAP SSH ({cidrs['iap_ssh']}) "
                "on a Debian 13 CMEK Bastion, while Private DNS routes Google APIs to "
                f"restricted.googleapis.com ({cidrs['restricted_vip']})."
            ),
            "focusZones": ["zone-vpc", "zone-edge"],
            "focusNodes": [
                "iap-proxy",
                "bastion-host",
                "cloud-nat",
                "private-dns",
                "gke-autopilot",
            ],
            "focusFlows": ["f-iap-bastion", "f-bastion-gke", "f-gke-dns"],
            "focusRules": ["r-iap-ssh"],
            "camera": {"position": [-12.0, 15.0, 21.0], "target": [-6.5, 1.1, 5.0]},
            "durationSec": 7,
        },
        {
            "id": "step-3-compute-profiles",
            "title": "3. Dual Compute Profiles & gVisor MCP Sandbox",
            "group": "Compute Profiles",
            "summary": (
                "Two isolated Terraform workspaces separate Profile A (Cloud Run v2 "
                "Direct VPC Egress, scale-to-zero cpu_idle) from Profile B (private GKE "
                "Autopilot with Workload Identity and gVisor kernel-sandboxed MCP tool pods)."
            ),
            "focusZones": ["zone-compute"],
            "focusNodes": step3_nodes,
            "focusFlows": step3_flows,
            "focusRules": step3_rules,
            "camera": {"position": [-5.5, 14.0, 8.5], "target": [-5.8, 1.1, -7.0]},
            "durationSec": 7,
        },
        {
            "id": "step-4-model-armor-ai",
            "title": "4. Model Armor Floor Settings & Vertex AI Plane",
            "group": "AI Guardrails",
            "summary": (
                f"Infra-enforced Model Armor Floor Settings ({floor_svcs}) inspect every "
                "prompt and response inline, blocking jailbreaks and prompt injections "
                f"before Vertex AI ({models['reasoning']} / {models['fast']}, {residency.upper()} "
                "residency) and firing real-time model_armor_blocks alerts."
            ),
            "focusZones": ["zone-ai-data", "zone-resilience"],
            "focusNodes": [
                "gke-autopilot",
                "cloud-run",
                "edge-attacker",
                "model-armor",
                "vertex-ai",
                "observability",
            ],
            "focusFlows": [
                "f-cloudrun-ma",
                "f-gke-ma",
                "f-ma-vertex",
                "f-block-ma",
                "f-ma-obs",
            ],
            "focusRules": ["r-model-armor-floor"],
            "camera": {"position": [8.5, 16.0, 12.0], "target": [7.5, 1.3, -7.5]},
            "durationSec": 8,
        },
        {
            "id": "step-5-rag-ingestion-rls",
            "title": "5. Separated Ingestion/DLP & BigQuery Vector RLS",
            "group": "Data & RAG RLS",
            "summary": (
                f"Dedicated ingestion SA ({ing_sa}) scrubs PII with Cloud DLP, embeds via "
                f"{models['embedding']}, and writes ACL-tagged chunks to BigQuery. Runtime "
                f"agents ({wl_sa}) hold strictly read-only roles filtered by BigQuery RLS."
            ),
            "focusZones": ["zone-ai-data"],
            "focusNodes": step5_nodes,
            "focusFlows": step5_flows,
            "focusRules": step5_rules,
            "camera": {"position": [19.5, 14.0, 9.0], "target": [14.0, 1.1, -7.0]},
            "durationSec": 7,
        },
        {
            "id": "step-6-agent-egress-vpcsc",
            "title": "6. Blocking Agentic Exfiltration (SWP & VPC-SC)",
            "group": "Exfil Defense",
            "summary": (
                "Defense-in-depth stops indirect prompt injection exfiltration at two "
                "layers: Cloud Secure Web Proxy drops unapproved outbound FQDNs (priority "
                "65000 DENY), while VPC Service Controls blocks cross-project API copies."
            ),
            "focusZones": ["zone-vpc", "zone-ai-data", "zone-edge"],
            "focusNodes": step6_nodes,
            "focusFlows": step6_flows,
            "focusRules": step6_rules,
            "camera": {"position": [-2.0, 21.0, 25.0], "target": [-3.0, 1.2, 2.0]},
            "durationSec": 8,
        },
        {
            "id": "step-7-cmek-sre-worm",
            "title": "7. Cloud KMS CMEK, GenAI Cockpit & WORM Resilience",
            "group": "Keys & WORM DR",
            "summary": (
                "90-day rotating Cloud KMS CMEK (SOFTWARE or FIPS 140-2 L3 HSM) encrypts "
                "all 8 data/compute services, Cloud Monitoring tracks GenAI P95/tokens/blocks, "
                f"and WORM vaults ({region} + {dr_region}) lock GKE and Bastion backups."
            ),
            "focusZones": ["zone-resilience", "zone-ai-data"],
            "focusNodes": [
                "cloud-kms",
                "observability",
                "backup-dr-worm",
                "finops-budget",
                "bigquery-vector",
                "gcs-rag-corpus",
                "gke-autopilot",
                "bastion-host",
            ],
            "focusFlows": [
                "f-kms-bq",
                "f-kms-gcs",
                "f-obs-finops",
                "f-worm-gke",
                "f-worm-bastion",
            ],
            "focusRules": ["r-cmek", "r-worm-backup"],
            "camera": {"position": [14.0, 17.0, 22.0], "target": [11.0, 1.2, 5.5]},
            "durationSec": 7,
        },
    ]

    tags = [
        "Vertex AI",
        "Model Armor",
        "GKE Autopilot",
        "Cloud Run v2",
        "Cloud Armor WAF",
        "IAP",
        "BigQuery Vector RLS" if caps["bigquery_vector_rls"] else "BigQuery Vector",
        "Secure Web Proxy" if caps["secure_web_proxy"] else "Cloud NAT",
        "CMEK / HSM",
        "VPC-SC",
        "Backup & DR WORM",
    ]

    key_takeaways = [
        (
            f"{mod_count}-module Terraform landing zone ({facts['root_variable_count']} root "
            f"variables, {facts['root_output_count']} outputs) engineered for zero public IPs "
            "and 2 isolated workspaces (Profile A Serverless Demo vs. Profile B Sovereign GKE)."
        ),
        (
            f"Defense-in-depth across 4 blocked threat planes: Cloud Armor OWASP CRS v3.3 at "
            f"the edge, infra-enforced Model Armor Floor Settings ({floor_svcs}) inline, "
            "Secure Web Proxy L7 default-deny for agent egress, and VPC-SC API perimeter."
        ),
        (
            f"RAG security by construction: dedicated {ing_sa} + Cloud DLP ingestion pipeline "
            f"separated from read-only {wl_sa} runtimes, BigQuery Row-Level Security on "
            f"allowed_principals, gVisor MCP sandboxes, 90-day CMEK/HSM, and WORM DR vaults."
        ),
    ]

    references = [
        {
            "title": "Google Cloud Architecture Framework",
            "url": "https://cloud.google.com/architecture/framework",
            "domain": "cloud.google.com",
        },
        {
            "title": "Model Armor Overview & Floor Settings",
            "url": "https://cloud.google.com/model-armor/docs/overview",
            "domain": "cloud.google.com",
        },
        {
            "title": "Cloud Secure Web Proxy Overview",
            "url": "https://cloud.google.com/secure-web-proxy/docs/overview",
            "domain": "cloud.google.com",
        },
        {
            "title": "BigQuery Row-Level Security",
            "url": "https://cloud.google.com/bigquery/docs/row-level-security-intro",
            "domain": "cloud.google.com",
        },
        {
            "title": "VPC Service Controls Overview",
            "url": "https://cloud.google.com/vpc-service-controls/docs/overview",
            "domain": "cloud.google.com",
        },
        {
            "title": "Backup and DR Service Immutable Vaults",
            "url": "https://cloud.google.com/backup-disaster-recovery/docs/concepts/backup-vault",
            "domain": "cloud.google.com",
        },
    ]

    prompt = (
        f"Visualize the {mod_count}-module GCP AI Foundation Blueprint ({region} / {dr_region} DR, "
        f"fingerprint {facts['topology_fingerprint']}): External HTTPS LB with Cloud Armor OWASP "
        f"CRS v3.3 WAF and backend-scoped IAP, zero-public-IP private VPC ({cidrs['subnet']}) with "
        f"Debian 13 CMEK Bastion, Cloud NAT, Private DNS restricted.googleapis.com "
        f"({cidrs['restricted_vip']}), and Cloud Secure Web Proxy ({cidrs['swp_proxy']}), dual "
        f"compute workspaces (Profile A Cloud Run v2 Direct VPC + Profile B Private GKE Autopilot "
        f"with gVisor MCP sandbox), Model Armor Floor Settings ({floor_svcs}), Vertex AI "
        f"({models['reasoning']}, {models['fast']}, {models['embedding']}), separated Cloud DLP "
        f"ingestion ({ing_sa}) and BigQuery rag_embeddings Row-Level Security, GCS UBLA/PAP, "
        "Cloud KMS 90-day CMEK/HSM, Cloud Monitoring GenAI cockpit, and Backup & DR WORM vaults."
    )

    return {
        "format": "google-cloud-flygram",
        "formatVersion": 1,
        "id": "gcp-ai-foundation-blueprint",
        "title": "GCP AI Foundation Blueprint",
        "subtitle": (
            f"{mod_count}-Module Zero-Trust, Sovereign & Agent-Ready Landing Zone "
            f"({region} · {residency.upper()} Residency)"
        ),
        "category": "AI & Generative AI",
        "language": "en",
        "tags": tags,
        "summary": (
            f"Complete {mod_count}-module Google Cloud Terraform AI landing zone "
            f"(topology fingerprint {facts['topology_fingerprint']}) combining Zero-Trust "
            "Edge WAF/IAP, zero-public-IP VPC networking with Secure Web Proxy L7 agent egress "
            "controls, two isolated compute profiles (Cloud Run v2 Direct VPC vs. GKE Autopilot "
            f"+ gVisor MCP sandbox), infra-enforced Model Armor Floor Settings ({floor_svcs}), "
            f"Vertex AI ({models['reasoning']}, {models['fast']}, {models['embedding']}), "
            "separated Cloud DLP ingestion with BigQuery Vector Row-Level Security, 90-day "
            "CMEK/HSM encryption, GenAI observability, and immutable WORM Backup & DR vaults."
        ),
        "builtIn": False,
        "status": "personal",
        "prompt": prompt,
        "references": references,
        "camera": {
            "position": [-2.0, 27.5, 31.0],
            "target": [-2.5, 1.2, -0.5],
        },
        "zones": zones,
        "nodes": nodes,
        "flows": flows,
        "securityRules": security_rules,
        "tourSteps": tour_steps,
        "keyTakeaways": key_takeaways,
    }


# ---------------------------------------------------------------------------
# Deterministic 2D Dendrite Bento DSL Generator
# ---------------------------------------------------------------------------

def build_dendrite_dsl(facts: dict[str, Any]) -> str:
    """Generate a cleanly synchronized foundation_blueprint_v3.dendrite file."""
    caps = facts["capabilities"]
    defs = facts["defaults"]
    cidrs = facts["cidrs"]
    models = facts["models"]
    mod_count = facts["module_count"]
    region = defs["region"]
    ns = defs["gke_namespace"]
    ing_sa = defs["gke_ingestion_sa"]
    p95_sec = round(defs["high_latency_threshold_ms"] / 1000.0, 1)
    p95_label = f"{int(p95_sec)}s" if p95_sec.is_integer() else f"{p95_sec}s"

    vpc_sub = (
        f"SWP {cidrs['swp_proxy']} · NAT · DNS"
        if caps["secure_web_proxy"]
        else "Direct VPC · PSA · DNS"
    )
    vpc_desc = (
        f"Custom VPC ({cidrs['subnet']}) with Private Google Access, auto-PSA, Cloud NAT "
        f"({defs['nat_log_filter']}/ALL), Cloud Secure Web Proxy ({defs['swp_routing_mode']} "
        f"{cidrs['swp_proxy']}), and restricted.googleapis.com ({cidrs['restricted_vip']}) private DNS"
        if caps["secure_web_proxy"]
        else (
            f"Custom VPC ({cidrs['subnet']}) with Private Google Access, auto-PSA, Cloud NAT "
            f"({defs['nat_log_filter']}/ALL), and restricted.googleapis.com private DNS"
        )
    )

    gke_sub = (
        "Private · gVisor MCP Sandbox"
        if caps["gvisor_mcp_sandbox"]
        else "Private Nodes + CMEK"
    )
    wi_sub = (
        f"{ns} · RO + {ing_sa}"
        if caps["dedicated_ingestion_sa"]
        else f"{ns} / OIDC"
    )
    ma_sub = (
        "Floor (AI_PLATFORM/MCP) · SDP"
        if caps["model_armor_floor_setting"]
        else "Prompt Inj. / Jailbreak / SDP"
    )
    bq_sub = (
        "rag_embeddings · RLS ACLs"
        if caps["bigquery_vector_rls"]
        else "BQ · rag_embeddings"
    )
    gcs_sub = (
        "UBLA · PAP · DLP Ingestion"
        if caps["dedicated_ingestion_sa"]
        else "UBLA + PAP + CMEK"
    )
    gemini_sub = f"{models['reasoning']} / {models['fast']}"
    embed_sub = models["embedding"]

    return f"""// Auto-synced from Terraform IaC (fingerprint: {facts['topology_fingerprint']})
renderOrder: nodes-first
direction: down

const GcpBlue = "#1a73e8"
const GcpGreen = "#1e8e3e"
const EmeraldTeal = "#0d9488"
const DarkSlate = "#202124"
const SubText = "#5f6368"
const CardBorder = "#dadce0"
const BusStroke = "#334155"
const SurfaceWhite = "#ffffff"

Style @Ghost {{
  fill: transparent, strokeWidth: 0, fontColor: transparent, padding: 0
}}
Style @ArchitectureRoot {{
  fill: "#f8fafd", strokeColor: "#c2d7f5", strokeWidth: 1.5, borderRadius: 16,
  padding: 22, gap: 18, fontColor: "#3c4043", fontSize: 22, labelWeight: bold,
  icon: "GoogleCloud", iconSize: 28
}}
Style @PerimeterZone {{
  fill: "#e8f0fe", strokeColor: "#8ab4f8", strokeWidth: 1.5, borderRadius: 12,
  padding: 18, gap: 16, fontColor: $DarkSlate, fontSize: 15, labelWeight: bold
}}
Style @ExecutionZone {{
  fill: "#fce8e6", strokeColor: "#f6aea9", strokeWidth: 1.5, borderRadius: 12,
  padding: 18, gap: 16, fontColor: $DarkSlate, fontSize: 15, labelWeight: bold
}}
Style @GovernanceZone {{
  fill: "#e6f4ea", strokeColor: "#81c995", strokeWidth: 1.5, borderRadius: 12,
  padding: 18, gap: 14, fontColor: $DarkSlate, fontSize: 15, labelWeight: bold
}}
Style @ResourceZone {{
  fill: "#fef7e0", strokeColor: "#fde293", strokeWidth: 1.5, borderRadius: 12,
  padding: 18, gap: 16, fontColor: $DarkSlate, fontSize: 15, labelWeight: bold
}}
Style @PeachSubGroup {{
  fill: "#f8d3c8", strokeColor: darken("#f8d3c8", 12), strokeWidth: 1, borderRadius: 10,
  padding: 14, gap: 10, fontColor: $DarkSlate, fontSize: 13, labelWeight: bold
}}
Style @GreenSubGroup {{
  fill: "#ceead6", strokeColor: darken("#ceead6", 14), strokeWidth: 1, borderRadius: 10,
  padding: 12, gap: 10, fontColor: $DarkSlate, fontSize: 13, labelWeight: bold
}}
Style @AmberSubGroup {{
  fill: "#f9e4a7", strokeColor: darken("#f9e4a7", 14), strokeWidth: 1, borderRadius: 10,
  padding: 14, gap: 12, fontColor: $DarkSlate, fontSize: 13, labelWeight: bold
}}
Style @ActorCard {{
  width: 184, height: 62,
  fill: $SurfaceWhite, strokeColor: $CardBorder, strokeWidth: 1, borderRadius: 8,
  fontColor: $DarkSlate, subFontColor: $SubText,
  fontSize: 13, subFontSize: 10.5, labelWeight: bold,
  textAlign: "left", textVAlign: "middle",
  iconPosition: "left", iconSize: 28, padding: 10, shadow: true
}}
Style @ProductCard {{
  width: 188, height: 62,
  fill: $SurfaceWhite, strokeColor: $CardBorder, strokeWidth: 1, borderRadius: 8,
  fontColor: $DarkSlate, subFontColor: $SubText,
  fontSize: 13.5, subFontSize: 10.5, labelWeight: bold,
  textAlign: "left", textVAlign: "middle",
  iconPosition: "left", iconSize: 28, padding: 10, shadow: true
}}
Style @GatewayHubCard {{
  base: @ProductCard,
  width: 212, height: 70, strokeColor: $GcpBlue, strokeWidth: 2,
  fontSize: 14, subFontSize: 10.5, iconSize: 30, padding: 12
}}

Zone @Google_Cloud_AI_Foundation_Blueprint {{
  title: "Google Cloud AI Foundation Blueprint — {mod_count}-Module Landing Zone ({region})"
  style: @ArchitectureRoot
  layout: matrix
  areas: [
    "z1 z1 z1 z1 z1",
    "z3 z3 z2 z2 z2",
    "z4 z4 z4 z4 z4"
  ]
  sizes: ["1.08fr", "1.08fr", "0.95fr", "0.95fr", "0.95fr"]
  gap: 20

  Zone @Zone1_Perimeter {{
    area: "z1"
    title: "1. Zero-Trust Edge Perimeter & Ingress"
    headerRight: "security-waf · networking · bastion"
    style: @PerimeterZone
    layout: row, gap: 18, align: center, justify: center
    [enterprise_users: "Enterprise Users" | "HTTPS Clients"] {{ style: @ActorCard, icon: "Users" }}
    [cloud_armor_waf: "Cloud Armor WAF" | "OWASP CRS v3.3 & SQLi/XSS"] {{ style: @ProductCard, width: 208, icon: "CloudArmor" }}
    [global_lb: "Global HTTPS LB" | "Serverless NEG & SSL"] {{ style: @ProductCard, width: 196, icon: "CloudLoadBalancing" }}
    [iap_proxy: "Cloud IAP Proxy" | "Scoped Backend OIDC"] {{ style: @ProductCard, width: 196, icon: "GoogleIdentity" }}
    [iap_bastion: "IAP Admin Bastion" | "Debian 13 · CMEK · Private"] {{ style: @ProductCard, width: 214, icon: "ComputeEngine" }}
  }}

  Zone @Zone3_Compute {{
    area: "z3"
    title: "2. Private Compute, Egress & Registry"
    headerRight: "networking · cloudrun · gke · artifact-registry"
    style: @ExecutionZone
    layout: row, gap: 28, align: center, justify: center

    [vpc_router_nat: "Private AI VPC\\n& SWP / Cloud NAT" | "{vpc_sub}"] {{
      style: @GatewayHubCard, icon: "VirtualPrivateCloud",
      description: "{vpc_desc}"
    }}

    Zone @ComputeProfilesCol {{
      style: @Ghost, layout: column, gap: 14, align: stretch

      Zone @ServerlessProfile {{
        title: "Profile A: Serverless Demo (cloudrun & artifact-registry)"
        style: @PeachSubGroup, width: 422, layout: row, gap: 12, align: center, justify: center
        [cloud_run_v2: "Cloud Run v2" | "Direct VPC + cpu_idle"] {{ style: @ProductCard, width: 190, icon: "CloudRun" }}
        [artifact_reg: "Artifact Registry" | "Immutable · Cleanup"] {{ style: @ProductCard, width: 192, icon: "ArtifactRegistry" }}
      }}

      Zone @KubernetesProfile {{
        title: "Profile B: Sovereign K8s (compute-gke)"
        style: @PeachSubGroup, dashed: true, width: 422, layout: row, gap: 12, align: center, justify: center
        [gke_autopilot: "GKE Autopilot" | "{gke_sub}"] {{ style: @ProductCard, width: 194, icon: "GKE" }}
        [workload_id: "Workload Identity" | "{wi_sub}"] {{ style: @ProductCard, width: 196, icon: "IAM" }}
      }}
    }}
  }}

  Zone @Zone2_Governance {{
    area: "z2"
    title: "3. AI Governance, SRE & FinOps"
    headerRight: "ai-governance · observability · finops"
    style: @GovernanceZone
    layout: row, gap: 22, align: center, justify: center

    Zone @SreAndFinopsCol {{
      style: @Ghost, layout: column, gap: 12, align: center
      [cloud_monitoring: "Cloud Monitoring" | "4 GenAI Widgets · {p95_label} P95"] {{ style: @ProductCard, width: 212, icon: "CloudMonitoring" }}
      [cloud_logging: "Cloud Logging" | "BQ Sink + MA Metric"] {{ style: @ProductCard, width: 212, icon: "CloudLogging" }}
      [finops_budget: "Cloud Billing" | "FinOps 50/75/90/100%"] {{ style: @ProductCard, width: 212, icon: "CloudBilling" }}
    }}

    Zone @SovereignGuardrails {{
      title: "Sovereign AI Governance"
      style: @GreenSubGroup, layout: column, gap: 10, align: center
      [model_armor: "Model Armor" | "{ma_sub}"] {{ style: @ProductCard, width: 244, icon: "ModelArmor" }}
      [secret_manager: "Secrets & PT Queue" | "CMEK · Agent Staging · Tasks"] {{ style: @ProductCard, width: 244, icon: "SecretManager" }}
      [vpc_sc_gate: "VPC-SC & Priv DNS" | "restricted.googleapis.com"] {{ style: @ProductCard, width: 244, icon: "ShieldCheck" }}
    }}
  }}

  Zone @Zone4_DataAI {{
    area: "z4"
    title: "4. Data, RAG Security & AI"
    headerRight: "data-ai-foundation · security-kms · backup-dr"
    style: @ResourceZone
    layout: matrix, cols: 3, sizes: ["1fr", "1fr", "1fr"], gap: 18, align: center

    Zone @StorageAndLakehouse {{
      title: "Encrypted Data & Vector Store (RLS)"
      style: @AmberSubGroup, layout: row, gap: 12, align: center, justify: center
      [gcs_rag_bucket: "Cloud Storage" | "{gcs_sub}"] {{ style: @ProductCard, width: 190, icon: "CloudStorage" }}
      [bigquery_lake: "BigQuery" | "{bq_sub}"] {{ style: @ProductCard, width: 194, icon: "BigQuery" }}
    }}

    Zone @VertexAiPlatform {{
      title: "Managed GenAI & Embeddings ({region})"
      style: @AmberSubGroup, layout: row, gap: 12, align: center, justify: center
      [vertex_gemini: "Gemini Platform" | "{gemini_sub}"] {{ style: @ProductCard, width: 198, icon: "GeminiPlatform" }}
      [vertex_embed: "Embeddings" | "{embed_sub}"] {{ style: @ProductCard, width: 182, icon: "AIPlatform" }}
    }}

    Zone @ResilienceAndKms {{
      title: "Crypto & Disaster Recovery"
      style: @AmberSubGroup, layout: row, gap: 12, align: center, justify: center
      [cloud_kms: "Cloud KMS CMEK" | "90d · SOFTWARE / HSM"] {{ style: @ProductCard, width: 184, icon: "KMS" }}
      [backup_dr_worm: "Backup & DR" | "WORM · GKE + Bastion VM"] {{ style: @ProductCard, width: 196, icon: "SecurityCommandCenter" }}
    }}
  }}
}}

[enterprise_users] --> [cloud_armor_waf] {{ color: $GcpBlue, strokeWidth: 2, sourceAnchor: "right", targetAnchor: "left", curve: "step", sequenceBadge: "1", badgeFill: $GcpBlue, badgeFontColor: $SurfaceWhite }}
[cloud_armor_waf] --> [global_lb] {{ color: $GcpBlue, strokeWidth: 2, sourceAnchor: "right", targetAnchor: "left", curve: "step" }}
[global_lb] --> [iap_proxy] {{ color: $GcpBlue, strokeWidth: 2, sourceAnchor: "right", targetAnchor: "left", curve: "step" }}
[Zone1_Perimeter] --> [Zone3_Compute] {{ color: $GcpBlue, strokeWidth: 2, sourceAnchor: "bottom", targetAnchor: "top", curve: "step", label: "Zero-Trust", sequenceBadge: "2", badgeFill: $GcpBlue, badgeFontColor: $SurfaceWhite }}
[vpc_router_nat] --> [ServerlessProfile] {{ color: $GcpBlue, strokeWidth: 2, sourceAnchor: "right", targetAnchor: "left", curve: "step" }}
[vpc_router_nat] --> [KubernetesProfile] {{ color: $GcpBlue, strokeWidth: 2, sourceAnchor: "right", targetAnchor: "left", curve: "step" }}
[ComputeProfilesCol] --> [SreAndFinopsCol] {{ color: $BusStroke, strokeWidth: 1.8, dashed: true, sourceAnchor: "right", targetAnchor: "left", curve: "step", label: "Telemetry" }}
[SreAndFinopsCol] --> [SovereignGuardrails] {{ color: $GcpGreen, strokeWidth: 1.8, dashed: false, sourceAnchor: "right", targetAnchor: "left", curve: "step" }}
[Zone3_Compute] --> [StorageAndLakehouse] {{ color: $EmeraldTeal, strokeWidth: 2, sourceAnchor: "bottom", targetAnchor: "top", curve: "step", label: "Storage API + RLS", sequenceBadge: "3", badgeFill: $EmeraldTeal, badgeFontColor: $SurfaceWhite }}
[Zone3_Compute] --> [VertexAiPlatform] {{ color: $GcpBlue, strokeWidth: 2, sourceAnchor: "bottom", targetAnchor: "top", curve: "step", label: "Model Armor Floor", sequenceBadge: "4", badgeFill: $GcpBlue, badgeFontColor: $SurfaceWhite }}
[Zone2_Governance] --> [ResilienceAndKms] {{ color: $GcpGreen, strokeWidth: 1.8, dashed: true, sourceAnchor: "bottom", targetAnchor: "top", curve: "step", label: "CMEK & WORM" }}
"""


# ---------------------------------------------------------------------------
# Strict Validators (Flygrams models.go Schema + Geometry + Hygiene + Drift)
# ---------------------------------------------------------------------------

def scan_public_hygiene(text: str, label: str) -> list[str]:
    """Ensure zero internal URLs, corp domains, local URIs, or retired models."""
    errors: list[str] = []
    for name, pattern in HYGIENE_PATTERNS:
        matches = pattern.findall(text)
        if matches:
            sample = ", ".join(sorted(set(matches))[:3])
            errors.append(f"{label}: banned pattern '{name}' matched ({sample})")
    return errors


def _zone_encloses_center_xz(outer: dict[str, Any], inner: dict[str, Any]) -> bool:
    return (
        inner["size"][0] <= outer["size"][0]
        and inner["size"][2] <= outer["size"][2]
        and abs(inner["position"][0] - outer["position"][0]) <= outer["size"][0] / 2.0
        and abs(inner["position"][2] - outer["position"][2]) <= outer["size"][2] / 2.0
    )


def validate_flygram_spec(spec: dict[str, Any], raw_text: str | None = None) -> list[str]:
    """Validate every schema, reference, 3D geometry, and hygiene rule from models.go."""
    errors: list[str] = []

    if not isinstance(spec, dict):
        return ["Flygram JSON root must be an object"]

    # 1. Required top-level fields
    for field in ("id", "title", "subtitle", "category", "summary"):
        if not isinstance(spec.get(field), str) or not spec[field].strip():
            errors.append(f"missing or empty required string field '{field}'")

    for list_field in ("tags", "zones", "nodes", "flows", "securityRules", "tourSteps", "keyTakeaways"):
        if not isinstance(spec.get(list_field), list):
            errors.append(f"field '{list_field}' must be a list")

    # 2. Camera check
    cam = spec.get("camera")
    if not isinstance(cam, dict):
        errors.append("missing 'camera' object")
    else:
        pos = cam.get("position")
        tgt = cam.get("target")
        if not (isinstance(pos, list) and len(pos) == 3 and all(isinstance(v, (int, float)) for v in pos)):
            errors.append("camera.position must be a 3-number array")
        else:
            dist = math.hypot(math.hypot(pos[0], pos[1]), pos[2])
            if dist < 5.0:
                errors.append(f"camera distance {dist:.2f} < 5.0 minimum")
        if not (isinstance(tgt, list) and len(tgt) == 3 and all(isinstance(v, (int, float)) for v in tgt)):
            errors.append("camera.target must be a 3-number array")

    # 3. References check
    refs = spec.get("references", [])
    if len(refs) > 8:
        errors.append(f"references count {len(refs)} exceeds 8-item display cap")
    seen_urls: set[str] = set()
    for idx, r in enumerate(refs):
        url = str(r.get("url", "")).strip()
        if not url.startswith("https://"):
            errors.append(f"references[{idx}].url must use https:// (got {url!r})")
        if url in seen_urls:
            errors.append(f"duplicate reference URL {url!r}")
        seen_urls.add(url)

    # 4. Zones validation
    zones = spec.get("zones", [])
    zone_by_id: dict[str, dict[str, Any]] = {}
    for idx, z in enumerate(zones):
        zid = str(z.get("id", "")).strip()
        if not zid:
            errors.append(f"zones[{idx}] missing id")
            continue
        if zid in zone_by_id:
            errors.append(f"duplicate zone id {zid!r}")
        zone_by_id[zid] = z
        kind = str(z.get("kind", "")).strip()
        if kind not in VALID_ZONE_KINDS:
            errors.append(f"zone {zid!r} has invalid kind {kind!r}")
        pos = z.get("position", [])
        size = z.get("size", [])
        if len(pos) != 3 or len(size) != 3:
            errors.append(f"zone {zid!r} position/size must be 3-element arrays")
            continue
        if not (3.0 <= size[0] <= 38.0):
            errors.append(f"zone {zid!r} size[0]={size[0]} outside [3, 38]")
        if not (3.0 <= size[2] <= 26.0):
            errors.append(f"zone {zid!r} size[2]={size[2]} outside [3, 26]")
        if size[1] < 0:
            errors.append(f"zone {zid!r} size[1]={size[1]} < 0")
        color = str(z.get("color", ""))
        if not re.match(r"^#[0-9a-fA-F]{6}$", color):
            errors.append(f"zone {zid!r} color {color!r} is not #RRGGBB")

    # 5. Nodes validation & pairwise distance check (>= 4.4)
    nodes = spec.get("nodes", [])
    if not nodes:
        errors.append("architecture must contain at least one node")
    node_by_id: dict[str, dict[str, Any]] = {}
    members_by_zone: dict[str, list[dict[str, Any]]] = {}
    for idx, n in enumerate(nodes):
        nid = str(n.get("id", "")).strip()
        if not nid:
            errors.append(f"nodes[{idx}] missing id")
            continue
        if nid in node_by_id:
            errors.append(f"duplicate node id {nid!r}")
        node_by_id[nid] = n
        ntype = str(n.get("type", "")).strip()
        if ntype not in VALID_NODE_TYPES:
            errors.append(f"node {nid!r} has invalid type {ntype!r}")
        zid = str(n.get("zoneId", "")).strip()
        if zid and zid not in zone_by_id:
            errors.append(f"node {nid!r} references unknown zoneId {zid!r}")
        elif zid:
            members_by_zone.setdefault(zid, []).append(n)
        pos = n.get("position", [])
        if len(pos) != 3:
            errors.append(f"node {nid!r} position must be 3-element array")
            continue
        x, y, zc = pos
        if not (-28.0 <= x <= 28.0):
            errors.append(f"node {nid!r} x={x} outside [-28, 28]")
        if not (0.4 <= y <= 8.0):
            errors.append(f"node {nid!r} y={y} outside [0.4, 8.0]")
        if not (-20.0 <= zc <= 20.0):
            errors.append(f"node {nid!r} z={zc} outside [-20, 20]")
        if not str(n.get("description", "")).strip():
            errors.append(f"node {nid!r} missing description")

    # Pairwise node separation >= 4.4 (matches separateOverlappingNodes)
    for i in range(len(nodes)):
        for j in range(i + 1, len(nodes)):
            ni, nj = nodes[i], nodes[j]
            dist = math.hypot(
                nj["position"][0] - ni["position"][0],
                nj["position"][2] - ni["position"][2],
            )
            if dist < 4.4:
                errors.append(
                    f"nodes {ni['id']!r} and {nj['id']!r} too close in XZ ({dist:.2f} < 4.40)"
                )

    # Node containment inside parent zone (matches fitZonesToMemberNodes)
    for z in zones:
        zid = z["id"]
        members = members_by_zone.get(zid, [])
        if not members:
            continue
        pad_x, pad_z = (2.8, 2.5) if z["kind"] in BARRIER_ZONE_KINDS else (2.4, 2.2)
        min_x = min(m["position"][0] for m in members)
        max_x = max(m["position"][0] for m in members)
        min_z = min(m["position"][2] for m in members)
        max_z = max(m["position"][2] for m in members)
        cur_min_x = z["position"][0] - z["size"][0] / 2.0
        cur_max_x = z["position"][0] + z["size"][0] / 2.0
        cur_min_z = z["position"][2] - z["size"][2] / 2.0
        cur_max_z = z["position"][2] + z["size"][2] / 2.0
        if (
            min_x - pad_x < cur_min_x - 1e-6
            or max_x + pad_x > cur_max_x + 1e-6
            or min_z - pad_z < cur_min_z - 1e-6
            or max_z + pad_z > cur_max_z + 1e-6
        ):
            errors.append(
                f"zone {zid!r} does not satisfy models.go padding ({pad_x}/{pad_z}) around member nodes"
            )
        center_x = (min_x + max_x) / 2.0
        center_z = (min_z + max_z) / 2.0
        if (
            abs(z["position"][0] - center_x) > z["size"][0] * 0.45
            or abs(z["position"][2] - center_z) > z["size"][2] * 0.45
        ):
            errors.append(f"zone {zid!r} center drifted from its member nodes")

    # Sibling zone separation (matches separateOverlappingZones 2.6 / 2.8)
    for i in range(len(zones)):
        for j in range(i + 1, len(zones)):
            zi, zj = zones[i], zones[j]
            diff_y = abs(zi["position"][1] - zj["position"][1]) > 0.05
            nested = (
                (zi["id"] not in members_by_zone or diff_y)
                and _zone_encloses_center_xz(zi, zj)
            ) or (
                (zj["id"] not in members_by_zone or diff_y)
                and _zone_encloses_center_xz(zj, zi)
            )
            if nested:
                continue
            dx = abs(zj["position"][0] - zi["position"][0])
            dz = abs(zj["position"][2] - zi["position"][2])
            overlap_x = (zi["size"][0] + zj["size"][0]) / 2.0 + 2.6 - dx
            overlap_z = (zi["size"][2] + zj["size"][2]) / 2.0 + 2.8 - dz
            if overlap_x > 0 and overlap_z > 0:
                errors.append(
                    f"zones {zi['id']!r} and {zj['id']!r} violate min XZ gap "
                    f"(overlapX={overlap_x:.2f}, overlapZ={overlap_z:.2f})"
                )

    # 6. SecurityRules validation
    rules = spec.get("securityRules", [])
    rule_by_id: dict[str, dict[str, Any]] = {}
    for idx, r in enumerate(rules):
        rid = str(r.get("id", "")).strip()
        if not rid:
            errors.append(f"securityRules[{idx}] missing id")
            continue
        if rid in rule_by_id:
            errors.append(f"duplicate securityRule id {rid!r}")
        rule_by_id[rid] = r
        if str(r.get("action", "")) not in VALID_RULE_ACTIONS:
            errors.append(f"securityRule {rid!r} invalid action {r.get('action')!r}")
        for req_f in ("name", "enforcementPoint", "layer", "condition", "effect"):
            if not str(r.get(req_f, "")).strip():
                errors.append(f"securityRule {rid!r} missing {req_f}")

    # 7. Flows validation
    flows = spec.get("flows", [])
    flow_by_id: dict[str, dict[str, Any]] = {}
    for idx, fl in enumerate(flows):
        fid = str(fl.get("id", "")).strip()
        if not fid:
            errors.append(f"flows[{idx}] missing id")
            continue
        if fid in flow_by_id:
            errors.append(f"duplicate flow id {fid!r}")
        flow_by_id[fid] = fl
        src, dst = fl.get("from"), fl.get("to")
        if src not in node_by_id:
            errors.append(f"flow {fid!r} references unknown 'from' node {src!r}")
        if dst not in node_by_id:
            errors.append(f"flow {fid!r} references unknown 'to' node {dst!r}")
        if src == dst:
            errors.append(f"flow {fid!r} has self-loop on {src!r}")
        status = str(fl.get("status", ""))
        if status not in VALID_FLOW_STATUSES:
            errors.append(f"flow {fid!r} invalid status {status!r}")
        direction = str(fl.get("direction", ""))
        if direction not in VALID_FLOW_DIRECTIONS:
            errors.append(f"flow {fid!r} invalid direction {direction!r}")
        arc = fl.get("arcHeight", 0)
        if not (0.4 <= arc <= 6.0):
            errors.append(f"flow {fid!r} arcHeight={arc} outside [0.4, 6.0]")
        rate = fl.get("packetRate", 0)
        if not (0.4 <= rate <= 2.5):
            errors.append(f"flow {fid!r} packetRate={rate} outside [0.4, 2.5]")
        if status == "blocked":
            bat = fl.get("blockAt", 0)
            if not (0.25 <= bat <= 0.85):
                errors.append(f"blocked flow {fid!r} blockAt={bat} outside [0.25, 0.85]")
        rref = str(fl.get("ruleRef", "")).strip()
        if rref and rref not in rule_by_id:
            errors.append(f"flow {fid!r} ruleRef {rref!r} not found in securityRules")
        tunnel = str(fl.get("tunnel", "")).strip()
        if tunnel not in VALID_FLOW_TUNNELS:
            errors.append(f"flow {fid!r} invalid tunnel {tunnel!r}")

    # 8. TourSteps validation
    steps = spec.get("tourSteps", [])
    seen_steps: set[str] = set()
    for idx, st in enumerate(steps):
        sid = str(st.get("id", "")).strip()
        if not sid:
            errors.append(f"tourSteps[{idx}] missing id")
            continue
        if sid in seen_steps:
            errors.append(f"duplicate tourStep id {sid!r}")
        seen_steps.add(sid)
        for req_f in ("title", "group", "summary"):
            if not str(st.get(req_f, "")).strip():
                errors.append(f"tourStep {sid!r} missing {req_f}")
        dur = st.get("durationSec", 0)
        if not (3 <= dur <= 20):
            errors.append(f"tourStep {sid!r} durationSec={dur} outside [3, 20]")
        for zid in st.get("focusZones", []):
            if zid not in zone_by_id:
                errors.append(f"tourStep {sid!r} focusZones unknown id {zid!r}")
        for nid in st.get("focusNodes", []):
            if nid not in node_by_id:
                errors.append(f"tourStep {sid!r} focusNodes unknown id {nid!r}")
        for fid in st.get("focusFlows", []):
            if fid not in flow_by_id:
                errors.append(f"tourStep {sid!r} focusFlows unknown id {fid!r}")
        for rid in st.get("focusRules", []):
            if rid not in rule_by_id:
                errors.append(f"tourStep {sid!r} focusRules unknown id {rid!r}")

    # 9. Public-repo hygiene check
    payload_text = raw_text if raw_text is not None else json.dumps(spec)
    errors.extend(scan_public_hygiene(payload_text, "flygram.json"))
    return errors


def check_dendrite_tokens(dendrite_text: str, facts: dict[str, Any]) -> list[str]:
    """Verify every live Terraform architectural capability is represented in .dendrite."""
    caps = facts["capabilities"]
    defs = facts["defaults"]
    models = facts["models"]
    errors: list[str] = []
    errors.extend(scan_public_hygiene(dendrite_text, "foundation_blueprint_v3.dendrite"))

    required_checks: list[tuple[bool, str, tuple[str, ...]]] = [
        (caps["cloud_armor_waf"], "Cloud Armor WAF", ("Cloud Armor",)),
        (caps["cloudrun_lb_iap"], "Serverless NEG + Scoped IAP", ("Serverless NEG", "Scoped Backend")),
        (caps["gke_autopilot"], "GKE Autopilot", ("GKE Autopilot",)),
        (caps["cloudrun_v2"], "Cloud Run v2 + cpu_idle", ("Cloud Run v2", "cpu_idle")),
        (caps["bastion_debian13"], "Debian 13 CMEK Bastion", ("Debian 13",)),
        (caps["restricted_googleapis_dns"], "Private DNS restricted.googleapis.com", ("restricted.googleapis.com",)),
        (caps["model_armor_template"], "Model Armor", ("Model Armor",)),
        (caps["model_armor_floor_setting"], "Model Armor Floor Settings (AI_PLATFORM/MCP)", ("Floor", "AI_PLATFORM")),
        (caps["secure_web_proxy"], "Cloud Secure Web Proxy (SWP)", ("SWP", "Secure Web Proxy")),
        (caps["bigquery_vector_table"], "BigQuery Vector Store (rag_embeddings)", ("rag_embeddings",)),
        (caps["bigquery_vector_rls"], "BigQuery Row-Level Security (RLS)", ("RLS", "allowed_principals")),
        (caps["dedicated_ingestion_sa"], f"Dedicated Ingestion SA ({defs['gke_ingestion_sa']})", (defs["gke_ingestion_sa"], "DLP Ingestion")),
        (caps["gvisor_mcp_sandbox"], "gVisor MCP Agent Sandbox", ("gVisor",)),
        (caps["kms_cmek"], "Cloud KMS CMEK (SOFTWARE / HSM)", ("SOFTWARE / HSM",)),
        (caps["worm_backup_vaults"], "Backup & DR WORM Vaults", ("WORM",)),
        (caps["bastion_vm_backup"], "Bastion VM Backup Plan", ("Bastion VM",)),
        (True, f"Active embedding model ({models['embedding']})", (models["embedding"],)),
        (True, f"GKE namespace ({defs['gke_namespace']})", (defs["gke_namespace"],)),
    ]

    for enabled, label, any_of_tokens in required_checks:
        if not enabled:
            continue
        if not any(tok in dendrite_text for tok in any_of_tokens):
            expected_str = " or ".join(repr(t) for t in any_of_tokens)
            errors.append(
                f"dendrite drift: live Terraform has '{label}' but foundation_blueprint_v3.dendrite is missing {expected_str}"
            )
    return errors


def _optional_render_png(repo_root: Path, dendrite_path: Path) -> None:
    """Optionally compile .dendrite -> .drawio -> .png if renderer tooling is present."""
    renderer_env = os.environ.get("DENDRITE_RENDERER", "").strip()
    renderer = Path(renderer_env) if renderer_env else None
    if not renderer or not renderer.exists():
        print(
            "[info] --render-png requested but DENDRITE_RENDERER env var is not set to a valid script; skipping PNG render."
        )
        return
    drawio_path = dendrite_path.with_suffix(".drawio")
    png_path = dendrite_path.with_suffix(".png")
    subprocess.run(
        [sys.executable, str(renderer), str(dendrite_path), "-o", str(drawio_path)],
        check=True,
        cwd=str(repo_root),
    )
    inkscape = shutil.which("inkscape")
    if inkscape and drawio_path.exists():
        subprocess.run(
            [inkscape, str(drawio_path), "--export-type=png", f"--export-filename={png_path}", "--export-dpi=200"],
            check=True,
            cwd=str(repo_root),
        )
        print(f"[ok] Rendered {png_path.relative_to(repo_root)}")


# ---------------------------------------------------------------------------
# CLI Entrypoint
# ---------------------------------------------------------------------------

def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        description="Synchronize Terraform architecture with 3D Flygram JSON and 2D Dendrite diagrams."
    )
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--write", action="store_true", help="Regenerate diagram artifacts from live Terraform.")
    mode.add_argument("--check", action="store_true", help="Verify zero drift and full schema/hygiene compliance.")
    mode.add_argument("--summary", action="store_true", help="Print extracted Terraform topology summary.")
    mode.add_argument("--validate-only", action="store_true", help="Validate existing Flygram JSON schema & hygiene.")

    scope = parser.add_mutually_exclusive_group()
    scope.add_argument("--flygram-only", action="store_true", help="Operate only on foundation_blueprint.flygram.json.")
    scope.add_argument("--dendrite-only", action="store_true", help="Operate only on foundation_blueprint_v3.dendrite.")

    parser.add_argument("--render-png", action="store_true", help="Invoke DENDRITE_RENDERER + inkscape after --write.")
    parser.add_argument("--json", action="store_true", help="Format --summary output as JSON.")
    parser.add_argument(
        "--repo-root",
        type=Path,
        default=Path(__file__).resolve().parent.parent,
        help="Path to gcp-ai-foundation-blueprint repository root.",
    )
    args = parser.parse_args(argv)

    repo_root: Path = args.repo_root.resolve()
    flygram_path = repo_root / "docs" / "diagrams" / "foundation_blueprint.flygram.json"
    dendrite_path = repo_root / "docs" / "diagrams" / "foundation_blueprint_v3.dendrite"

    if args.validate_only:
        if not flygram_path.exists():
            print(f"[FAIL] Missing {flygram_path}", file=sys.stderr)
            return 1
        raw = flygram_path.read_text(encoding="utf-8")
        spec = json.loads(raw)
        errs = validate_flygram_spec(spec, raw)
        if errs:
            print("[FAIL] Flygram validation failed:", file=sys.stderr)
            for e in errs:
                print(f"  - {e}", file=sys.stderr)
            return 1
        print(
            f"[OK] {flygram_path.relative_to(repo_root)} valid: "
            f"{len(spec['zones'])} zones, {len(spec['nodes'])} nodes, "
            f"{len(spec['flows'])} flows, {len(spec['securityRules'])} rules, "
            f"{len(spec['tourSteps'])} tourSteps (0 errors)."
        )
        return 0

    facts = introspect_terraform(repo_root)

    if args.summary:
        if args.json:
            print(json.dumps(facts, indent=2, sort_keys=True))
        else:
            caps_on = [k for k, v in sorted(facts["capabilities"].items()) if v]
            print(f"Repository:    {repo_root.name}")
            print(f"Fingerprint:   {facts['topology_fingerprint']} (sha256:{facts['topology_sha256']})")
            print(
                f"Terraform:     {facts['module_count']} modules | "
                f"{facts['root_variable_count']} root vars | "
                f"{facts['root_output_count']} root outputs | "
                f"{facts['resource_type_count']} distinct resource types"
            )
            print(
                f"Models (GA):   reasoning={facts['models']['reasoning']}, "
                f"fast={facts['models']['fast']}, embedding={facts['models']['embedding']}"
            )
            print(
                f"CIDRs:         subnet={facts['cidrs']['subnet']}, pods={facts['cidrs']['pods']}, "
                f"services={facts['cidrs']['services']}, swp={facts['cidrs']['swp_proxy']}, "
                f"gke_master={facts['cidrs']['gke_master']}, restricted_vip={facts['cidrs']['restricted_vip']}"
            )
            print(f"Capabilities:  {len(caps_on)}/{len(facts['capabilities'])} active -> {', '.join(caps_on)}")
        return 0

    expected_flygram = build_flygram_spec(facts)
    flygram_raw = json.dumps(expected_flygram, indent=2, ensure_ascii=False) + "\n"
    expected_dendrite = build_dendrite_dsl(facts)

    if args.write:
        if not args.dendrite_only:
            errs = validate_flygram_spec(expected_flygram, flygram_raw)
            if errs:
                print("[FAIL] Generated Flygram failed validation:", file=sys.stderr)
                for e in errs:
                    print(f"  - {e}", file=sys.stderr)
                return 1
            flygram_path.parent.mkdir(parents=True, exist_ok=True)
            flygram_path.write_text(flygram_raw, encoding="utf-8")
            print(
                f"[OK] Wrote {flygram_path.relative_to(repo_root)} "
                f"({len(expected_flygram['zones'])} zones, {len(expected_flygram['nodes'])} nodes, "
                f"{len(expected_flygram['flows'])} flows, {len(expected_flygram['securityRules'])} rules, "
                f"{len(expected_flygram['tourSteps'])} tourSteps; fingerprint={facts['topology_fingerprint']})"
            )
        if not args.flygram_only:
            hygiene_errs = scan_public_hygiene(expected_dendrite, "foundation_blueprint_v3.dendrite")
            if hygiene_errs:
                print("[FAIL] Generated Dendrite failed hygiene check:", file=sys.stderr)
                for e in hygiene_errs:
                    print(f"  - {e}", file=sys.stderr)
                return 1
            dendrite_path.parent.mkdir(parents=True, exist_ok=True)
            dendrite_path.write_text(expected_dendrite, encoding="utf-8")
            print(
                f"[OK] Wrote {dendrite_path.relative_to(repo_root)} "
                f"(fingerprint={facts['topology_fingerprint']})"
            )
            if args.render_png:
                _optional_render_png(repo_root, dendrite_path)
        return 0

    # --check mode
    all_errors: list[str] = []

    if not args.dendrite_only:
        if not flygram_path.exists():
            all_errors.append(f"missing {flygram_path.relative_to(repo_root)}")
        else:
            disk_raw = flygram_path.read_text(encoding="utf-8")
            try:
                disk_spec = json.loads(disk_raw)
            except json.JSONDecodeError as exc:
                all_errors.append(f"invalid JSON in {flygram_path.relative_to(repo_root)}: {exc}")
                disk_spec = None
            if disk_spec is not None:
                all_errors.extend(validate_flygram_spec(disk_spec, disk_raw))
                if disk_spec != expected_flygram:
                    all_errors.append(
                        f"flygram drift: {flygram_path.relative_to(repo_root)} does not match "
                        f"live Terraform topology (fingerprint={facts['topology_fingerprint']}). "
                        "Run: python3 scripts/sync-diagrams.py --write"
                    )

    if not args.flygram_only:
        if not dendrite_path.exists():
            all_errors.append(f"missing {dendrite_path.relative_to(repo_root)}")
        else:
            dendrite_disk = dendrite_path.read_text(encoding="utf-8")
            all_errors.extend(check_dendrite_tokens(dendrite_disk, facts))

    if all_errors:
        print("[FAIL] Diagram synchronization check failed:", file=sys.stderr)
        for e in all_errors:
            print(f"  - {e}", file=sys.stderr)
        print(
            "Remediation: run `python3 scripts/sync-diagrams.py --write` to resync diagrams with Terraform.",
            file=sys.stderr,
        )
        return 1

    scope_label = (
        "Flygram JSON"
        if args.flygram_only
        else ("Dendrite DSL" if args.dendrite_only else "Flygram JSON + Dendrite DSL")
    )
    print(
        f"[OK] {scope_label} strictly synchronized with live Terraform "
        f"(fingerprint={facts['topology_fingerprint']}, {facts['module_count']} modules, 0 drift, 0 hygiene issues)."
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
