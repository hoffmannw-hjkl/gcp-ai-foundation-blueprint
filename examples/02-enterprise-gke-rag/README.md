# Exemple 02 : Enterprise GKE RAG Landing Zone

Cet exemple déploie une zone d'atterrissage complète et hautement sécurisée pour des applications GenAI d'entreprise, des systèmes RAG (Retrieval-Augmented Generation) et des plateformes d'agents autonomes :

- **Réseau** : VPC avec plages secondaires pour Pods/Services, Cloud Router, Cloud NAT, et Private Service Access (PSA).
- **Sécurité Edge & Zero Trust** : Cloud Armor WAF (CRS OWASP Top 10 avec SQLi/XSS enforcés + Rate Limiting), IP statique globale, certificat SSL managé Google, accès Zero Trust IAP.
- **Chiffrement Souverain (CMEK)** : Trousseau Cloud KMS régional + clé symétrique rotation automatique 90 jours (`modules/security-kms`) reliée à BigQuery et Cloud Storage.
- **Supply Chain Conteneurs** : Dépôt Docker régional Artifact Registry (`modules/artifact-registry`) avec règles de nettoyage et `roles/artifactregistry.reader` scopé au SA GKE.
- **Gouvernance IA Souveraine** : Garde-fous **Model Armor** (Prompt Injection, Jailbreak, SDP, RAI), **Secret Manager** régional, API **Discovery Engine** et périmètre **VPC Service Controls** optionnel (`modules/ai-governance`).
- **Compute** : Cluster GKE Autopilot privé, sans adresse IP externe sur les nœuds, avec Workload Identity configuré pour Vertex AI et BigQuery.
- **Administration** : Bastion Linux **Debian 13** privé accessible uniquement via tunnel IAP (OS Login activé, `kubectl` et `gke-gcloud-auth-plugin` préinstallés).
- **Data & AI** : Dataset BigQuery Lakehouse pour le stockage de vecteurs et embeddings, double bucket GCS (Documents RAG & Artefacts IA).
- **Observabilité** : Sink Cloud Logging avec filtre de résilience de schéma (`table_invalid_schema`), alertes SRE et Cockpit unifié Cloud Monitoring.

## Déploiement

```bash
terraform init
terraform apply -var="project_id=VOTRE_PROJECT_ID" -var="admin_email=votre-email@example.com"
```
