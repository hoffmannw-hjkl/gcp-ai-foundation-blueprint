# Directives Projet GCP AI Foundation Blueprint - Jetski Pair Programming

## Objectif du Référentiel
Fournir une fondation d'infrastructure Terraform (Landing Zone / Baseline) standardisée, sécurisée et réutilisable pour toutes les démonstrations d'Intelligence Artificielle sur Google Cloud (programmes Elevate & Spark).
Ce socle est agnostique du code applicatif et respecte les meilleures pratiques Google Cloud Well-Architected, les contraintes Argolis et les règles de sécurité d'entreprise (Zero Trust, WAF, Least Privilege).

## Règle de Synchronisation Git & Pull Requests (GTM)

- **Dépôt personnel (`github`)** : fork GitHub personnel du contributeur (push direct sur `main` ou branche de travail).
- **Dépôt officiel (`gtm`)** : `https://github.com/cloud-gtm/gcp-ai-foundation-blueprint`. Les modifications sur `gtm` doivent impérativement passer par une Pull Request.
- **Cadence des PRs** :
  - Commits réguliers et atomiques pour chaque étape logique.
  - Tous les ~5 commits (ou lors de la finalisation d'un module/étape importante), exécuter le script `./scripts/sync-gtm.sh` (ou `./scripts/sync-gtm.sh --force`).
  - Le script gère la synchronisation bidirectionnelle, la création de la PR temporaire sur `gtm` et le merge propre.

## Standards d'Architecture & Best Practices

1. **Argolis-Ready & Isolation Réseau** :
   - Aucun composant ne doit requérir d'IP publique directe sur les machines virtuelles ou les nœuds Kubernetes (`constraints/compute.vmExternalIpAccess`).
   - Accès sortant sécurisé via Cloud NAT (`nat_log_filter = "ERRORS_ONLY"` par défaut pour FinOps, `ALL` en audit Profil B) et Cloud Router ; Private Service Access (`/16`) aligné automatiquement sur `enable_gke`.
   - **Cloud Secure Web Proxy (SWP)** optionnel (`enable_secure_web_proxy`) sur sous-réseau `REGIONAL_MANAGED_PROXY` (`10.10.240.0/23`, `NEXT_HOP_ROUTING_MODE`) avec liste blanche L7 (`swp_allowed_urls`, priorité 1000) et règle `deny-all-default-egress` (priorité 65000) anti-exfiltration agentique.
   - Accès administratif privé via IAP (`35.235.240.0/20`) et Bastion Debian 13 (OS Login, Shielded VM, disque `pd-balanced` chiffré CMEK, règle pare-feu ciblée sur le SA).
   - Zone Cloud DNS privée `restricted.googleapis.com` (`199.36.153.4/30`) + route VPC personnalisée auto-provisionnée dès que `enable_vpc_sc = true`.
   - Domaines DNS alignés sur la convention Argolis (`*.demo.altostrat.com` ou zones Cloud DNS managées).

2. **Sécurité Edge, WAF, CMEK & Gouvernance IA** :
   - Cloud Armor configuré avec règles OWASP Top 10 CRS v3.3 (`waf_enforce_sqli_xss = true` par défaut, exclusion POST exacte sur `/api/documents/upload`), rate limiting adaptatif et protection L7.
   - Stack **External HTTPS Load Balancer + Serverless NEG + IAP scopé au Backend Service** pour Cloud Run (`ingress = INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER` quand `enable_waf = true`).
   - Chiffrement **Cloud KMS CMEK** (rotation 90j, `kms_protection_level = "SOFTWARE"` ou **`"HSM"`** FIPS 140-2 Level 3) câblé sur GCS, BigQuery, Artifact Registry, Secret Manager, GKE, Cloud Run, Backup for GKE et Bastion.
   - **AI Governance** (`modules/ai-governance`) : Model Armor (`INSPECT_AND_BLOCK`) + **Floor Settings projet** (`google_model_armor_floorsetting.project_floor`, couvrant `AI_PLATFORM` et `GOOGLE_MCP_SERVER`), Secret Manager régional, bucket staging **Vertex AI Agent Engine / ADK**, file **Cloud Tasks** de lissage Provisioned Throughput (PT) et VPC-SC optionnel.

3. **Data, AI Stack Baseline, Sécurité RAG & Stratégie 2 Workspaces** :
   - Vertex AI avec modèles actifs GA 2026 uniquement (`gemini-4-argon`, `gemini-3.8-flash`, `gemini-embedding-2`) et IAM Least Privilege : séparation stricte entre le SA dédié d'ingestion & DLP (`enable_ingestion_sa`, `ai-workloads/ai-ingestion-sa`, `dlp.googleapis.com`) et les runtimes d'inférence restreignables en lecture seule (`rag_read_only_mode = true` → `roles/bigquery.dataViewer` & `roles/storage.objectViewer`).
   - BigQuery Lakehouse avec politique IAM autoritaire (anti-`projectReaders`), chiffrement CMEK, table vectorielle partitionnée/clusterisée `rag_embeddings` (`FLOAT64 REPEATED`, `allowed_principals` `STRING REPEATED`) et **BigQuery Row-Level Security (RLS)** (`enable_vector_rls = true`, filtrage `SESSION_USER() IN UNNEST(allowed_principals)`).
   - Isolation des outils MCP et exécutions agentiques non fiables sur GKE Autopilot via **gVisor** (`runtimeClassName: gvisor`, `readOnlyRootFilesystem`, non-root, drop `ALL` capabilities dans `examples/03-sample-app-manifests/06-agent-mcp-sandbox-deployment.yaml`).
   - Cloud Storage avec versioning, chiffrement CMEK, `uniform_bucket_level_access = true` et `public_access_prevention = "enforced"`.
   - Déployer **Profil A (Dev/Démo Serverless)** et **Profil B (Production Souveraine GKE)** dans **deux workspaces / états Terraform distincts** (ne jamais basculer `enable_gke` à chaud sur un même état live).

4. **Observabilité, Résilience SRE & Portes de Qualité (IaC + Diagrammes 2D/3D)** :
   - Sink Cloud Logging vers BigQuery durci anti-`table_invalid_schema` avec exclusion automatique des VPC Flow Logs hors GKE (`exclude_vpc_flow_logs`).
   - Cockpit Cloud Monitoring avec 4 widgets GenAI Vertex AI, métrique log-based et alerte `model_armor_blocks`, et seuil de latence P95 GenAI (`high_latency_threshold_ms = 15000`).
   - Backup & DR (`google-beta`) : coffres immuables WORM (quotidien + DR), Backup for GKE (`gke_backup_delete_lock_days`, `gke_backup_retention_locked`) et plan quotidien **Backup & DR VM** associé au Bastion.
   - **Synchronisation Architecture ⇄ Diagrammes 2D/3D obligatoire** : après toute modification `.tf` ou manifeste K8s, exécuter `make diagrams-sync` puis vérifier zéro dérive via `make diagrams-check` (également bloquant dans `verify.sh`, `.github/workflows/ci.yml` et le hook Git installé via `make install-hooks`).
   - Validation systématique avant commit/PR : `./.agents/skills/terraform-blueprint-validation/scripts/verify.sh` (4 étapes, dont `scripts/sync-diagrams.py --check` et **14 tests unitaires Terraform mockés**) et `make go-test` (`go vet` + **9 tests `go test -race`**).
