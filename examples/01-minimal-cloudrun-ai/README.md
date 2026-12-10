# Exemple 01 : Minimal Cloud Run AI

Cet exemple déploie une architecture AI Serverless minimale, rapide à instancier (~2 minutes) et optimisée FinOps (*scale-to-zero*) pour les démonstrations et POCs :

- **Réseau (`modules/networking`)** : VPC privé avec Cloud NAT (`nat_log_filter = "ERRORS_ONLY"` par défaut pour maîtriser les coûts de logs), Direct VPC Egress et Private Service Access désactivé (`enable_private_service_access = false`, aligné avec le comportement automatique hors GKE du blueprint racine).
- **Sécurité** : Service Cloud Run v2 privé par défaut (`allow_unauthenticated = false`) avec IAM strictement scopé aux ressources (dataset BigQuery + buckets GCS). Pour une exposition Internet protégée par **Cloud Armor WAF + External HTTPS Load Balancer + Serverless NEG + IAP scopé au Backend Service**, ainsi que l'observabilité GenAI (4 widgets Vertex AI + métrique `model_armor_blocks`), déployez le blueprint racine (`enable_cloudrun = true`, `enable_waf = true`, `enable_observability = true`) dans un workspace Terraform dédié.
- **Compute (`modules/compute-cloudrun`)** : Service Cloud Run v2 (*scale-to-zero*, `cpu_idle = true` par défaut pour la facturation FinOps à la requête avec `startup_cpu_boost`, timeout `300s` pour streaming SSE/LLM) relié au VPC via Direct VPC Egress.
- **Data & AI (`modules/data-ai-foundation`)** : Dataset BigQuery Lakehouse avec table vectorielle partitionnée/clusterisée **`rag_embeddings`** (`embedding FLOAT64 REPEATED`, prête pour `VECTOR_SEARCH` avec `gemini-embedding-2`), et buckets GCS RAG & artefacts (`UBLA`, `public_access_prevention = "enforced"`, versioning).

## Déploiement

```bash
terraform init
terraform apply -var="project_id=VOTRE_PROJECT_ID"
```
