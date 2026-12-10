# 🏗️ Schémas d'Architecture Officiels (Dendrite v3.3 Bento Matrix & GCP Draw)

Ce document centralise les **schémas d'architecture as-code** de **GCP AI Foundation Blueprint — Landing Zone & M1L1 Agentic Harness** selon deux standards complémentaires :
1. **Dendrite v3.3 (Executive Standard 16:9 — Bento Matrix)** : Schéma haute-densité validé sans collision géométrique, exportable en **SVG interactif** et **Draw.io / Lucidchart (`.drawio`)**.
2. **GCP Draw DSL** : Spécification déclarative rapide importable dans les outils de schématisation Google Cloud.

---

## 🚀 Accès Rapide & Fichiers Sources Versionnés

| Format / Outil | Fichier / Lien Direct | Usage Recommandé |
| :--- | :--- | :--- |
| **🎨 Ouvrir dans Dendrite Studio (1-Click)** | [**Launch in Dendrite Studio ↗**](https://dendrite-758054785671.cr.gclb.goog/?src=jetski#z=zVr9ctu4Ef9fT4HRpZ5kzpIlSrZlz7RzlPwR13asmD67vTTDgUiQwpkidCBpx7lmpg_Rd-n_fZQ-SXdBkIQoOf5ILncZTyQC4O5vv3dhSxb7TJ5J-G-XxMJnSSvgMkkbPpfMS7mId4kvbuOGJ-IkJYfefBhljPyZNL_r0u0eGzSrnUPJWJxvsQHrsWJrf8YkjfwLRiO12_F3-oPyxT0qr52IpjlRq2N1rX6x52STC_YhVTubwVZvq3xrRKU_FAhbbfrU91in2BxmiZNKcZ2T7PX63c3NiqQMqMeuplxzDNS_ZsNJ7yJGfjicCjj1ayPgUbRLUknjZE4li9N1kiiaV9xPp7uks04CEacjEQlZOzenvs_jEM40PhVkbekhRy_NJDsXouIAAAYBDfxmQV9TbH7nWf52sNms8e22N9fJREl-Tn2eJbC0td4oeVrWOgnpHFYHCwhBD16_0-8181WHf2T54YhOWHTFeDhNd4Fw5K83uIdmbx4KEUZsFIkM0eGifmtQyTVmks9YyuRPImaGUGwQdAK2LNSATvrB4DFCWYZQKEsu1NaCUC9K5zGl6m6ukKqCvP-BeRl6dg1y4IHXbi1DDrYoozu_K-RDccNkTGOP1dW8FfQZXaHmrrez8yjfWY25_-WYz1kiMrmEOGDBNkTqspZ9Zu30flctjxn1ppByDqXI5gsB6ve8QR2yDxxY_NLY7lqv6vCXwHdM8P0CfOcx4HufdxFMvivAe4xRf8mrS_Dldrf_RPDWVwRvzyZMrtL8DuvT7fs1X2w_GXypeesrgPdSIbEeAfBbzX0ADKb69BY4bC7QC7P41IR6UVW0h0QZAL3VmJNscmDs6PKZH69k0af0Qqe9KirWGym8aUc8xEoQsSAFNePSZbE2474fQYZX1WIsEp43C8VZs1wYJRG9JZlSaCmwaGbMiD4p_MxL64oc_GEViXr7Y6ryEGS4pXevs4nW5oQm8Lap4vVCw1bHcNXtTl2ZuuGradJa0ER_pR4q1L2OidoCnKom_JD3F65qMFz7yD0QWexTlN1FnnPJY-yTUp5GrGxHiDpO7CNSHSfV8f_969_AonUKgsLZExojV6L4vWSZFHPWumVJ2n3VbCSorN3l1qwR0TuRgTZmNJX8QwO6OgrO8q7R_Nglxg_Yq_mxR_DHyn_USp8YP83G-0YCSsD3m912ZxBIMKjxrdPe2bzn2_uGSlFWR6sL_--6ZcMFmkFkoBiAUiqp2yY_MSlaFzLDztsPGaneWCNHcShZkjQbU0j7EAi52ZsJdESSp3etWxqQ__6HxCy9FfIaVQdP4D2o5UpjC01fqS4pbo3Wk-a-7UFHjIH4M8DhwV2x0HinPsBmCXOzhElQUHO_XCI_4lKT_JM0X19cjB0wOocXkuZ78isp7Vbk3dzXgIB-61Pjnad8isqZkC7IBHvabXCFXNkHivbZle2MyYWYg8uCcpy3J3zjb46zwMWMGVLGzFbJU9FVZBXjMBITGrnRBB1WfSe5BCdDxdJhElq5CGxA3uwfIlPn5EF-3Z0avxNB_SGNoCEEEym-nM7duRQf7kpRj-wxGeNKztcD1_fJkHpQOn1ydrQ3ehLbPPiOfLAC-EnJUrsGHEB2tj_jEIzaXZDtHptwGkOyRD8ane4f4-dY8hvIUA-rGTNLIbaYzbOU7cchjxmy_2RERc_V20ZM9KqYsNoFS1KcWyPnLOSQ0-7qoaA8R2YxAg1hgoQPKsF1qZe2ZPlOAXthllgRCdYjIuFm7rnQ98B3N6YIoQALOe5yPPpHvKZz3hv7IleqGs1xT2nTsfFj743y2xLZYg0o9XjJZZrRSLPQs10Dxn5P8rk25QgQipmif8vTaak8nYBtzwP3BbmyVLSA-3oFj7zcPz8_O3fcszcnf9-wT06gLYMUTCDnQCr1Uua3Q0WEznnS9oDJXNNG-KVNtZXAJ6DcswRqkSkYDuhYZnNdeyLKZrExt2h1A0OWelNNsQo7TdSoK8WKvUuM6NxjM0Felt6wtuwFr8yEaEwOpf_2sUKvyI7Wwz6R5y9g7N5YZUSfA44bq-4C3xNvnrkcG4gHA3rQX8wjQFGFciGbC7LBnq0fqyBBnkezWZbSSaRiYgQ2jLP5I1hWOaQgW1Gtwvg4gwkAyg77jIGGYCAchKFZicnxIAHz5I7SgkC93xo-TabMz3ukr2EbYOai7895JDBcD4_3iV08K00VAfMG79PAQJj4nmQcIKnsgkU4glwP5oXVK_1EqjQMzChvFccSsvHIzG5Y5cg-zQ2xmFMtt7p0MNKqVaXVXhszVHVqnTjn-xAoBzw-my-1GAAzrAiCB4kJVOsbOuERSIILAY8FvlcG-sKlx6rk-rCxdPRLZsf-gaL_hGRSJ1-E5UzEHFoP1c7q0Dwtl5RN-uSQxaAcaJdDliYoXXczIeOdzUf0FoPFGDVJl51NJMLQ5H-SPyvmw7fE4fE1-N2pTU4ZJt6ncy0JAsvcMO4kQ2FKlkOYxAqWucnJZmdje3Njp7PR7XT-9HSeJcXKE8t4P8zgVUl5lBiJocoGC45ouJB5KXKfmTtLZp5B3EZ59whcTvGJ6BZPRTdknRRa6Z_bEG9_BUwTCI5r-O7sjR-WuleFuaJc9Y7QhUPNcmc0piFex0OziAsJxNT4grzNWMYUgKKPskPAS5yUhrpRv6DJdfIkBDmH05yjAoHdSOK5IeQvbBfGo5YzQgCQ0lSRRgD3lvOn8Z5yFvmjKfOuiwRUpZ--u0dTCmatUk-_Sj39NsFtwGUf1RMNjIS0BdkmqMZDUE054VzPknym8a6zecuXlbOYF5a1GXAdXQZGFLw8Kac5PcpVH-_vG38KZ4YwBj1DKjqh12wqYO4xnHk_9uTdHHRaiHbJcMAh-Jbh0gtXZc8uYV7iAhQIaRgHqpDWAJWNfxye2JBCxtDWP6OAKXolOXCrCQ9_yZi8cyMQHQ4MefgWn4uMBSZBQAykUxcFD7uxuhrS7CpqlRddMpmyDzYfRzQNhJwZqs793ddJeo3sl1zvvyT4Gmq_UZDckMGYxLHMqy-kQKh0odf6kE567QE5iKB7eZIucgIVzU8lX6Vc9LRKycgxh9MqVd-yHsHPqrq6I5NXoX0IJo4zu4fufjwzs_YI3VyA2vd4AqMik9Bmepi8776yuvNSCQFfOvjxqZP7Msq90_HR7Zyzg4srGzqXDfLaOX2SlwO53LlVMnF96UInNkN_VAso4rlidXV2foq8sFX8vhiQyeUjuBkjuKNTGExHUCL8kZKyat2WblTek1brL6R-FYIcvQcu90ieCO3Ym6oKKDG14qUlldABlMv6ehJQ3aBdwZRzvKpnEOhg9yGFdgFvpGBtgt8P8qvbkmm-uHDLavxqdvkSR8tT3rD8xpIs3OZo3uUtyzfgXbvu0wgWrjueg2IiUhjul2HA_LJsS3WXDY_VleIKA1vPNvDizYeWcGlU_wa6XglkaST9BkCWbz4KrSyOMCaU8q8dln53OqgPv18S14UvXLCIgUfmxXYZV452uW2vKU915qsAf3nQGOGRg1luu0wwxl-n_DbBo_kTe3y0Inp6tehZgPNgBK2St974fLMsYQ5Ky4L2n50m6tcRWs56i_FYD_tsSDxLcDWQrRGs8uCF_wc) | Visualisation interactive plein écran, zoom vectoriel, export PNG/SVG/Draw.io en 1 clic |
| **📐 Source Dendrite v3.3 (`.dendrite`)** | [`docs/diagrams/foundation_blueprint_v3.dendrite`](diagrams/foundation_blueprint_v3.dendrite) | Code source déclaratif YAML/DSL Dendrite v3.3 (grille Bento 16:9, icônes GCP officielles) |
| **🧩 Export Draw.io / Diagrams.net (`.drawio`)** | [`docs/diagrams/foundation_blueprint_v3.drawio`](diagrams/foundation_blueprint_v3.drawio) | Fichier XML natif importable dans **Draw.io**, **Lucidchart** ou **Google Slides** |

---

## 🖼️ Aperçu Visuel (Dendrite v3.3 — Bento Matrix 16:9)

[![GCP AI Foundation Blueprint — Enterprise Landing Zone (europe-west1)](diagrams/foundation_blueprint_v3.png)](diagrams/foundation_blueprint_v3.png)

---

## 1. Spécification Dendrite v3.3 (`docs/diagrams/foundation_blueprint_v3.dendrite`)

> **Sous-titre exécutif** : *12 Modules Terraform Production-Ready, Cloud Armor WAF + Cloud Run Serverless NEG / Scoped IAP, Direct VPC Egress (`cpu_idle`), GKE Autopilot (`ai-workloads`), Bastion CMEK + Backup VM, BigQuery `rag_embeddings`, Cloud KMS (`SOFTWARE`/`HSM`), Model Armor + Agent Engine Staging + Cloud Tasks PT Queue, GenAI Observability & VPC-SC Private DNS (`restricted.googleapis.com`)*

Pour re-compiler ou inspecter ce schéma en local (0 overlap, 0 clipping), utilisez votre binaire de rendu Dendrite v3.3 sur le fichier source :
```bash
node <DENDRITE_RENDER_SCRIPT> \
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
    [global_lb: "Global HTTPS LB" | "Serverless NEG & SSL"] { style: @ProductCard, width: 196, icon: "CloudLoadBalancing" }
    [iap_proxy: "Cloud IAP Proxy" | "Scoped Backend OIDC"] { style: @ProductCard, width: 196, icon: "GoogleIdentity" }
    [iap_bastion: "IAP Admin Bastion" | "Debian 13 · CMEK · Private"] { style: @ProductCard, width: 214, icon: "ComputeEngine" }
  }

  Zone @Zone3_Compute {
    area: "z3"
    title: "2. Private Compute & Registry"
    headerRight: "cloudrun · gke · artifact-registry"
    style: @ExecutionZone
    layout: row, gap: 28, align: center, justify: center

    [vpc_router_nat: "Private AI VPC\n& Cloud NAT" | "Direct VPC · PSA · DNS"] {
      style: @GatewayHubCard, icon: "VirtualPrivateCloud",
      description: "Custom VPC with Private Google Access, auto-PSA, Cloud NAT (ERRORS_ONLY/ALL), and restricted.googleapis.com private DNS"
    }

    Zone @ComputeProfilesCol {
      style: @Ghost, layout: column, gap: 14, align: stretch

      Zone @ServerlessProfile {
        title: "Profile A: Serverless Demo (cloudrun & artifact-registry)"
        style: @PeachSubGroup, width: 410, layout: row, gap: 12, align: center, justify: center
        [cloud_run_v2: "Cloud Run v2" | "Direct VPC + cpu_idle"] { style: @ProductCard, width: 184, icon: "CloudRun" }
        [artifact_reg: "Artifact Registry" | "Immutable · Cleanup"] { style: @ProductCard, width: 186, icon: "ArtifactRegistry" }
      }

      Zone @KubernetesProfile {
        title: "Profile B: Sovereign K8s (compute-gke)"
        style: @PeachSubGroup, dashed: true, width: 410, layout: row, gap: 12, align: center, justify: center
        [gke_autopilot: "GKE Autopilot" | "Private Nodes + CMEK"] { style: @ProductCard, width: 184, icon: "GKE" }
        [workload_id: "Workload Identity" | "ai-workloads / OIDC"] { style: @ProductCard, width: 186, icon: "IAM" }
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
      [cloud_monitoring: "Cloud Monitoring" | "4 GenAI Widgets · 15s P95"] { style: @ProductCard, width: 208, icon: "CloudMonitoring" }
      [cloud_logging: "Cloud Logging" | "BQ Sink + MA Metric"] { style: @ProductCard, width: 208, icon: "CloudLogging" }
      [finops_budget: "Cloud Billing" | "FinOps 50/75/90/100%"] { style: @ProductCard, width: 208, icon: "CloudBilling" }
    }

    Zone @SovereignGuardrails {
      title: "Sovereign AI Governance"
      style: @GreenSubGroup, layout: column, gap: 10, align: center
      [model_armor: "Model Armor" | "Prompt Inj. / Jailbreak / SDP"] { style: @ProductCard, width: 234, icon: "ModelArmor" }
      [secret_manager: "Secrets & PT Queue" | "CMEK · Agent Staging · Tasks"] { style: @ProductCard, width: 234, icon: "SecretManager" }
      [vpc_sc_gate: "VPC-SC & Priv DNS" | "restricted.googleapis.com"] { style: @ProductCard, width: 234, icon: "ShieldCheck" }
    }
  }

  Zone @Zone4_DataAI {
    area: "z4"
    title: "4. Data & AI"
    headerRight: "data-ai-foundation · security-kms · backup-dr"
    style: @ResourceZone
    layout: matrix, cols: 3, sizes: ["1fr", "1fr", "1fr"], gap: 18, align: center

    Zone @StorageAndLakehouse {
      title: "Encrypted Data & Vector Store"
      style: @AmberSubGroup, layout: row, gap: 12, align: center, justify: center
      [gcs_rag_bucket: "Cloud Storage" | "UBLA + PAP + CMEK"] { style: @ProductCard, width: 184, icon: "CloudStorage" }
      [bigquery_lake: "BigQuery" | "BQ · rag_embeddings"] { style: @ProductCard, width: 188, icon: "BigQuery" }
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
[SreAndFinopsCol] --> [SovereignGuardrails] { color: $GcpGreen, strokeWidth: 1.8, sourceAnchor: "right", targetAnchor: "left", curve: "step" }
[Zone3_Compute] --> [StorageAndLakehouse] { color: $EmeraldTeal, strokeWidth: 2, sourceAnchor: "bottom", targetAnchor: "top", curve: "step", label: "Storage API", sequenceBadge: "3", badgeFill: $EmeraldTeal, badgeFontColor: $SurfaceWhite }
[Zone3_Compute] --> [VertexAiPlatform] { color: $GcpBlue, strokeWidth: 2, sourceAnchor: "bottom", targetAnchor: "top", curve: "step", label: "Model Armor", sequenceBadge: "4", badgeFill: $GcpBlue, badgeFontColor: $SurfaceWhite }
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
