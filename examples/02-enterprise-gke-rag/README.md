# Exemple 02 : Enterprise GKE RAG Landing Zone

Cet exemple déploie une zone d'atterrissage complète et hautement sécurisée pour des applications GenAI d'entreprise, des systèmes RAG (Retrieval-Augmented Generation) et des plateformes d'agents autonomes :

- **Réseau** : VPC avec plages secondaires pour Pods/Services, Cloud Router, Cloud NAT (`ALL`), Private Service Access (PSA), et zone Cloud DNS privée `restricted.googleapis.com` (`199.36.153.4/30`) + route VPC auto-activée dès que `enable_vpc_sc = true`.
- **Sécurité Edge & Zero Trust** : Cloud Armor WAF (CRS OWASP Top 10 avec SQLi/XSS enforcés + Rate Limiting), IP statique globale, certificat SSL managé Google, accès Zero Trust IAP.
- **Chiffrement Souverain (CMEK / HSM)** : Trousseau Cloud KMS régional + clé symétrique rotation automatique 90 jours (`modules/security-kms`, mode `SOFTWARE` ou `HSM` via `kms_protection_level`) reliée à BigQuery, Cloud Storage, Artifact Registry, Secret Manager, GKE et au disque du Bastion.
- **Supply Chain Conteneurs** : Dépôt Docker régional Artifact Registry (`modules/artifact-registry`) avec règles de nettoyage, tags immuables (`deletion_protection`) et `roles/artifactregistry.reader` scopé au SA GKE.
- **Gouvernance IA Souveraine** : Garde-fous **Model Armor** (Prompt Injection, Jailbreak, SDP, RAI), **Secret Manager** régional, bucket staging **Vertex AI Agent Engine**, file Cloud Tasks PT smoothing, API **Discovery Engine** et périmètre **VPC Service Controls** optionnel (`modules/ai-governance`).
- **Compute** : Cluster GKE Autopilot privé, sans adresse IP externe sur les nœuds, avec Workload Identity aligné sur `ai-workloads/ai-workload-sa` (`gke_kubernetes_namespace` / `gke_kubernetes_service_account`).
- **Administration** : Bastion Linux **Debian 13** privé (CMEK) accessible uniquement via tunnel IAP (OS Login activé, `kubectl` et `gke-gcloud-auth-plugin` préinstallés).
- **Data & AI** : Dataset BigQuery Lakehouse + table vectorielle `rag_embeddings` (`FLOAT64 REPEATED`), double bucket GCS (Documents RAG & Artefacts IA).
- **Observabilité** : Sink Cloud Logging avec filtre de résilience de schéma (`table_invalid_schema`), 4 widgets GenAI Vertex AI, métrique/alerte `model_armor_blocks` et Cockpit unifié Cloud Monitoring.

## Déploiement

```bash
terraform init
terraform apply -var="project_id=VOTRE_PROJECT_ID" -var="admin_email=votre-email@example.com"
```
