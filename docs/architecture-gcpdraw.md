# 🏗️ Schémas d'Architecture Officiels (Dendrite v3.3 Bento Matrix, 3D Flygram & GCP Draw)

Ce document centralise les **schémas d'architecture as-code** de **GCP AI Foundation Blueprint — Landing Zone & M1L1 Agentic Harness** selon trois standards synchronisés automatiquement avec le code Terraform live (`scripts/sync-diagrams.py`) :
1. **Dendrite v3.3 (Executive Standard 16:9 — Bento Matrix)** : Schéma haute-densité validé sans collision géométrique, exportable en **PNG Retina 2x**, **SVG interactif** et **Draw.io / Lucidchart (`.drawio`)**.
2. **3D Interactive Flygram JSON (`docs/diagrams/foundation_blueprint.flygram.json`)** : Représentation topologique 3D interactive (5 zones, 23 nœuds, 29 flux animés, 12 règles de sécurité et visite guidée en 7 étapes) générée de façon déterministe depuis les fichiers `.tf` et manifestes Kubernetes.
3. **GCP Draw DSL** : Spécification déclarative rapide importable dans les outils de schématisation Google Cloud.

---

## 🚀 Accès Rapide & Fichiers Sources Versionnés

| Format / Outil | Fichier / Lien Direct | Usage Recommandé |
| :--- | :--- | :--- |
| **🎨 Ouvrir dans Dendrite Studio (1-Click)** | [**Launch in Dendrite Studio ↗**](https://dendrite-758054785671.cr.gclb.goog/?src=jetski#z=zVrrctpIFv7PU3Qx2ZRdA1gIsMFVuzUyxsRlMAQRe3ayKVUjtUBroWZbki-ZTdU-xL7L_t9H2SfZc7p14-LYTjKZSVEBult9vnO_YMECh4mRgP-OScAdFlZdT4RRyfEEsyOPB8fE4XdByeZBGJG-vTrxY0b-TMo_1OlRg7XL-U5fMBaoLdZmDZZu9ZZMUN-ZMurLXc3pNNvZg6dU3Jg-jdSluqbX9Wa6Z8azKbuP5E7LPWwcZk91qXBOOMKWmw51bKalmydxaEaC36grG41mvdXKrxQutdn1wksouvJfuWRGDz4jP_UXHE79WnI93z8mkaBBuKKCBVGFhPLOa8-JFsdEqxCXB1GX-1xsnFtRx_GCOZwpfUqvNYSNFO0oFmzCeU4BALRd6jrl9P7kxvIPtu4cua3yBt16rVUhM8n5hDpeHMLSYaWU0dT1CpnTFay21xCCHOym1myU1arpfWTqsE9nzL9m3nwRHcPFvlMpeTaqvdznfO6zrs9jRIeLyVPtnK8xE96SRUz8wgNWYIq1Xc1l20y16azptp_DlF5gCnlRTB2uMfUqM54iV_XWDq5yyL17Zsdo2RuQXRus9nAbsntIGe38rpD7_JaJgAY22xTzodtkdIeY63an8yzb2Y25-fWYJyzksdhC7DL3CDx1W8oO0zuN31XKY0btBYScvuDxas1BnYbd3oTsAAUW7BW26_r-Jvwt8FoRfDMFrz0HfOPzJoLBdwd4mzHqbFl1Bj7brjdfCF7_huCN5YyJXZLvsCY9elzy6faLwWeS178BeDviAvMRAL9LqLeBwCI5fQgGqxh6VUw-G0y9yjPaU6y04b7dmMN4dlbYSdKnOp7zkpxKFrTaLq-olCJ40vC9OWYCn7kRiBmXrtK1pec4PkR4mS3GPPRUsZCeLaaLQkpEawkXFEoKTJoxK3if4E5sR5uCbP9hBYly-2OKsg883NGHN_EskeaMhvB0UcSVVMI6ukAq4SNtU5hJwbchSX1NEs2dcshRN7Qiah1wypzwk6ovLFlgWMa5dcbjwKHIu4U0V8ILsE6KvMhnWTlC5HFinJP8OMmP_-9f_wYS1SEwCmcHNECqRNLbY7HgK1a9Y2FU3y-XQhTW8XZpVvLpA49BGksaCe--BFUdBWN5Xyp_rJPCC_RV_tgg-NLVS640SeFVLn0ohSAEfL5cr2ltV4BCC5-0Wqf1yKcPJRmidC0RF_5ft7KCCySDyEAwACUTUr1GfmGCV6cixsrbmTOSP_GanAdzwcKwXFpA2AdHUGovh1ARCS96qN5Rl_z3PyRg0R0XNyg6-AbWg1LOJbZW9GXiEvyuUHpSZds2VMToiH8HOJ77kC6U3ss30FnIrDhkAgRU7mVL5B0ulck_SfnNdDo2QekePBCWP5BfSaa3NO4qW4MLkqc-ld7b0qaoWHJhAU-wl5gNrpBr40zePbo2zDHpTkxy26g1QDzm24F38LNprtEpeg1JvUZrZ1TlzfJiSXru8xn1LX-GJis_E8XD4EQSNZmAYs4HLZDLXh-JmoMn6dU7h-v0Bpw6J9SHkhCUJOl6dGWtBL9_yJg9N8ZkjCuKrg3G75ATakPydMjo_LT7IrLK_c4d0ANYSkYyMQ44gOQMZ-mBOyYGg2RP2cyjAYRLtKTusHeB72Ph3UKMelrMGFtStvlyFUesF8y9gCH5TwW_aFjJdsErGrlX6LWUJEnOVUhPegLIf8LmHkS3h02nWHcCaVEiDvDzHDpLeKMCTJraUVVkN6TMrPUYOzxEf4aH3K5sC-oh-GwFFAGlLEDsuxp3_xaA6VyPyUESES-NqdIzrEEEhpfe1GragS4lD7v4dnopbTvDuZ4pMllfeSKKqZ8QTDrAksNCW3irRN1dwMuXiITsKXqSmrYPyosWmbyTqG3YNkgbmI4jXh2bRiVHTfZ6k8loYlqjy8FfD4zBYD_dNDEsMXLNZsqOyd5l7-ep9WY0tiajd9Pzy741HJ32NtiFxyHsE9AuhG87Yk5tLjHQlRfWbIC8V-90ao3DWr3VqDUPGoB4lYBF8WR2lVgKUIaig4WQEYuCwzEBJnulWZv78TIodE-JcgECi-xFcmPu-smlheyWrhjHpBAhTtmSk73M9l5v29x-MSwX-pfMh5qqyd-K0frTFqiiKBC2bvUsqkwAx62ufFvOiKQJ_EjsVWx5WMY8HVS09VgGN8pwkvJmAW-wZyRfcwdFmufLZRzRmS89sAtaDeLVM0jqGcn02vzWPJRcxNCHgN-zzyjoBBSE7TiUTAG5aIegHmUoVQgLj2vDoeGCOapS-xa6AWIWOtPK8zkGh_5Fjxjpdymp1AMxYF15IeS9YXdMTPCNGb9_hsjy0At3SwVhOPQh8YCeYfU6-UbynABUqVdNj4VIejIC24BFCKNMZoVqSF-Ud86NoVLResTXrXwoUgj6eh70GzWMlPmpCjEnPXChMy8YrbZKIIA4zy8E4HwG1cQtnXk-sIYLrhdwfC4LAWtDmV1B_mk1JnFBMCNwzuT9Lwgzm9enDrvkgQelkSy3E6cdZktSSU3SZwEIB8r5OYuknuqtkIw7rWekZH3de4tXZ5WXz-fzIv2B-i6Jn7wlphfcgFkMDTJkGKRfTjW7EEgqxVizGJnJSJ5Ap5iSVConLe3gqHXQ0Q7qmvanl9PMbswtMYsE_RgeFdTzw0LIyOPEmiEWTKg4tHlMzdqWmpfcYb6qboHKEL-RpABFZn0Ovr4HDdV4YEzPRpPhATj-PirZPB0_zXYzd3x5dV7aQpsA6cxa0oDO8fcCqGVxAYuo8ZS8jVnMJIK0zDPmAJiYEZ0nRdSUhjfhixAoCkNFUYLAsii0rTmENqxUxt2q2UUAEO1k_kYAj-b-l9FeeMx3ugtm36QRKI8_TeuURhT0mseeZh57mjWC2xUyMfqqjMEg8hrsYDPuQAdLqxB83LybBUFlDdnNMlQtmH0Tr6qOyG2nOF_daFkraEHQUeGsJ2s-k84zf_vwWLeW2jZ4NUgdItOA3rAFhzatYNu9wBYPK5CwZBRYu2LYjxF8CnrtycAsttjF-d4XZzw7tAAQ-Dl0MLmfJzCl3t-dDAzZX0ArgtXuYIwdr8o7L69LspvB6mbe_B8xEw-WD7KAAyfe_C1-V-YGqBiwKEccKusNTGJ0B0_bejHN5nfmpnbFRMTuDW_s08jlYlnQgHIKJwnlr0kvR_DoqONb6OFWQrLmDFo9D6sD-YGkCKVE1Ga1WaViDhZ9QJKFRq1ddX0ohZ4hmLzDVhRyAp8yEFLqaI0Z70XymU6q-tP02oUS8bxIK1UFOJyHYwgbXeJiWQz0XXQFDjo49ULofZmAmtXGeP_wjWWvsisEhcz8L4ambKsl3x3NkWF-dDa9NqDYOSBvzOEzWM9tEK5T9i4DjuUIC6q5JRqnXEAWJ5LUNeQVpIV1549px0-unkGtUNulkRFaLUgqTldymVd7W0OiD6Ra_QvZnO4gRfuJeSVRwdII7IVMmgLDL85hwUBZlC0nE1dAdYt6BVWu8NcHBr4Pej-hUGHgkA3WZvj5TE2jM6JqcW1wXPi1eXsulfCTjYx-Y07WxlMJ7Wxs9B1ob0wwEwRr85svQTHjUQSpfQsGNEPbupTjefiaT0l3KFj_YgWvD20SDrf6_u8g651Atvrb7wBke4ySSmW96ylCyf6AY-vn4PZmJ_01fp3awpT5DCxSZd5tXArtdqW_ITxZzH8OsEv98KsQpz5U8BaFbbtSK2Ir_P3Nb-NLCX1ijM8hF0Dts8OlGhsutQbqSbfaxfVmafTdQkeh4SKy2drBbvOLI8jmcCPhdrP6eKnx7fSWL2JfdnevCRYAYJH_Bw) | Visualisation interactive plein écran, zoom vectoriel, export PNG/SVG/Draw.io en 1 clic |
| **📐 Source Dendrite v3.3 (`.dendrite`)** | [`docs/diagrams/foundation_blueprint_v3.dendrite`](diagrams/foundation_blueprint_v3.dendrite) | Code source déclaratif YAML/DSL Dendrite v3.3 (grille Bento 16:9, icônes GCP officielles) |
| **🧩 Export Draw.io / Diagrams.net (`.drawio`)** | [`docs/diagrams/foundation_blueprint_v3.drawio`](diagrams/foundation_blueprint_v3.drawio) | Fichier XML natif importable dans **Draw.io**, **Lucidchart** ou **Google Slides** |
| **🧊 Topologie 3D Interactive (`.flygram.json`)** | [`docs/diagrams/foundation_blueprint.flygram.json`](diagrams/foundation_blueprint.flygram.json) | Spécification 3D Flygram (5 zones, 23 nœuds, 29 flux animés, 12 règles Zero-Trust, 7 étapes guidées) |

---

## 🔄 Routine Automatisée de Synchronisation Architecture ⇄ Diagrammes (2D + 3D)

Chaque évolution des fichiers Terraform (`*.tf`) ou des manifestes Kubernetes (`examples/03-sample-app-manifests/*`) est introspectée de façon **100 % déterministe** par [`scripts/sync-diagrams.py`](../scripts/sync-diagrams.py) (bibliothèque standard Python uniquement, zéro dépendance externe). Ce script maintient alignés en une seule commande :
- `docs/diagrams/foundation_blueprint_v3.dendrite` (schéma 2D Bento Matrix 16:9),
- `docs/diagrams/foundation_blueprint.flygram.json` (scène 3D interactive Flygram validée sur le schéma, les espacements 3D, les barrières et l'hygiène publique).

```bash
# 1. Inspecter l'empreinte topologique extraite des fichiers Terraform live
make diagrams-summary

# 2. Régénérer les deux représentations (2D Dendrite + 3D Flygram JSON) depuis l'IaC live
make diagrams-sync

# 3. Vérifier zéro dérive et zéro violation d'hygiène (également exécuté par verify.sh et GitHub CI)
make diagrams-check

# 4. Installer le hook Git pre-commit local (bloque les commits avec dérive diagrammes/Terraform)
make install-hooks
```

Le sous-agent spécialisé **[`diagram-sync-architect`](../.agents/agents/diagram-sync-architect.md)** orchestre cette routine de bout en bout (regénération 2D/3D, compilation `.drawio` / PNG Retina et vérification visuelle sans chevauchement).

---

## 🖼️ Aperçu Visuel (Dendrite v3.3 — Bento Matrix 16:9)

[![GCP AI Foundation Blueprint — Enterprise Landing Zone (europe-west1)](diagrams/foundation_blueprint_v3.png)](diagrams/foundation_blueprint_v3.png)

---

## 1. Spécification Dendrite v3.3 (`docs/diagrams/foundation_blueprint_v3.dendrite`)

> **Sous-titre exécutif** : *12 Modules Terraform Production-Ready, Cloud Armor WAF + Cloud Run Serverless NEG / Scoped IAP, Direct VPC Egress (`cpu_idle`), Cloud Secure Web Proxy (L7 Default-Deny), GKE Autopilot (`ai-workloads` + gVisor MCP Sandbox), Bastion CMEK + Backup VM, BigQuery `rag_embeddings` + RLS (`allowed_principals`) + Ingestion SA DLP, Cloud KMS (`SOFTWARE`/`HSM`), Model Armor Floor Settings (`AI_PLATFORM` + `GOOGLE_MCP_SERVER`) + Agent Engine Staging + Cloud Tasks PT Queue, GenAI Observability & VPC-SC Private DNS (`restricted.googleapis.com`)*

Pour resynchroniser puis inspecter ce schéma en local (0 overlap, 0 clipping) :
```bash
make diagrams-sync
node <DENDRITE_RENDER_SCRIPT> \
  --input docs/diagrams/foundation_blueprint_v3.dendrite --inspect
```

```yaml
// Auto-synced from Terraform IaC (fingerprint: ce6410128ba2c353)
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

Style @Ghost {
  fill: transparent, strokeWidth: 0, fontColor: transparent, padding: 0
}
Style @ArchitectureRoot {
  fill: "#f8fafd", strokeColor: "#c2d7f5", strokeWidth: 1.5, borderRadius: 16,
  padding: 22, gap: 18, fontColor: "#3c4043", fontSize: 22, labelWeight: bold,
  icon: "GoogleCloud", iconSize: 28
}
Style @PerimeterZone {
  fill: "#e8f0fe", strokeColor: "#8ab4f8", strokeWidth: 1.5, borderRadius: 12,
  padding: 18, gap: 16, fontColor: $DarkSlate, fontSize: 15, labelWeight: bold
}
Style @ExecutionZone {
  fill: "#fce8e6", strokeColor: "#f6aea9", strokeWidth: 1.5, borderRadius: 12,
  padding: 18, gap: 16, fontColor: $DarkSlate, fontSize: 15, labelWeight: bold
}
Style @GovernanceZone {
  fill: "#e6f4ea", strokeColor: "#81c995", strokeWidth: 1.5, borderRadius: 12,
  padding: 18, gap: 14, fontColor: $DarkSlate, fontSize: 15, labelWeight: bold
}
Style @ResourceZone {
  fill: "#fef7e0", strokeColor: "#fde293", strokeWidth: 1.5, borderRadius: 12,
  padding: 18, gap: 16, fontColor: $DarkSlate, fontSize: 15, labelWeight: bold
}
Style @PeachSubGroup {
  fill: "#f8d3c8", strokeColor: darken("#f8d3c8", 12), strokeWidth: 1, borderRadius: 10,
  padding: 14, gap: 10, fontColor: $DarkSlate, fontSize: 13, labelWeight: bold
}
Style @GreenSubGroup {
  fill: "#ceead6", strokeColor: darken("#ceead6", 14), strokeWidth: 1, borderRadius: 10,
  padding: 12, gap: 10, fontColor: $DarkSlate, fontSize: 13, labelWeight: bold
}
Style @AmberSubGroup {
  fill: "#f9e4a7", strokeColor: darken("#f9e4a7", 14), strokeWidth: 1, borderRadius: 10,
  padding: 14, gap: 12, fontColor: $DarkSlate, fontSize: 13, labelWeight: bold
}
Style @ActorCard {
  width: 184, height: 62,
  fill: $SurfaceWhite, strokeColor: $CardBorder, strokeWidth: 1, borderRadius: 8,
  fontColor: $DarkSlate, subFontColor: $SubText,
  fontSize: 13, subFontSize: 10.5, labelWeight: bold,
  textAlign: "left", textVAlign: "middle",
  iconPosition: "left", iconSize: 28, padding: 10, shadow: true
}
Style @ProductCard {
  width: 188, height: 62,
  fill: $SurfaceWhite, strokeColor: $CardBorder, strokeWidth: 1, borderRadius: 8,
  fontColor: $DarkSlate, subFontColor: $SubText,
  fontSize: 13.5, subFontSize: 10.5, labelWeight: bold,
  textAlign: "left", textVAlign: "middle",
  iconPosition: "left", iconSize: 28, padding: 10, shadow: true
}
Style @GatewayHubCard {
  base: @ProductCard,
  width: 212, height: 70, strokeColor: $GcpBlue, strokeWidth: 2,
  fontSize: 14, subFontSize: 10.5, iconSize: 30, padding: 12
}

Zone @Google_Cloud_AI_Foundation_Blueprint {
  title: "Google Cloud AI Foundation Blueprint — 12-Module Landing Zone (europe-west1)"
  style: @ArchitectureRoot
  layout: matrix
  areas: [
    "z1 z1 z1 z1 z1",
    "z3 z3 z2 z2 z2",
    "z4 z4 z4 z4 z4"
  ]
  sizes: ["1.08fr", "1.08fr", "0.95fr", "0.95fr", "0.95fr"]
  gap: 20

  Zone @Zone1_Perimeter {
    area: "z1"
    title: "1. Zero-Trust Edge Perimeter & Ingress"
    headerRight: "security-waf · networking · bastion"
    style: @PerimeterZone
    layout: row, gap: 18, align: center, justify: center
    [enterprise_users: "Enterprise Users" | "HTTPS Clients"] { style: @ActorCard, icon: "Users" }
    [cloud_armor_waf: "Cloud Armor WAF" | "OWASP CRS v3.3 & SQLi/XSS"] { style: @ProductCard, width: 208, icon: "CloudArmor" }
    [global_lb: "Global HTTPS LB" | "Serverless NEG & SSL"] { style: @ProductCard, width: 196, icon: "CloudLoadBalancing" }
    [iap_proxy: "Cloud IAP Proxy" | "Scoped Backend OIDC"] { style: @ProductCard, width: 196, icon: "GoogleIdentity" }
    [iap_bastion: "IAP Admin Bastion" | "Debian 13 · CMEK · Private"] { style: @ProductCard, width: 214, icon: "ComputeEngine" }
  }

  Zone @Zone3_Compute {
    area: "z3"
    title: "2. Private Compute, Egress & Registry"
    headerRight: "networking · cloudrun · gke · artifact-registry"
    style: @ExecutionZone
    layout: row, gap: 28, align: center, justify: center

    [vpc_router_nat: "Private AI VPC\n& SWP / Cloud NAT" | "SWP 10.10.240.0/23 · NAT · DNS"] {
      style: @GatewayHubCard, icon: "VirtualPrivateCloud",
      description: "Custom VPC (10.10.0.0/20) with Private Google Access, auto-PSA, Cloud NAT (ERRORS_ONLY/ALL), Cloud Secure Web Proxy (NEXT_HOP_ROUTING_MODE 10.10.240.0/23), and restricted.googleapis.com (199.36.153.4/30) private DNS"
    }

    Zone @ComputeProfilesCol {
      style: @Ghost, layout: column, gap: 14, align: stretch

      Zone @ServerlessProfile {
        title: "Profile A: Serverless Demo (cloudrun & artifact-registry)"
        style: @PeachSubGroup, width: 422, layout: row, gap: 12, align: center, justify: center
        [cloud_run_v2: "Cloud Run v2" | "Direct VPC + cpu_idle"] { style: @ProductCard, width: 190, icon: "CloudRun" }
        [artifact_reg: "Artifact Registry" | "Immutable · Cleanup"] { style: @ProductCard, width: 192, icon: "ArtifactRegistry" }
      }

      Zone @KubernetesProfile {
        title: "Profile B: Sovereign K8s (compute-gke)"
        style: @PeachSubGroup, dashed: true, width: 422, layout: row, gap: 12, align: center, justify: center
        [gke_autopilot: "GKE Autopilot" | "Private · gVisor MCP Sandbox"] { style: @ProductCard, width: 194, icon: "GKE" }
        [workload_id: "Workload Identity" | "ai-workloads · RO + ai-ingestion-sa"] { style: @ProductCard, width: 196, icon: "IAM" }
      }
    }
  }

  Zone @Zone2_Governance {
    area: "z2"
    title: "3. AI Governance, SRE & FinOps"
    headerRight: "ai-governance · observability · finops"
    style: @GovernanceZone
    layout: row, gap: 22, align: center, justify: center

    Zone @SreAndFinopsCol {
      style: @Ghost, layout: column, gap: 12, align: center
      [cloud_monitoring: "Cloud Monitoring" | "4 GenAI Widgets · 15s P95"] { style: @ProductCard, width: 212, icon: "CloudMonitoring" }
      [cloud_logging: "Cloud Logging" | "BQ Sink + MA Metric"] { style: @ProductCard, width: 212, icon: "CloudLogging" }
      [finops_budget: "Cloud Billing" | "FinOps 50/75/90/100%"] { style: @ProductCard, width: 212, icon: "CloudBilling" }
    }

    Zone @SovereignGuardrails {
      title: "Sovereign AI Governance"
      style: @GreenSubGroup, layout: column, gap: 10, align: center
      [model_armor: "Model Armor" | "Floor (AI_PLATFORM/MCP) · SDP"] { style: @ProductCard, width: 244, icon: "ModelArmor" }
      [secret_manager: "Secrets & PT Queue" | "CMEK · Agent Staging · Tasks"] { style: @ProductCard, width: 244, icon: "SecretManager" }
      [vpc_sc_gate: "VPC-SC & Priv DNS" | "restricted.googleapis.com"] { style: @ProductCard, width: 244, icon: "ShieldCheck" }
    }
  }

  Zone @Zone4_DataAI {
    area: "z4"
    title: "4. Data, RAG Security & AI"
    headerRight: "data-ai-foundation · security-kms · backup-dr"
    style: @ResourceZone
    layout: matrix, cols: 3, sizes: ["1fr", "1fr", "1fr"], gap: 18, align: center

    Zone @StorageAndLakehouse {
      title: "Encrypted Data & Vector Store (RLS)"
      style: @AmberSubGroup, layout: row, gap: 12, align: center, justify: center
      [gcs_rag_bucket: "Cloud Storage" | "UBLA · PAP · DLP Ingestion"] { style: @ProductCard, width: 190, icon: "CloudStorage" }
      [bigquery_lake: "BigQuery" | "rag_embeddings · RLS ACLs"] { style: @ProductCard, width: 194, icon: "BigQuery" }
    }

    Zone @VertexAiPlatform {
      title: "Managed GenAI & Embeddings (europe-west1)"
      style: @AmberSubGroup, layout: row, gap: 12, align: center, justify: center
      [vertex_gemini: "Gemini Platform" | "gemini-4-argon / gemini-3.8-flash"] { style: @ProductCard, width: 198, icon: "GeminiPlatform" }
      [vertex_embed: "Embeddings" | "gemini-embedding-2"] { style: @ProductCard, width: 182, icon: "AIPlatform" }
    }

    Zone @ResilienceAndKms {
      title: "Crypto & Disaster Recovery"
      style: @AmberSubGroup, layout: row, gap: 12, align: center, justify: center
      [cloud_kms: "Cloud KMS CMEK" | "90d · SOFTWARE / HSM"] { style: @ProductCard, width: 184, icon: "KMS" }
      [backup_dr_worm: "Backup & DR" | "WORM · GKE + Bastion VM"] { style: @ProductCard, width: 196, icon: "SecurityCommandCenter" }
    }
  }
}

[enterprise_users] --> [cloud_armor_waf] { color: $GcpBlue, strokeWidth: 2, sourceAnchor: "right", targetAnchor: "left", curve: "step", sequenceBadge: "1", badgeFill: $GcpBlue, badgeFontColor: $SurfaceWhite }
[cloud_armor_waf] --> [global_lb] { color: $GcpBlue, strokeWidth: 2, sourceAnchor: "right", targetAnchor: "left", curve: "step" }
[global_lb] --> [iap_proxy] { color: $GcpBlue, strokeWidth: 2, sourceAnchor: "right", targetAnchor: "left", curve: "step" }
[Zone1_Perimeter] --> [Zone3_Compute] { color: $GcpBlue, strokeWidth: 2, sourceAnchor: "bottom", targetAnchor: "top", curve: "step", label: "Zero-Trust", sequenceBadge: "2", badgeFill: $GcpBlue, badgeFontColor: $SurfaceWhite }
[vpc_router_nat] --> [ServerlessProfile] { color: $GcpBlue, strokeWidth: 2, sourceAnchor: "right", targetAnchor: "left", curve: "step" }
[vpc_router_nat] --> [KubernetesProfile] { color: $GcpBlue, strokeWidth: 2, sourceAnchor: "right", targetAnchor: "left", curve: "step" }
[ComputeProfilesCol] --> [SreAndFinopsCol] { color: $BusStroke, strokeWidth: 1.8, dashed: true, sourceAnchor: "right", targetAnchor: "left", curve: "step", label: "Telemetry" }
[SreAndFinopsCol] --> [SovereignGuardrails] { color: $GcpGreen, strokeWidth: 1.8, dashed: false, sourceAnchor: "right", targetAnchor: "left", curve: "step" }
[Zone3_Compute] --> [StorageAndLakehouse] { color: $EmeraldTeal, strokeWidth: 2, sourceAnchor: "bottom", targetAnchor: "top", curve: "step", label: "Storage API + RLS", sequenceBadge: "3", badgeFill: $EmeraldTeal, badgeFontColor: $SurfaceWhite }
[Zone3_Compute] --> [VertexAiPlatform] { color: $GcpBlue, strokeWidth: 2, sourceAnchor: "bottom", targetAnchor: "top", curve: "step", label: "Model Armor Floor", sequenceBadge: "4", badgeFill: $GcpBlue, badgeFontColor: $SurfaceWhite }
[Zone2_Governance] --> [ResilienceAndKms] { color: $GcpGreen, strokeWidth: 1.8, dashed: true, sourceAnchor: "bottom", targetAnchor: "top", curve: "step", label: "CMEK & WORM" }
```

---

## 2. Spécification GCP Draw DSL

### 📋 Instructions d'utilisation
1. Ouvrez l'outil **Google Cloud Architecture Diagramming Tool** (ou importez `docs/diagrams/foundation_blueprint_v3.drawio` dans Draw.io / Diagrams.net).
2. Cliquez sur **Import / Code**.
3. Copiez-collez l'intégralité du bloc ci-dessous pour visualiser, éditer et exporter le schéma.

```text
meta {
  title "GCP AI Foundation Blueprint — Sovereign AI Landing Zone (v3.3)"
}

elements {
  card users as users {
    display_name "Enterprise Users & SREs"
  }

  gcp {
    card armor as waf {
      name "Cloud Armor WAF"
      description "OWASP Top 10 (SQLi/XSS enforced, PDF POST bypass) & Adaptive DDoS"
    }

    card load_balancer as lb {
      name "Global External HTTPS LB"
      description "Anycast IP, Managed SSL, Serverless NEG (Cloud Run) & GKE Ingress"
    }

    card iap as iap {
      name "Identity-Aware Proxy (IAP)"
      description "Backend-Scoped OIDC Auth (Cloud Run LB) & SA-Targeted Bastion SSH"
    }

    group vpc_network {
      name "VPC Foundation (10.10.0.0/20), Auto-PSA & Private DNS (restricted.googleapis.com)"

      card run as cloud_run {
        name "Cloud Run v2"
        description "Direct VPC Egress (ALL_TRAFFIC), cpu_idle=true & Internal LB Ingress"
      }

      card gke as gke_autopilot {
        name "GKE Autopilot Private Cluster"
        description "Private Nodes, CMEK Secrets & Workload Identity (ai-workloads/ai-workload-sa)"
      }

      card compute_engine as bastion {
        name "Shielded Bastion VM (Debian 13)"
        description "No Public IP, pd-balanced CMEK Disk, OS Login & SA-Scoped IAP Tunnel"
      }

      card artifact_registry as artifact_registry {
        name "Artifact Registry (Docker)"
        description "Regional Registry + Cleanup Policies + Immutable Tags + Scoped IAM"
      }

      card nat as cloud_nat {
        name "Cloud Router, Cloud NAT & Private DNS"
        description "ERRORS_ONLY/ALL NAT Logs + restricted.googleapis.com (199.36.153.4/30)"
      }
    }

    group data_ai {
      name "Sovereign Data, Vertex AI & Agentic Governance (CMEK / HSM)"

      card kms as cloud_kms {
        name "Cloud KMS (CMEK)"
        description "90-Day Rotation · SOFTWARE or FIPS 140-2 L3 HSM"
      }

      card storage as rag_storage {
        name "Cloud Storage (GCS)"
        description "RAG Corpus, Artifacts & Agent Engine Staging (UBLA + PAP + CMEK)"
      }

      card bigquery as bq_lakehouse {
        name "BigQuery Lakehouse"
        description "Authoritative IAM, rag_embeddings Vector Table (FLOAT64) & Log Sink"
      }

      card vertex_ai as vertex_ai {
        name "Vertex AI / Gemini Platform"
        description "gemini-4-argon, gemini-3.8-flash & gemini-embedding-2 (EU Residency)"
      }

      card security_command_center as model_armor {
        name "Model Armor, Secret Manager & PT Queue"
        description "PI/Jailbreak/SDP Guardrails, Regional Secrets, Cloud Tasks PT Smoothing & VPC-SC"
      }
    }

    group ops {
      name "GenAI Observability, FinOps & Disaster Recovery"

      card monitoring as monitoring {
        name "Cloud Monitoring & Logging"
        description "4 GenAI Widgets, 15s P95 SLO, model_armor_blocks Metric & Schema-Shield Sink"
      }

      card billing as finops {
        name "Cloud Billing Budgets"
        description "50% / 75% / 90% / 100% Actual & Forecasted FinOps Alerts"
      }

      card backup_and_dr as backup_dr {
        name "Backup & DR Service"
        description "Immutable Multi-Region WORM Vaults, Backup for GKE & Daily Bastion VM Plan"
      }
    }
  }
}

paths {
  users -down-> waf
  waf --> lb
  lb --> iap
  iap -down-> cloud_run : "Serverless NEG + Scoped IAP"
  iap -down-> gke_autopilot : "GKE Ingress"
  iap -down-> bastion : "SA-Targeted IAP SSH"

  cloud_run --> rag_storage : "Direct VPC Egress"
  cloud_run --> bq_lakehouse : "VECTOR_SEARCH"
  cloud_run --> vertex_ai : "Model Armor + PT Queue"

  gke_autopilot --> bq_lakehouse : "Workload Identity (ai-workloads)"
  gke_autopilot --> vertex_ai : "ADK / Agent Engine"
  bastion --> gke_autopilot : "Private Control Plane (172.16.254.0/28)"

  rag_storage ..> cloud_kms : "CMEK"
  bq_lakehouse ..> cloud_kms : "CMEK"
  bastion ..> cloud_kms : "Boot Disk CMEK"
  gke_autopilot ..> cloud_nat : "Egress / Private DNS"
  cloud_run ..> monitoring : "GenAI Telemetry & Audit"
  gke_autopilot ..> backup_dr : "Backup for GKE"
  bastion ..> backup_dr : "Daily VM Backup Plan"
}
```
