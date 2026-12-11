# 04 - Chatbot RAG Démo GCP (Comparateur Recherche Lexicale vs RAG Hybride RRF) 🤖⚖️

> **Projet de démonstration avant-vente prêt à l'emploi** écrit en **Go pure stdlib** (zéro dépendance externe), conçu pour illustrer en clientèle l'apport immédiat du **RAG Hybride (Embeddings `gemini-embedding-2` + Lexical RRF) et du Grounding Vertex AI** face à une recherche lexicale classique par mots-clés.

Ce projet met en pratique le [**Prompt de Développement**](PROMPT.md) et se déploie en 2 minutes sur le **GCP AI Foundation Blueprint** (Cloud Run v2 + External HTTPS LB/WAF/IAP ou GKE Autopilot).

> 📦 **Dépôt d'Application Dédié** : Pour cloner et développer uniquement l'application sans l'infrastructure, consultez le dépôt autonome [**`cloud-gtm/app-rag-comparison`**](https://github.com/cloud-gtm/app-rag-comparison).

---

## 🌟 Fonctionnalités Clés & Architecture

1. **Comparateur Recherche Classique vs RAG Hybride RRF (`k = 60`)** :
   - **Mode Recherche Classique (`/api/search/classic`)** : Recherche purement lexicale par mots-clés renvoyant des extraits bruts sans synthèse.
   - **Mode RAG GenAI (`/api/chat/stream`)** : Fusion **Reciprocal Rank Fusion (RRF)** combinant similarité cosinus sur vecteurs **`gemini-embedding-2`** et score lexical, puis génération sourcée par **`gemini-3.8-flash`** (ou `gemini-4-argon`) avec citations interactives.
2. **Persistance Cloud Storage (`corpus.json`) & BigQuery `VECTOR_SEARCH` avec ACLs (`allowed_principals`)** :
   - **GCS `corpus.json`** (`RAG_BUCKET`) : hydratation best-effort du corpus au démarrage et sauvegarde *write-through* atomique à chaque ingestion de document (`gcs_persisted` exposé sur `/healthz`).
   - **BigQuery `VECTOR_SEARCH` & RLS** (`BQ_DATASET` + `BQ_VECTOR_TABLE=rag_embeddings`) : synchronisation optionnelle des vecteurs `FLOAT64 REPEATED` avec la colonne **`allowed_principals`** (compatible **BigQuery Row-Level Security** `SESSION_USER() IN UNNEST(allowed_principals)`) et recherche vectorielle SQL native dans le Lakehouse provisionné par Terraform.
3. **Gouvernance & Sécurité Zero Trust Intégrées** :
   - **Model Armor** (`MODEL_ARMOR_TEMPLATE`) + **Floor Settings projet** (`AI_PLATFORM` / `GOOGLE_MCP_SERVER`) : assainissement temps réel des prompts utilisateur (`sanitizeUserPrompt`) et des réponses modèles (`sanitizeModelResponse`) avant émission.
   - **IAP JWT ES256 & Filtrage par Principal** (`IAP_AUDIENCE`, `REQUIRE_IAP_AUTH`) : vérification cryptographique de l'en-tête `X-Goog-IAP-JWT-Assertion` sur les routes d'écriture via le jeu JWK Google Cloud IAP et propagation de l'identité pour les ACLs `allowed_principals`.
   - **En-têtes HTTP durcis** : CSP stricte, `X-Content-Type-Options: nosniff`, `X-Frame-Options: DENY` et bornes de taille sur les uploads (10 MiB max).
4. **Bandeau de Télémétrie Runtime SSE Transparent (`meta`)** :
   - Avant le streaming des jetons, l'événement SSE `meta` publie en toute transparence le mode d'exécution réel (`generation_mode`: Vertex AI live vs fallback local, `retrieval_engine`: Hybrid RRF vs BigQuery `VECTOR_SEARCH` vs lexical, `gcs_persisted`, `bigquery_enabled`, `model_armor_active`, `model`, `embedding_model`).
5. **Binaire Statique Ultra-Sobre** :
   - Backend Go pure bibliothèque standard + frontend embarqué via `embed.FS` (démarrage < 1s sur Cloud Run, scale-to-zero).

---

## ⚙️ Variables d'Environnement

