# Application Integration & Workload Deployment Guide 🚀

This guide provides a step-by-step walkthrough on how to deploy and run **your own Artificial Intelligence applications** (FastAPI backend, GenAI agent, RAG pipeline, Streamlit UI, vLLM inference worker) on top of the infrastructure provisioned by this blueprint.

> 🌟 **Full Production Reference Implementation: [CivicLens](https://github.com/cloud-gtm/civiclens)**
> To see this deployment pattern implemented in a large-scale real-world AI application combining GKE Autopilot, Cloud SQL PostgreSQL with `pgvector`, Gemini multimodality, and full IAP authentication, explore the companion repository **[CivicLens (cloud-gtm/civiclens)](https://github.com/cloud-gtm/civiclens)**.

---

## 🧭 Deployment Workflow Overview

```mermaid
flowchart LR
    Dev(["Developer"]) -->|1. Build & Push| AR["Artifact Registry\n(Docker Image)"]
    Dev -->|2. IAP Tunnel| Bastion["Bastion VM\n(Private GKE Access)"]
    Bastion -->|3. kubectl apply| K8s["GKE Autopilot Cluster"]
    
    subgraph K8s_Workload ["Application Pods (Namespace ai-workloads)"]
        Pod["AI App Pod\n(FastAPI / Go / ADK 2.0)"]
        KSA["K8s Service Account\n(ai-workload-sa annotated iam.gke.io)"]
        Pod -.-> KSA
    end
    
    KSA ==>|Workload Identity\n(Zero JSON keys)| GCP_Services["Google Cloud Services\n- Vertex AI (gemini-4-argon, gemini-3.8-flash, gemini-embedding-2)\n- BigQuery Lakehouse + rag_embeddings (CMEK 90d)\n- GCS RAG, Artifacts & Agent Engine Staging Buckets"]
    
    Ingress["External HTTPS Ingress\n(Static Global IP + Managed SSL)"] -->|Cloud Armor WAF| Pod
```

---

## 1. Retrieve Terraform Outputs

After running `terraform apply`, extract the resource identifiers and endpoints directly without manual string parsing:

```bash
cd gcp-ai-foundation-blueprint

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

> 💡 **Unified JSON Contract**: You can also consume all runtime parameters in one call via `terraform output -json agentic_platform_config` (which includes `artifact_registry_url`, `vertex_ai_data_residency`, recommended active 2026 GA models, `bigquery_vector_table_id`, `vector_rls_enabled`, `ingestion_service_account_email`, `rag_read_only_mode`, `model_armor_floor_setting_name`, `swp_gateway_id`, `agent_engine_staging_bucket_url`, and `pt_smoothing_queue_id`).

---

## 2. Option A: Deploy on GKE Autopilot (Sovereign Production Workspace)

Complete reference manifests are available in [`examples/03-sample-app-manifests/`](../examples/03-sample-app-manifests/) (`00-namespace.yaml` through `06-agent-mcp-sandbox-deployment.yaml`), pre-aligned on namespace **`ai-workloads`**, inference KSA **`ai-workload-sa`**, dedicated ingestion KSA **`ai-ingestion-sa`** (separated for RAG & DLP writes when `rag_read_only_mode = true`), and the **gVisor MCP sandbox deployment** (`06-agent-mcp-sandbox-deployment.yaml`, `runtimeClassName: gvisor`, `readOnlyRootFilesystem: true`, non-root) for isolating untrusted MCP servers and agent tools.

### Step 2.1: Package and Publish Your Container to the Terraform Artifact Registry

The blueprint already provisions a hardened regional Docker repository (automated FinOps cleanup policies, immutable tags in production, CMEK encryption, and `roles/artifactregistry.reader` pre-bound to the GKE/Cloud Run GSA). Push directly to `AR_REPO_URL` without creating a manual repository:

```bash
# From your application directory containing a Dockerfile:
AR_REPO_URL=$(terraform -chdir=../gcp-ai-foundation-blueprint output -raw artifact_registry_repository_url)

gcloud builds submit \
  --tag "${AR_REPO_URL}/my-ai-app:latest" \
  --project="${PROJECT_ID}" \
  .
```

---

### Step 2.2: Create Namespace `ai-workloads` & Configure Workload Identity (Zero JSON Keys)

The blueprint automatically binds the Google Service Account (`roles/aiplatform.user`, `roles/bigquery.dataEditor` or `roles/bigquery.dataViewer` when `rag_read_only_mode = true`, `roles/storage.objectUser` or `roles/storage.objectViewer`, `roles/artifactregistry.reader`) to the default Kubernetes identity, and provisions a dedicated ingestion & DLP SA (`enable_ingestion_sa = true`) with unfiltered **BigQuery RLS** (`allowed_principals`) access:
- **Kubernetes Namespace**: `ai-workloads` (`gke_kubernetes_namespace`)
- **Inference K8s Service Account (KSA)**: `ai-workload-sa` (`gke_kubernetes_service_account`)
- **Ingestion & DLP K8s Service Account (KSA)**: `ai-ingestion-sa` (`gke_ingestion_service_account`)

Create `00-namespace.yaml` and `01-service-account.yaml`:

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
    iam.gke.io/gcp-service-account: "ai-demo-xxxx-gke-ai-sa@YOUR_PROJECT_ID.iam.gserviceaccount.com"
```

---

### Step 2.3: Configure BackendConfig (Cloud Armor WAF)

Attach the **Cloud Armor WAF** policy (OWASP Top 10 rules and Rate Limiting) via `02-backend-config.yaml`:

```yaml
apiVersion: cloud.google.com/v1
kind: BackendConfig
metadata:
  name: ai-app-backend-config
  namespace: ai-workloads
spec:
  securityPolicy:
    name: "ai-demo-xxxx-waf-policy" # Terraform output: waf_policy_name
```

---

### Step 2.4: Deploy the Application & Service

Create `03-deployment.yaml` and `04-service.yaml` referencing your `AR_REPO_URL` image and managed resource environment variables:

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
      serviceAccountName: ai-workload-sa  # Workload Identity enabled!
      containers:
      - name: app
        image: europe-west1-docker.pkg.dev/YOUR_PROJECT_ID/ai-demo-xxxx-docker/my-ai-app:latest
        ports:
        - containerPort: 8080
        env:
        - name: GCP_PROJECT
          value: "YOUR_PROJECT_ID"
        - name: GCP_REGION
          value: "europe-west1"
        - name: GEMINI_MODEL
          value: "gemini-3.8-flash"
        - name: EMBEDDING_MODEL
          value: "gemini-embedding-2"
        - name: RAG_BUCKET
          value: "gs://YOUR_PROJECT_ID-ai-demo-xxxx-rag-docs"
        - name: ARTIFACTS_BUCKET
          value: "gs://YOUR_PROJECT_ID-ai-demo-xxxx-artifacts"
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
    cloud.google.com/neg: '{"ingress": true}' # Required for native GKE Ingress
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

### Step 2.5: DNS Record (Cloud DNS) & Google-managed SSL Certificate
 
To expose your service under a custom domain (e.g., `my-app.your-domain.demo.altostrat.com`) with automated HTTPS termination:
 
#### A. Create DNS A Record (Cloud DNS)
Point an `A` record to the reserved static global external IP (`external_ip`) generated by Terraform:
 
```bash
# Example via gcloud CLI (in the project hosting your Cloud DNS zone):
gcloud dns record-sets create "my-app.your-domain.demo.altostrat.com." \
  --zone="your-dns-zone" \
  --type="A" \
  --ttl=60 \
  --rrdatas="YOUR_STATIC_GLOBAL_IP" \
  --project="dns-project-id"
```
 
*Note: You can also manage this via Terraform (CivicLens pattern):*
```hcl
resource "google_dns_record_set" "app_a_record" {
  project      = "dns-project-id"
  managed_zone = "your-zone"
  name         = "my-app.your-domain.demo.altostrat.com."
  type         = "A"
  ttl          = 60
  rrdatas      = [module.security_waf[0].external_ip_address]
}
```
 
#### B. Google Managed SSL Certificate (`ManagedCertificate`)
Create `managed-cert.yaml` to request a free Google-managed SSL certificate:
 
```yaml
apiVersion: networking.gke.io/v1
kind: ManagedCertificate
metadata:
  name: ai-app-managed-cert
  namespace: ai-workloads
spec:
  domains:
    - "my-app.your-domain.demo.altostrat.com"
```
 
---
 
### Step 2.6: Expose via External Ingress (HTTPS + Static IP + SSL Cert)
 
Create or adapt `05-ingress.yaml` to configure the Google Cloud HTTP(S) Load Balancer:
 
```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: ai-app-ingress
  namespace: ai-workloads
  annotations:
    kubernetes.io/ingress.class: "gce"
    kubernetes.io/ingress.global-static-ip-name: "ai-demo-xxxx-global-ip"
    networking.gke.io/managed-certificates: "ai-app-managed-cert"
    kubernetes.io/ingress.allow-http: "true"
spec:
  rules:
  - host: "my-app.your-domain.demo.altostrat.com"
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
 
### Step 2.7: Apply Manifests via the IAP Bastion

Because the GKE Autopilot cluster is **100% private** (Argolis compliant), deploy your manifests through the secure IAP Bastion:

```bash
# 1. Copy manifests to the Bastion VM via IAP
gcloud compute scp *.yaml ai-demo-xxxx-bastion:~ \
  --zone=europe-west1-b \
  --project=YOUR_PROJECT_ID \
  --tunnel-through-iap

# 2. SSH into the Bastion and apply inside ai-workloads
gcloud compute ssh ai-demo-xxxx-bastion \
  --zone=europe-west1-b \
  --project=YOUR_PROJECT_ID \
  --tunnel-through-iap

# (Inside Bastion):
gcloud container clusters get-credentials ai-demo-xxxx-gke --region europe-west1 --internal-ip
kubectl apply -f 00-namespace.yaml
kubectl apply -f 01-service-account.yaml
kubectl apply -f 02-backend-config.yaml
kubectl apply -f 03-deployment.yaml
kubectl apply -f 04-service.yaml
kubectl apply -f 05-managed-cert.yaml
kubectl apply -f 05-ingress.yaml
# Optional (isolated MCP servers / agent tools in gVisor user-space kernel sandbox):
kubectl apply -f 06-agent-mcp-sandbox-deployment.yaml

kubectl get pods -n ai-workloads -w
```

---

## 3. Option B: Deploy on Cloud Run v2 (Serverless Workspace — Direct VPC Egress + External HTTPS LB / WAF / IAP)

For serverless scale-to-zero workloads with request-based billing (`cpu_idle = true`) in a **dedicated Terraform workspace (*Profile A*)**:

1. In your Serverless workspace (`dev.tfvars`), set `enable_cloudrun = true` (and `enable_gke = false`).
2. **Zero-Trust Exposure with WAF & IAP (recommended for any exposed URL)**: Also enable `enable_waf = true` and set `domain_name` + `admin_email` (and optionally `cloudrun_iap_members`). Terraform automatically provisions:
   - A **Serverless NEG** targeting your Cloud Run service (ingress locked to `INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER`),
   - An **External Managed Backend Service** protected by the **Cloud Armor WAF** policy (OWASP Top 10 + Rate Limiting) with **IAP enabled** and `roles/iap.httpsResourceAccessor` **strictly scoped to this Backend Service**,
   - A **URL Map**, **Target HTTPS Proxy** (Google-managed SSL certificate), and **Global Forwarding Rule** exported via `cloudrun_https_url` and `cloudrun_lb_backend_service_id`.
3. Deploy your container image from the Terraform-managed Artifact Registry (`AR_REPO_URL`):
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
   *(Retrieve the live HTTPS endpoint via `terraform output -raw cloudrun_https_url` and the backend service ID for IAP JWT validation via `terraform output -raw cloudrun_lb_backend_service_id`.)*

---


## 4. Python Application Code Example (`google-genai` SDK)

Workload Identity seamlessly provisions OAuth credentials into the application runtime:

```python
import os
from google import genai
from google.cloud import bigquery, storage

# 1. Vertex AI client initialization using ambient Workload Identity credentials
client = genai.Client(
    vertexai=True,
    project=os.getenv("GCP_PROJECT"),
    location=os.getenv("GCP_REGION", "europe-west1")
)

def ask_gemini(prompt: str) -> str:
    """Invokes Gemini 3.8 Flash on Vertex AI."""
    response = client.models.generate_content(
        model="gemini-3.8-flash",
        contents=prompt
    )
    return response.text

# 2. BigQuery Lakehouse query
def query_lakehouse(sql_query: str):
    bq_client = bigquery.Client(project=os.getenv("GCP_PROJECT"))
    return bq_client.query(sql_query).to_dataframe()

# 3. Retrieve RAG documents from GCS
def get_rag_document(filename: str) -> str:
    storage_client = storage.Client(project=os.getenv("GCP_PROJECT"))
    bucket = storage_client.bucket(os.getenv("RAG_BUCKET").replace("gs://", ""))
    blob = bucket.blob(filename)
    return blob.download_as_text()

if __name__ == "__main__":
    answer = ask_gemini("Explain Workload Identity benefits on GKE in two sentences.")
    print("Gemini response:", answer)
```
