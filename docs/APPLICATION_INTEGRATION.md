# Guide d'Intégration Applicative sur le Blueprint 🚀

Ce guide détaille pas-à-pas comment déployer et exécuter **votre propre application d'Intelligence Artificielle** (API REST FastAPI, agent GenAI, pipeline RAG, interface Streamlit, worker d'inférence) sur l'infrastructure provisionnée par le blueprint.

> 🌟 **Exemple Concret & Complet en Production : [CivicLens](https://github.com/cloud-gtm/civiclens)**
> Pour voir comment ce modèle d'intégration est appliqué à grande échelle sur une vraie application métier combinant GKE Autopilot, Cloud SQL PostgreSQL avec `pgvector`, synthèse multimodale Gemini et authentification IAP complète, consultez le dépôt **[CivicLens (cloud-gtm/civiclens)](https://github.com/cloud-gtm/civiclens)**.

---

## 🧭 Vue d'ensemble du flux de déploiement

```mermaid
flowchart LR
    Dev(["Développeur"]) -->|1. Build & Push| AR["Artifact Registry\n(Docker Image)"]
    Dev -->|2. Tunnel IAP| Bastion["VM Bastion\n(Accès GKE Privé)"]
    Bastion -->|3. kubectl apply| K8s["Cluster GKE Autopilot"]
    
    subgraph K8s_Workload ["Pods Applicatifs (Namespace ai-workloads)"]
        Pod["Pod AI Application\n(FastAPI / Go / ADK 2.0)"]
        KSA["K8s Service Account\n(ai-workload-sa annoté iam.gke.io)"]
        Pod -.-> KSA
    end
    
    KSA ==>|Workload Identity\n(Zéro clé JSON)| GCP_Services["Services Google Cloud\n- Vertex AI (gemini-4-argon, gemini-3.8-flash, gemini-embedding-2)\n- BigQuery Lakehouse + rag_embeddings (CMEK 90j)\n- Buckets GCS RAG, Artifacts & Agent Engine Staging"]
    
    Ingress["External HTTPS Ingress\n(IP Statique + SSL Managé)"] -->|Cloud Armor WAF| Pod
```

---

## 1. Récupération des Paramètres Terraform

Après avoir exécuté `terraform apply`, récupérez directement les valeurs générées par votre infrastructure sans aucun retraitement manuel :

```bash
# Se placer dans le répertoire du blueprint
cd gcp-ai-foundation-blueprint

# Récupérer les identifiants Plug-and-Play
PROJECT_ID=$(gcloud config get-value project)
GKE_CLUSTER=$(terraform output -raw gke_cluster_name)
GKE_GSA=$(terraform output -raw gke_app_service_account_email)
GKE_NAMESPACE=$(terraform output -raw gke_kubernetes_namespace)
GKE_KSA=$(terraform output -raw gke_kubernetes_service_account)
CLOUDRUN_SA=$(terraform output -raw cloudrun_service_account_email)
CLOUDRUN_URL=$(terraform output -raw cloudrun_https_url)
CLOUDRUN_BACKEND_ID=$(terraform output -raw cloudrun_lb_backend_service_id)
VPC_NETWORK=$(terraform output -raw vpc_network_name)
SUBNET_NAME=$(terraform output -raw subnet_name)
BASTION_CMD=$(terraform output -raw bastion_ssh_command)
RAG_BUCKET=$(terraform output -raw rag_bucket_name)
ARTIFACTS_BUCKET=$(terraform output -raw artifacts_bucket_name)
BQ_DATASET=$(terraform output -raw lakehouse_dataset_id)
BQ_VECTOR_TABLE=$(terraform output -raw bigquery_vector_table_id)
WAF_POLICY=$(terraform output -raw waf_policy_name)
GLOBAL_IP_NAME=$(terraform output -raw external_ip_name)
AR_REPO_URL=$(terraform output -raw artifact_registry_repository_url)
MODEL_ARMOR_TEMPLATE=$(terraform output -raw model_armor_template_name)
MODEL_ARMOR_FLOOR=$(terraform output -raw model_armor_floor_setting_name)
INGESTION_SA=$(terraform output -raw ingestion_service_account_email)
SWP_GATEWAY_ID=$(terraform output -raw swp_gateway_id)
```

> 💡 **Contrat JSON Unifié** : Vous pouvez également consommer l'ensemble de ces paramètres en une commande via `terraform output -json agentic_platform_config` (qui inclut `artifact_registry_url`, `vertex_ai_data_residency`, les modèles GA 2026 recommandés, `bigquery_vector_table_id`, `vector_rls_enabled`, `ingestion_service_account_email`, `rag_read_only_mode`, `model_armor_floor_setting_name`, `swp_gateway_id`, `agent_engine_staging_bucket_url` et `pt_smoothing_queue_id`).

---

## 2. Option A : Déploiement sur GKE Autopilot (Workspace Production Souveraine)

Les manifests de référence complets sont disponibles dans [`examples/03-sample-app-manifests/`](../examples/03-sample-app-manifests/) (`00-namespace.yaml` à `06-agent-mcp-sandbox-deployment.yaml`), pré-alignés sur le namespace **`ai-workloads`**, le KSA d'inférence **`ai-workload-sa`**, le KSA d'ingestion **`ai-ingestion-sa`** (séparé pour l'écriture RAG & DLP lorsque `rag_read_only_mode = true`) et le déploiement **sandbox gVisor** (`06-agent-mcp-sandbox-deployment.yaml`, `runtimeClassName: gvisor`, `readOnlyRootFilesystem: true`, non-root) pour isoler les serveurs MCP et outils agentiques.

### Étape 2.1 : Packager et publier votre conteneur dans l'Artifact Registry Terraform

Le blueprint provisionne déjà un dépôt Docker régional durci (politiques de nettoyage FinOps, tags immuables en production, CMEK et `roles/artifactregistry.reader` pré-attribué au GSA GKE/Cloud Run). Utilisez directement son URL `AR_REPO_URL` sans créer de dépôt manuel :

```bash
# Depuis la racine de votre projet applicatif contenant un Dockerfile :
AR_REPO_URL=$(terraform -chdir=../gcp-ai-foundation-blueprint output -raw artifact_registry_repository_url)

gcloud builds submit \
  --tag "${AR_REPO_URL}/my-ai-app:latest" \
  --project="${PROJECT_ID}" \
  .
```

---

### Étape 2.2 : Créer le Namespace `ai-workloads` et configurer Workload Identity (Zéro Clé JSON)

Le blueprint associe automatiquement le Google Service Account (`roles/aiplatform.user`, `roles/bigquery.dataEditor` ou `roles/bigquery.dataViewer` si `rag_read_only_mode = true`, `roles/storage.objectUser` ou `roles/storage.objectViewer`, `roles/artifactregistry.reader`) au couple Kubernetes par défaut, et provisionne un second SA dédié à l'ingestion & DLP (`enable_ingestion_sa = true`) avec accès non filtré à la table vectorielle **BigQuery RLS** (`allowed_principals`) :
- **Namespace Kubernetes** : `ai-workloads` (`gke_kubernetes_namespace`)
- **K8s Service Account Inférence (KSA)** : `ai-workload-sa` (`gke_kubernetes_service_account`)
- **K8s Service Account Ingestion & DLP (KSA)** : `ai-ingestion-sa` (`gke_ingestion_service_account`)

Créez `00-namespace.yaml` et `01-service-account.yaml` :

```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: ai-workloads
---
apiVersion: v1
kind: ServiceAccount
metadata:
  name: ai-workload-sa
  namespace: ai-workloads
  annotations:
    # Lier le compte Kubernetes au compte Google Cloud créé par Terraform
    iam.gke.io/gcp-service-account: "ai-demo-xxxx-gke-ai-sa@VOTRE_PROJECT_ID.iam.gserviceaccount.com"
```

---

### Étape 2.3 : Configurer le BackendConfig (Cloud Armor WAF & IAP)

Pour attacher la politique de sécurité **Cloud Armor WAF** (règles OWASP Top 10 et Rate Limiting) à votre service, créez `02-backend-config.yaml` :

```yaml
apiVersion: cloud.google.com/v1
kind: BackendConfig
metadata:
  name: ai-app-backend-config
  namespace: ai-workloads
spec:
  securityPolicy:
    name: "ai-demo-xxxx-waf-policy" # Output Terraform: waf_policy_name
```

---

### Étape 2.4 : Déployer l'Application & le Service

Créez `03-deployment.yaml` et `04-service.yaml` en injectant l'image issue de `AR_REPO_URL` et les variables d'environnement des ressources managées :

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: my-ai-app
  namespace: ai-workloads
spec:
  replicas: 2
  selector:
    matchLabels:
      app: my-ai-app
  template:
    metadata:
      labels:
        app: my-ai-app
    spec:
      serviceAccountName: ai-workload-sa  # Workload Identity activé !
      containers:
      - name: app
        image: europe-west1-docker.pkg.dev/VOTRE_PROJECT_ID/ai-demo-xxxx-docker/my-ai-app:latest
        ports:
        - containerPort: 8080
        env:
        - name: GCP_PROJECT
          value: "VOTRE_PROJECT_ID"
        - name: GCP_REGION
          value: "europe-west1"
        - name: GEMINI_MODEL
          value: "gemini-3.8-flash"
        - name: EMBEDDING_MODEL
          value: "gemini-embedding-2"
        - name: RAG_BUCKET
          value: "gs://VOTRE_PROJECT_ID-ai-demo-xxxx-rag-docs"
        - name: ARTIFACTS_BUCKET
          value: "gs://VOTRE_PROJECT_ID-ai-demo-xxxx-artifacts"
        - name: BQ_DATASET
          value: "ai_demo_xxxx_lakehouse"
        - name: BQ_VECTOR_TABLE
          value: "rag_embeddings"
        resources:
          requests:
            cpu: "500m"
            memory: "1Gi"
          limits:
            cpu: "2"
            memory: "4Gi"
---
apiVersion: v1
kind: Service
metadata:
  name: my-ai-service
  namespace: ai-workloads
  annotations:
    cloud.google.com/backend-config: '{"default": "ai-app-backend-config"}'
    cloud.google.com/neg: '{"ingress": true}' # Requis pour GKE Ingress natif
spec:
  type: ClusterIP
  selector:
    app: my-ai-app
  ports:
  - port: 80
    targetPort: 8080
    name: http
```

---

### Étape 2.5 : Enregistrement DNS & Certificat SSL Managé Google

Pour exposer votre application via un nom de domaine propre (ex: `mon-app.votre-domaine.demo.altostrat.com`) avec terminaison TLS/HTTPS automatique :

#### A. Création du Record DNS (Cloud DNS)
Créez un enregistrement DNS de type `A` pointant vers l'IP statique globale externe (`external_ip`) générée par Terraform :

```bash
# Exemple via la CLI gcloud (dans votre projet hébergeant la zone DNS) :
gcloud dns record-sets create "mon-app.votre-domaine.demo.altostrat.com." \
  --zone="votre-zone-dns" \
  --type="A" \
  --ttl=60 \
  --rrdatas="VOTRE_IP_STATIQUE_GLOBALE" \
  --project="projet-dns"
```

*Note : Vous pouvez également déclarer cette ressource en Terraform (pattern CivicLens) :*
```hcl
resource "google_dns_record_set" "app_a_record" {
  project      = "projet-dns"
  managed_zone = "votre-zone"
  name         = "mon-app.votre-domaine.demo.altostrat.com."
  type         = "A"
  ttl          = 60
  rrdatas      = [module.security_waf[0].external_ip_address]
}
```

#### B. Certificat SSL Managé (`ManagedCertificate`)
Créez le manifest `managed-cert.yaml` pour demander un certificat TLS gratuit et renouvelé automatiquement par Google :

```yaml
apiVersion: networking.gke.io/v1
kind: ManagedCertificate
metadata:
  name: ai-app-managed-cert
  namespace: ai-workloads
spec:
  domains:
    - "mon-app.votre-domaine.demo.altostrat.com"
```

---

### Étape 2.6 : Exposer via l'External Ingress (HTTPS + IP Réservée + Certificat)

Créez ou adaptez `05-ingress.yaml` pour lier le Load Balancer externe Google Cloud, l'adresse IP globale et le certificat SSL managé :

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: ai-app-ingress
  namespace: ai-workloads
  annotations:
    kubernetes.io/ingress.class: "gce"
    # Utiliser l'IP statique globale créée par le module security-waf
    kubernetes.io/ingress.global-static-ip-name: "ai-demo-xxxx-global-ip"
    # Attacher le certificat SSL Google-managed
    networking.gke.io/managed-certificates: "ai-app-managed-cert"
    # Activer HTTP temporairement le temps du provisionnement DNS / TLS
    kubernetes.io/ingress.allow-http: "true"
spec:
  rules:
  - host: "mon-app.votre-domaine.demo.altostrat.com"
    http:
      paths:
      - path: /*
        pathType: ImplementationSpecific
        backend:
          service:
            name: my-ai-service
            port:
              name: http
```

---

### Étape 2.7 : Appliquer les manifests via le Bastion IAP

Puisque le cluster GKE Autopilot est **100% privé** (Argolis-Ready), déployez vos fichiers depuis le bastion sécurisé via le tunnel IAP :

```bash
# 1. Copier vos manifests sur le Bastion via IAP
gcloud compute scp *.yaml ai-demo-xxxx-bastion:~ \
  --zone=europe-west1-b \
  --project=VOTRE_PROJECT_ID \
  --tunnel-through-iap

# 2. Se connecter au Bastion et appliquer les manifests dans ai-workloads
gcloud compute ssh ai-demo-xxxx-bastion \
  --zone=europe-west1-b \
  --project=VOTRE_PROJECT_ID \
  --tunnel-through-iap

# (Sur le bastion) :
gcloud container clusters get-credentials ai-demo-xxxx-gke --region europe-west1 --internal-ip
kubectl apply -f 00-namespace.yaml
kubectl apply -f 01-service-account.yaml
kubectl apply -f 02-backend-config.yaml
kubectl apply -f 03-deployment.yaml
kubectl apply -f 04-service.yaml
kubectl apply -f 05-managed-cert.yaml
kubectl apply -f 05-ingress.yaml
# Optionnel (agents MCP / outils isolés en noyau espace utilisateur gVisor) :
kubectl apply -f 06-agent-mcp-sandbox-deployment.yaml

# Vérifier le statut des Pods
kubectl get pods -n ai-workloads -w
```

---

## 3. Option B : Déploiement sur Cloud Run v2 (Workspace Serverless — Direct VPC Egress + External HTTPS LB / WAF / IAP)

Pour une architecture Serverless avec dimensionnement à zéro et facturation à la requête (`cpu_idle = true`) dans un **workspace Terraform dédié (*Profil A*)** :

1. Dans votre workspace Serverless (`dev.tfvars`), activez `enable_cloudrun = true` (et `enable_gke = false`).
2. **Exposition Zero-Trust avec WAF & IAP (recommandé pour toute URL exposée)** : Activez également `enable_waf = true`, renseignez `domain_name` + `admin_email` (et optionnellement `cloudrun_iap_members`). Terraform provisionne automatiquement :
   - Un **Serverless NEG** pointant vers votre service Cloud Run (ingress verrouillé sur `INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER`),
   - Un **Backend Service External Managed** attaché à la politique **Cloud Armor WAF** (OWASP Top 10 + Rate Limiting) avec **IAP activé** et un binding IAM `roles/iap.httpsResourceAccessor` **strictement scopé à ce Backend Service**,
   - Une **URL Map**, un **Target HTTPS Proxy** (certificat SSL managé) et une **Global Forwarding Rule** exposés via `cloudrun_https_url` et `cloudrun_lb_backend_service_id`.
3. Déployez votre image issue de l'Artifact Registry géré par Terraform (`AR_REPO_URL`) :
   ```bash
   gcloud run deploy my-ai-service \
     --image="${AR_REPO_URL}/my-ai-app:latest" \
     --region="europe-west1" \
     --service-account="${CLOUDRUN_SA}" \
     --network="${VPC_NETWORK}" \
     --subnet="${SUBNET_NAME}" \
     --vpc-egress="all-traffic" \
     --set-env-vars="GCP_PROJECT=${PROJECT_ID},GCP_REGION=europe-west1,GEMINI_MODEL=gemini-3.8-flash,EMBEDDING_MODEL=gemini-embedding-2,RAG_BUCKET=${RAG_BUCKET},BQ_DATASET=${BQ_DATASET},BQ_VECTOR_TABLE=${BQ_VECTOR_TABLE},MODEL_ARMOR_TEMPLATE=${MODEL_ARMOR_TEMPLATE}" \
     --no-allow-unauthenticated \
     --project="${PROJECT_ID}"
   ```
   *(Récupérez ensuite l'URL HTTPS finale via `terraform output -raw cloudrun_https_url` et l'ID du backend pour la validation JWT IAP via `terraform output -raw cloudrun_lb_backend_service_id`.)*


---

## 4. Exemple de Code Applicatif Python (SDK `google-genai`)

Grâce à Workload Identity, votre code Python n'a **besoin d'aucun fichier de credentials ni de clé d'API**. Il s'authentifie de manière transparente :

```python
import os
from google import genai
from google.cloud import bigquery, storage

# 1. Initialisation du client Vertex AI (SDK google-genai moderne)
# L'authentification utilise directement le token injecté par Workload Identity
client = genai.Client(
    vertexai=True,
    project=os.getenv("GCP_PROJECT"),
    location=os.getenv("GCP_REGION", "europe-west1")
)

def ask_gemini(prompt: str) -> str:
    """Interroge Gemini 3.8 Flash sur Vertex AI."""
    response = client.models.generate_content(
        model="gemini-3.8-flash",
        contents=prompt
    )
    return response.text

# 2. Interrogation de BigQuery Lakehouse
def query_lakehouse(sql_query: str):
    bq_client = bigquery.Client(project=os.getenv("GCP_PROJECT"))
    return bq_client.query(sql_query).to_dataframe()

# 3. Lecture de documents RAG sur Cloud Storage
def get_rag_document(filename: str) -> str:
    storage_client = storage.Client(project=os.getenv("GCP_PROJECT"))
    bucket = storage_client.bucket(os.getenv("RAG_BUCKET").replace("gs://", ""))
    blob = bucket.blob(filename)
    return blob.download_as_text()

if __name__ == "__main__":
    answer = ask_gemini("Explique les bénéfices de Workload Identity sur GKE en 2 phrases.")
    print("Réponse Gemini :", answer)
```

---

## 5. Vérification & Observabilité

Une fois déployé :
1. **Accédez au Dashboard SRE & GenAI** : Ouvrez Cloud Monitoring via `monitoring_dashboard_id` pour observer le CPU/RAM des pods, les requêtes Cloud Armor WAF, les 4 widgets GenAI Vertex AI et la métrique `model_armor_blocks`.
2. **Consultez les logs applicatifs dans BigQuery** :
   ```sql
   SELECT timestamp, severity, textPayload
   FROM `VOTRE_PROJECT_ID.ai_demo_xxxx_logs.stdout_*`
   ORDER BY timestamp DESC
   LIMIT 100;
   ```
3. **Surveillez votre consommation** : Le module `finops-budget` vous notifiera automatiquement dès que 50% du budget alloué est atteint.