| Variable | Défaut | Rôle |
| :--- | :--- | :--- |
| `GCP_PROJECT` | `my-gcp-ai-project-id` | Identifiant du projet GCP cible. |
| `GCP_REGION` | `europe-west1` | Région Vertex AI et Model Armor. |
| `GEMINI_MODEL` | `gemini-3.8-flash` | Modèle de génération actif (`gemini-3.8-flash` ou `gemini-4-argon`). |
| `EMBEDDING_MODEL` | `gemini-embedding-2` | Modèle d'embeddings Vertex AI pour le moteur Hybrid RRF. |
| `RAG_BUCKET` | `<GCP_PROJECT>-rag-docs` | Bucket GCS persistant le snapshot `corpus.json` (`terraform output -raw rag_bucket_name`). |
| `BQ_DATASET` | *(vide)* | Active la persistance et le `VECTOR_SEARCH` BigQuery (`terraform output -raw lakehouse_dataset_id`). |
| `BQ_VECTOR_TABLE` | `rag_embeddings` | Table BigQuery des embeddings (`terraform output -raw bigquery_vector_table_id`). |
| `MODEL_ARMOR_TEMPLATE` | *(vide)* | Nom complet du template Model Armor (`terraform output -raw model_armor_template_name`). |
| `IAP_AUDIENCE` | *(vide)* | Audience JWT IAP (`/projects/<NUM>/global/backendServices/<ID>`). Active la vérification ES256 sur les routes d'écriture. |

---

## 🚀 Lancement Local & Tests Unitaires

```bash
cd examples/04-rag-comparison-chatbot

# 1. Vérification statique et 9 tests unitaires avec détecteur de data-races (ou `make go-test` à la racine)
go vet ./...
go test -race -v ./...

# 2. Exécution locale avec vos identifiants GCP (ou mode fallback hors-ligne)
export GCP_PROJECT=$(gcloud config get-value project)
export GCP_REGION="europe-west1"
export GEMINI_MODEL="gemini-3.8-flash"
export EMBEDDING_MODEL="gemini-embedding-2"
export GOOGLE_OAUTH_ACCESS_TOKEN=$(gcloud auth print-access-token)

go run main.go
# Accédez à http://localhost:8080 (healthcheck : http://localhost:8080/healthz)
```

---

## ☁️ Déploiement sur Cloud Run (via les Outputs du Blueprint)

```bash
# Récupérer les ressources provisionnées par Terraform (depuis la racine du blueprint)
AR_REPO_URL=$(terraform output -raw artifact_registry_repository_url)
CLOUDRUN_SA=$(terraform output -raw cloudrun_service_account_email)
VPC_NETWORK=$(terraform output -raw vpc_network_name)
SUBNET_NAME=$(terraform output -raw subnet_name)
RAG_BUCKET=$(terraform output -raw rag_bucket_name)
BQ_DATASET=$(terraform output -raw lakehouse_dataset_id)
MODEL_ARMOR_TEMPLATE=$(terraform output -raw model_armor_template_name)

# 1. Build de l'image Docker dans le dépôt Artifact Registry géré par Terraform
cd examples/04-rag-comparison-chatbot
gcloud builds submit --tag "${AR_REPO_URL}/rag-chatbot:latest" .

# 2. Déploiement Serverless (Zero Trust : --no-allow-unauthenticated + Direct VPC Egress)
gcloud run deploy rag-comparison-demo \
  --image "${AR_REPO_URL}/rag-chatbot:latest" \
  --region europe-west1 \
  --service-account "${CLOUDRUN_SA}" \
  --network "${VPC_NETWORK}" \
  --subnet "${SUBNET_NAME}" \
  --vpc-egress all-traffic \
  --no-allow-unauthenticated \
  --set-env-vars "GCP_PROJECT=${GCP_PROJECT},GCP_REGION=europe-west1,GEMINI_MODEL=gemini-3.8-flash,EMBEDDING_MODEL=gemini-embedding-2,RAG_BUCKET=${RAG_BUCKET},BQ_DATASET=${BQ_DATASET},BQ_VECTOR_TABLE=rag_embeddings,MODEL_ARMOR_TEMPLATE=${MODEL_ARMOR_TEMPLATE}"

# Optionnel : pour un accès local sécurisé derrière IAM sans exposition publique,
# utilisez le proxy loopback (127.0.0.1:8085) avec TARGET_URL=https://<votre-service>.a.run.app python3 proxy.py
```

---

## ☸️ Déploiement sur GKE Autopilot (via le Blueprint)

Utilisez les templates Kubernetes du dossier [`examples/03-sample-app-manifests/`](../03-sample-app-manifests/) (namespace **`ai-workloads`**, KSA d'inférence **`ai-workload-sa`**, KSA d'ingestion **`ai-ingestion-sa`** et déploiement sandbox gVisor **`06-agent-mcp-sandbox-deployment.yaml`**) en pointant l'image vers `${AR_REPO_URL}/rag-chatbot:latest`. Le pod bénéficiera automatiquement de **Workload Identity** sans aucune clé JSON statique.
