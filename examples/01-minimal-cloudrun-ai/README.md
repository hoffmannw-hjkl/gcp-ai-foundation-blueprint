# Exemple 01 : Minimal Cloud Run AI

Cet exemple déploie une architecture AI Serverless minimale, rapide à instancier (< 3 minutes) et particulièrement économique pour les démonstrations et POCs :

- **Réseau** : VPC privé avec Cloud NAT et Direct VPC Egress.
- **Sécurité** : Politique Cloud Armor WAF (OWASP Top 10 + Rate Limiting) et Cloud Run privé par défaut (`allow_unauthenticated = false`).
- **Compute** : Service Cloud Run v2 (scale-to-zero) relié au VPC avec compte de service dédié et rôles IAM ciblés (Vertex AI, dataset BigQuery, buckets GCS).
- **Data** : Dataset BigQuery managé pour l'analytique et les embeddings.

## Déploiement

```bash
terraform init
terraform apply -var="project_id=VOTRE_PROJECT_ID"
```
