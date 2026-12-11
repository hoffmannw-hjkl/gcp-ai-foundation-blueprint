# Exemple 02 : Enterprise GKE RAG Landing Zone

Cet exemple déploie une zone d'atterrissage complète et hautement sécurisée pour des applications GenAI d'entreprise, des systèmes RAG (Retrieval-Augmented Generation) et des plateformes d'agents autonomes :

- **Réseau & Egress Agentique L7** : VPC avec plages secondaires pour Pods/Services, Cloud Router, Cloud NAT (`ALL`), Private Service Access (PSA), **Cloud Secure Web Proxy (SWP)** optionnel (`enable_secure_web_proxy`, sous-réseau `REGIONAL_MANAGED_PROXY` `10.10.240.0/23`, allowlist `swp_allowed_urls` + `DENY` par défaut) et zone Cloud DNS privée `restricted.googleapis.com` (`199.36.153.4/30`) + route VPC auto-activée dès que `enable_vpc_sc = true`.
- **Sécurité Edge & Zero Trust** : Cloud Armor WAF (CRS OWASP Top 10 avec SQLi/XSS enforcés + Rate Limiting), IP statique globale, certificat SSL managé Google, accès Zero Trust IAP.
- **Chiffrement Souverain (CMEK / HSM)** : Trousseau Cloud KMS régional + clé symétrique rotation automatique 90 jours (`modules/security-kms`, mode `SOFTWARE` ou `HSM` via `kms_protection_level`) reliée à BigQuery, Cloud Storage, Artifact Registry, Secret Manager, GKE et au disque du Bastion.
- **Supply Chain Conteneurs** : Dépôt Docker régional Artifact Registry (`modules/artifact-registry`) avec règles de nettoyage, tags immuables (`deletion_protection`) et `roles/artifactregistry.reader` scopé au SA GKE.
- **Gouvernance IA Souveraine** : Garde-fous **Model Armor** (template régional + **Floor Settings projet** imposés par l'infra sur `AI_PLATFORM` et `GOOGLE_MCP_SERVER` via `enable_model_armor_floor_setting = true`), **Secret Manager** régional, bucket staging **Vertex AI Agent Engine**, file Cloud Tasks PT smoothing, API **Discovery Engine** et périmètre **VPC Service Controls** optionnel (`modules/ai-governance`).
- **Compute & Isolation MCP** : Cluster GKE Autopilot privé, sans adresse IP externe sur les nœuds, Workload Identity aligné sur `ai-workloads/ai-workload-sa` en **mode lecture seule RAG par défaut (`rag_read_only_mode = true`)**, et manifeste **sandbox gVisor** (`examples/03-sample-app-manifests/06-agent-mcp-sandbox-deployment.yaml`) pour les outils MCP.
- **Administration** : Bastion Linux **Debian 13** privé (CMEK) accessible uniquement via tunnel IAP (OS Login activé, `kubectl` et `gke-gcloud-auth-plugin` préinstallés).
- **Data, RAG RLS & Ingestion Séparée** : Dataset BigQuery Lakehouse + table vectorielle `rag_embeddings` (`FLOAT64 REPEATED`, `allowed_principals`) protégée par **BigQuery Row-Level Security (`enable_vector_rls = true`)**, **SA dédié d'ingestion & DLP (`ai-ingestion-sa`)**, et double bucket GCS (Documents RAG & Artefacts IA).
- **Observabilité & Sync Diagrammes** : Sink Cloud Logging avec filtre de résilience de schéma (`table_invalid_schema`), 4 widgets GenAI Vertex AI, métrique/alerte `model_armor_blocks`, Cockpit unifié Cloud Monitoring et contrôle zéro dérive des diagrammes (`make diagrams-check`).

## Déploiement

```bash
terraform init
terraform apply -var="project_id=VOTRE_PROJECT_ID" -var="admin_email=votre-email@example.com"
```
