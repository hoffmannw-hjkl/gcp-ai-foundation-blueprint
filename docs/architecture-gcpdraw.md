# 🏗️ Schémas d'Architecture Officiels (Dendrite v3.3 Bento Matrix & GCP Draw)

Ce document centralise les **schémas d'architecture as-code** de **GCP AI Foundation Blueprint — Landing Zone & M1L1 Agentic Harness** selon deux standards complémentaires :
1. **Dendrite v3.3 (Executive Standard 16:9 — Bento Matrix)** : Schéma haute-densité validé sans collision géométrique, exportable en **SVG interactif** et **Draw.io / Lucidchart (`.drawio`)**.
2. **GCP Draw (`go/gcpdraw`)** : Spécification déclarative rapide pour l'outil interne Google Cloud Draw.

---

## 🚀 Accès Rapide & Fichiers Sources Versionnés

| Format / Outil | Fichier / Lien Direct | Usage Recommandé |
| :--- | :--- | :--- |
| **🎨 Ouvrir dans Dendrite Studio (1-Click)** | [**Launch in Dendrite Studio ↗**](https://dendrite-758054785671.cr.gclb.goog/?src=jetski#z=zVr9UuNGEv_fTzHlbLbYik1s2YCh6q4izEd8QHAwWa6yt6UaSyN7gqxxRhLgzVF1D3Hvcv_fo9yTXPdIGo0ls8a7ZJMtF8gzo_7uX3cPK1noMXkp4ccBCYXHoqbPZRTXPC6ZG3MRHhBP3Ic1V4RRTE7d-WGQMPIXUv-qTfc6rFcvdk4lY2G6xXqsw_Kt4xmTNPCuGQ3Ubsvb7_b0i0dU3o4CGqdErZbVtrr53igZX7OHWO3s-LudXf1Wn0rvUKDYatOjnsta-eZhEo1iKW5Tkp1Ot72zU5CUPnXZzZRnHH31r14bxYuAke9OpwJO_VbzeRAckFjSMJpTycK4QSJF84Z78fSAtBrEF2HcF4GQpXNz6nk8nMCZ2mNO1pYucnTjRLIrIQoOIEDPp75Xz-lnFOtfuZa35-_US3zb2zsNMlaaX1GPJxEs7TZqmqdlNciEzmG1tyQh2MHttrqdero64h9YejigYxbcMD6ZxgdAOPAaNe6i2-unQkwC1g9EgtLhYvZWr9BryCSfsZjJn0XIDKVYz2_5rKpUj467fu85SlmGUqhLqtTuklKvdPCYWrV3VmhViHz8wNwEI7sksu9C1O5WRfZ3KaP7f6jIp-KOyZCGLiubedfvMrrCzG13f_9ZsbNa5u7ny3zFIpHIisQ-8_cgU6tW9pi13_lDrTxk1J0C5JxKkcyXEtTruL2yyB5wYOGWsd223pTFrwjfMoXv5sK3niN85-MhguC7QniXMepVoloLr7fb3Q2Ft15QeHs2ZnKV5fdZl-49bfl8e2PhteWtFxDejYXEegSC32fce8Bgmp3ehYBNFXplFp-SUq-KirZOlR7QWy1zlIxPjJ2sfKbHC12yU9lCa3tVVjRqMbxpB3yClSBgfgxmxqW3-dqMe14ACK-qxVBEPG0W8rNmuTBKIkZLNKXQUmDRTJiRfVJ4iRuXDdn70xoS7fbnNOUp6HBPF98n48yaYxrB26aJG7mFrZYRqnutsjGzhq9kSWvJEt2Vdiik7rRMqS2QU9WE79L-wlENhmMPnBORhB5F3R3kOZc8xD4p5nHAdDtC1HFiD0hxnBTH__evfwOL5gUoCmfPaYhcieK3xRIp5qx5z6K4_aZei9BYB9XWrBbQhUjAGjMaS_5Qg66OQrC8q9U_tInxAX_VP3QIfqz0o1a6xPjUa-9rERgB36-3t1s9X4JDjafW9v7OE0_vawqirFZmLvzZdnTDBZZBycAwIIo2Unub_MykaF7LBDtvb8JI8cZrMggnkkVRvTYF2IdESN1ej6AjkjxeNO-pT_77HxKy-F7IWzQdfIPoQSsXFltq-rS5pLg3Wk-axrYLHTEm4i8gDvcX-ULtnfoFPouYk0RMgoHqx3qJ_IRLdfJPUv_--no4AqdzeCGqvye_Ee23HHfTWAMC2VuPtXeuiikqZ0I6oBPsZWGDK-TGPlG0L2_s0ZBcizmELBhn9OM5__bvo9ESFzNniM6ZXc1T0VVkFeNJIMY0cIIxBqx6JqkG54eKpR0uXDAncLugIZ0wj4xG52sZtvdLDM8F9Q5pAB0h-Egx5nTuzKV4WGhdB_aQDHFFMTai4nJw1Cd2Ek834pum38ADP0CkaJ5ZcMAB5Gd7Mw7pmAUM8j1iY05DgEuyhSKQYTIOuEsGwzfrzYwIl2stZvMkZsfhhIcMmT8aWdFxsm0jJzpFTljbYAd-hyNmfu41uWITDpi2KKeCihyZhBj4E5gg4ReVELrUjZtSv5OLvTRLrMgE6xmZcDd3Heh74NkJKYqQCwsY93bY_0f4OsO8H-zr1KRqNMc9cqzSmXxLhiMb7akFWy4B2oxvuYwTGmQcstGuBlO_K_k882MfBBQzRf6ex1Ntuwx_bdcFlg29PGLyjrvFOkCuIa_2U2Z58DOUcBZBfTGlxaEbS2dqP1cEySw0ZpHMhGB7FrvTjCIyZhJoRRlRo1bkK_YBKY6RIzYTZEt7-HXVs29MkDOmAR2TXSyXKxDPWu_nFJOAsXNn6SS9AjnurNVuXZ-ee71lWABqKjFzvRzQC_bs7GsR9IqfcG-hKHwD3mI0hL57YF-sZ9krECEnW1At0vIsgY4eygj7iHMOwTk42ELzEZKzXgSuSYOkCYn3tCc8Gk2Zl_Y8L-EXYObQJBZzHghMv9OzY0TH9LuyVB7qP-D9GBjsZrCRa4Cg8gqW1ACA2-Egff0m-0YKSAVWZ2yhQlVh9KYOwfPKB8vwaDnF_YGBkFaBkJ1tBJviVIOMro4hP054eDmvdAuUNycFQQBIMYbCe0fHPAA1cMHnocD3dH4v3V-swsn1fsqSXjI79E4U_Q0wpEw-z8aZCDl0EaozzTLyQi8ph4zOLyOwxM7DA7EDJiGHsOV8RovQXU5Nk6xuUAIxmZi8z9PvaaeQeDwmIx7ekliQQz75MWGQYxsz1jSBa-oXZ5xAXxhrrocwU-VcU4-TndbXUFT21c92q_X15mw10SIWdbKfJvCqpDyIDFQooGApFI0gMm84nnJ0q-LoGSRtkLaCwOUCv5GsX1OpDZATQ1_8yzao-jeQaQzpcQvPo6Pheq07hdaKctEIQksNxcqZqS4POY_UQtb2pcwROEUILWK6h9DSvzg-24ht-qqm-pj2E5HrTACxsOIP-81Rn2xdqvJOgzcp9stFE0tPMRt8Qy7a5-3NWE85C7z-lLm3OewUoNN1jmhMwZUF4HQLwOluE9yGxLIHZXiBmY42AWP8Yr4DSNEjyu0sSocS9zaZNz1ZBIh541ga4hoYJjBj4O2HHseyWaz49f6p-SUPYEhgMDMA0Dm9ZVMBg4sRwMehKxfzGFr6TLW-kPMkItlbxsBp3nZ9ctVyIwfIQi5DFS9yOWeGTv7p8NwGv76FoQiMiMm4vphYy1msyUFcjfnkV4QgJwDl4YCGJJVH2HKgr0B9bZyNildBrggkED1mDzYfBjT2hZwZ1s7Hp1MWQpC9JsdgVHXFED096L-E3e-USM6EwaDDsbirB5JLqIyRrXUBRTrbPXISQMfyDFsYHYMiUNB81HwZqonBptVVHFNxmixfbVob-doemLxy60M-cZy7XYz4s5kJ1n2MdAFmP-IRDHuAH1fMRcxevLC50zoJOa8j_OxilKIk6r3fah7RBYGuiVyJWIHFRooDsTS2FZo4nnSgSZthNKoFVPBKMbq5vLqAXMLe8IgFgJhQqwH21g_QlonUCsFgEoKq4PWVhkW_VrkReU-azb-S8lUGcnTXXM6RFAft0J2qoicRWfHSkUqo-3o5u14Eqe7Qp-DGOV61M8hy8PkhhSYBb5RgbYzPJ-nVq2aaLi7dkhp_Wq1ewmT66BuS31mTpduYjLe-JPkCvEvXdZkES9cVnyLFWMQwnVfFgHml6kt1F31gXv6scLD1yQ5evrnINKyM5V_A1isFqYygX0CQ6i1HbpXlucUURf9vhcrfPnvlYfdz8jqPhWuAL4jItNBW5UqlrXbqJeOpZnyVwJ-fNEZ6pMJUuy5TGON_l_w-yZPxJ_ZwsCJ7OqXsWRJnbQat0rfc9HwxlDBno6qi3U-GifIdRKZnub14boR9NCU-SXFsJ6DUY42HKPw_) | Visualisation interactive plein écran, zoom vectoriel, export PNG/SVG/Draw.io en 1 clic |
| **📐 Source Dendrite v3.3 (`.dendrite`)** | [`docs/diagrams/foundation_blueprint_v3.dendrite`](diagrams/foundation_blueprint_v3.dendrite) | Code source déclaratif YAML/DSL Dendrite v3.3 (grille Bento 16:9, icônes GCP officielles) |
| **🧩 Export Draw.io / Diagrams.net (`.drawio`)** | [`docs/diagrams/foundation_blueprint_v3.drawio`](diagrams/foundation_blueprint_v3.drawio) | Fichier XML natif importable dans **Draw.io**, **Lucidchart** ou **Google Slides** |

---

## 🖼️ Aperçu Visuel (Dendrite v3.3 — Bento Matrix 16:9)

[![GCP AI Foundation Blueprint — Enterprise Landing Zone (europe-west1)](diagrams/foundation_blueprint_v3.png)](diagrams/foundation_blueprint_v3.png)

---

## 1. Spécification Dendrite v3.3 (`docs/diagrams/foundation_blueprint_v3.dendrite`)

> **Sous-titre exécutif** : *12 Modules Terraform Production-Ready, Cloud Armor WAF, Direct VPC Egress, GKE Autopilot, Artifact Registry, Cloud KMS CMEK, Model Armor, Secret Manager, VPC-SC & Backup DR*

Pour re-compiler ce schéma en local ou vérifier les contraintes géométriques (0 overlap, 0 clipping) :
```bash
node /google/src/files/head/depot/google3/cloud/professional_services/agents/skills/dendrite/scripts/render_dendrite.mjs \
  --input docs/diagrams/foundation_blueprint_v3.dendrite --inspect
```

```yaml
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
  width: 204, height: 70, strokeColor: $GcpBlue, strokeWidth: 2,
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
    [cloud_armor_waf: "Cloud Armor WAF" | "OWASP Top 10 & SQLi/XSS"] { style: @ProductCard, width: 206, icon: "CloudArmor" }
    [global_lb: "Global HTTPS LB" | "Anycast & Managed SSL"] { style: @ProductCard, width: 196, icon: "CloudLoadBalancing" }
    [iap_proxy: "Cloud IAP Proxy" | "Zero-Trust OIDC Auth"] { style: @ProductCard, width: 196, icon: "GoogleIdentity" }
    [iap_bastion: "IAP Admin Bastion" | "Debian 13 (Zero Public IP)"] { style: @ProductCard, width: 210, icon: "ComputeEngine" }
  }

  Zone @Zone3_Compute {
    area: "z3"
    title: "2. Private Compute & Registry"
    headerRight: "cloudrun · gke · artifact-registry"
    style: @ExecutionZone
    layout: row, gap: 28, align: center, justify: center

    [vpc_router_nat: "Private AI VPC\n& Cloud NAT" | "Direct VPC Egress / PSA"] {
      style: @GatewayHubCard, icon: "VirtualPrivateCloud",
      description: "Custom VPC with Private Google Access, Private Service Access, and Cloud NAT"
    }

    Zone @ComputeProfilesCol {
      style: @Ghost, layout: column, gap: 14, align: stretch

      Zone @ServerlessProfile {
        title: "Profile A: Serverless Demo (cloudrun & artifact-registry)"
        style: @PeachSubGroup, width: 404, layout: row, gap: 12, align: center, justify: center
        [cloud_run_v2: "Cloud Run v2" | "Direct VPC Egress"] { style: @ProductCard, width: 178, icon: "CloudRun" }
        [artifact_reg: "Artifact Registry" | "Docker + Cleanup IAM"] { style: @ProductCard, width: 186, icon: "ArtifactRegistry" }
      }

      Zone @KubernetesProfile {
        title: "Profile B: Sovereign K8s (compute-gke)"
        style: @PeachSubGroup, dashed: true, width: 404, layout: row, gap: 12, align: center, justify: center
        [gke_autopilot: "GKE Autopilot" | "Private Nodes + WI"] { style: @ProductCard, width: 178, icon: "GKE" }
        [workload_id: "Workload Identity" | "Keyless OIDC IAM"] { style: @ProductCard, width: 186, icon: "IAM" }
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
      [cloud_monitoring: "Cloud Monitoring" | "SLOs & 5xx Alert Ratio"] { style: @ProductCard, width: 204, icon: "CloudMonitoring" }
      [cloud_logging: "Cloud Logging" | "Audit Sink to BigQuery"] { style: @ProductCard, width: 204, icon: "CloudLogging" }
      [finops_budget: "Cloud Billing" | "FinOps 50% / 90% / 100%"] { style: @ProductCard, width: 204, icon: "CloudBilling" }
    }

    Zone @SovereignGuardrails {
      title: "Sovereign AI Governance"
      style: @GreenSubGroup, layout: column, gap: 10, align: center
      [model_armor: "Model Armor" | "Prompt Inj. / Jailbreak / SDP"] { style: @ProductCard, width: 234, icon: "ModelArmor" }
      [secret_manager: "Secret Manager" | "Regional Secrets + CMEK"] { style: @ProductCard, width: 234, icon: "SecretManager" }
      [vpc_sc_gate: "VPC-SC (Optional)" | "Dry-Run Perimeter + M1L1"] { style: @ProductCard, width: 234, icon: "ShieldCheck" }
    }
  }

  Zone @Zone4_DataAI {
    area: "z4"
    title: "4. Data & AI"
    headerRight: "data-ai-foundation · security-kms · backup-dr"
    style: @ResourceZone
    layout: matrix, cols: 3, sizes: ["1fr", "1fr", "1fr"], gap: 18, align: center

    Zone @StorageAndLakehouse {
      title: "Encrypted Data & Corpus Storage"
      style: @AmberSubGroup, layout: row, gap: 12, align: center, justify: center
      [gcs_rag_bucket: "Cloud Storage" | "UBLA + Versioning"] { style: @ProductCard, width: 182, icon: "CloudStorage" }
      [bigquery_lake: "BigQuery" | "Partitioned Lakehouse"] { style: @ProductCard, width: 186, icon: "BigQuery" }
    }

    Zone @VertexAiPlatform {
      title: "Managed GenAI & Embeddings (europe-west1)"
      style: @AmberSubGroup, layout: row, gap: 12, align: center, justify: center
      [vertex_gemini: "Gemini Platform" | "Gemini 4 / 3.8 Flash"] { style: @ProductCard, width: 188, icon: "GeminiPlatform" }
      [vertex_embed: "Embeddings" | "gemini-embedding-2"] { style: @ProductCard, width: 182, icon: "AIPlatform" }
    }

    Zone @ResilienceAndKms {
      title: "Crypto & Disaster Recovery"
      style: @AmberSubGroup, layout: row, gap: 12, align: center, justify: center
      [cloud_kms: "Cloud KMS CMEK" | "90-Day Key Rotation"] { style: @ProductCard, width: 182, icon: "KMS" }
      [backup_dr_worm: "Backup & DR" | "WORM + GKE Delete Lock"] { style: @ProductCard, width: 192, icon: "SecurityCommandCenter" }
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
[SreAndFinopsCol] --> [SovereignGuardrails] { color: $GcpGreen, strokeWidth: 1.8, sourceAnchor: "right", targetAnchor: "left", curve: "step" }
[Zone3_Compute] --> [StorageAndLakehouse] { color: $EmeraldTeal, strokeWidth: 2, sourceAnchor: "bottom", targetAnchor: "top", curve: "step", label: "Storage API", sequenceBadge: "3", badgeFill: $EmeraldTeal, badgeFontColor: $SurfaceWhite }
[Zone3_Compute] --> [VertexAiPlatform] { color: $GcpBlue, strokeWidth: 2, sourceAnchor: "bottom", targetAnchor: "top", curve: "step", label: "Model Armor", sequenceBadge: "4", badgeFill: $GcpBlue, badgeFontColor: $SurfaceWhite }
[Zone2_Governance] --> [ResilienceAndKms] { color: $GcpGreen, strokeWidth: 1.8, dashed: true, sourceAnchor: "bottom", targetAnchor: "top", curve: "step", label: "CMEK & WORM" }
```

---

## 2. Spécification GCP Draw (`go/gcpdraw`)

### 📋 Instructions d'utilisation
1. Rendez-vous sur l'outil officiel Google Cloud : **[GCP Draw (go/gcpdraw)](https://gcpdraw.corp.google.com)**.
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
      description "OWASP Top 10 (XSS/SQLi/LFI/RFI) & Adaptive DDoS"
    }

    card load_balancer as lb {
      name "Global HTTP(S) Load Balancer"
      description "Anycast IP, Managed SSL & Traffic Routing"
    }

    card iap as iap {
      name "Identity-Aware Proxy (IAP)"
      description "Zero-Trust Admin & SSH Bastion Tunneling"
    }

    group vpc_network {
      name "VPC Foundation (10.0.0.0/16) & Private Service Access"

      card run as cloud_run {
        name "Cloud Run Gen2"
        description "Direct VPC Egress (PRIVATE_RANGES_only) & Serverless AI"
      }

      card gke as gke_autopilot {
        name "GKE Autopilot Private Cluster"
        description "Multi-Zone AI Swarm & Workload Identity"
      }

      card compute_engine as bastion {
        name "Shielded Bastion VM (Debian 13)"
        description "No Public IP — IAP Tunneling Only"
      }

      card artifact_registry as artifact_registry {
        name "Artifact Registry (Docker)"
        description "Regional Registry + Cleanup Policies + Scoped IAM"
      }

      card nat as cloud_nat {
        name "Cloud Router & Cloud NAT"
        description "Outbound Gateway Without Public IPs"
      }
    }

    group data_ai {
      name "Sovereign Data & Vertex AI Foundation (CMEK Protected)"

      card kms as cloud_kms {
        name "Cloud KMS (CMEK)"
        description "90-Day Automatic Key Rotation"
      }

      card storage as rag_storage {
        name "Cloud Storage (GCS)"
        description "RAG Corpus & Versioned Artifacts"
      }

      card bigquery as bq_lakehouse {
        name "BigQuery Lakehouse"
        description "Vector Store, M57 Analytics & Log Sink"
      }

      card vertex_ai as vertex_ai {
        name "Vertex AI / Gemini Platform"
        description "Gemini 4 / 3.8 Flash & gemini-embedding-2"
      }

      card security_command_center as model_armor {
        name "Model Armor & Secret Manager"
        description "Prompt Injection / Jailbreak Guardrails, Regional Secrets & Optional VPC-SC"
      }
    }

    group ops {
      name "Observability, FinOps & Disaster Recovery"

      card monitoring as monitoring {
        name "Cloud Monitoring & Logging"
        description "SLO Alerts & Schema Drift Shield Sink"
      }

      card billing as finops {
        name "Cloud Billing Budgets"
        description "50% / 90% / 100% FinOps Thresholds"
      }

      card backup_and_dr as backup_dr {
        name "Backup & DR Service"
        description "Immutable Multi-Region WORM Vaults"
      }
    }
  }
}

paths {
  users -down-> waf
  waf --> lb
  lb --> iap
  iap -down-> cloud_run
  iap -down-> gke_autopilot
  iap -down-> bastion

  cloud_run --> rag_storage : "Direct VPC Egress"
  cloud_run --> bq_lakehouse : "Analytics"
  cloud_run --> vertex_ai : "Gemini & Embeddings"

  gke_autopilot --> bq_lakehouse : "Workload Identity"
  gke_autopilot --> vertex_ai : "ADK 2.0 Swarm"
  bastion --> gke_autopilot : "Private Control Plane (172.16.0.0/28)"

  rag_storage ..> cloud_kms : "CMEK"
  bq_lakehouse ..> cloud_kms : "CMEK"
  gke_autopilot ..> cloud_nat : "Egress"
  cloud_run ..> monitoring : "Telemetry & Audit"
  gke_autopilot ..> backup_dr : "Stateful Vaulting"
}
```
