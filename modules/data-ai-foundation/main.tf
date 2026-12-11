terraform {
  required_version = ">= 1.9.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 6.0.0"
    }
  }
}

# ------------------------------------------------------------------------------
# API Enablement (Vertex AI & BigQuery)
# ------------------------------------------------------------------------------
resource "google_project_service" "aiplatform" {
  project                    = var.project_id
  service                    = "aiplatform.googleapis.com"
  disable_dependent_services = false
  disable_on_destroy         = false
}

resource "google_project_service" "bigquery" {
  project                    = var.project_id
  service                    = "bigquery.googleapis.com"
  disable_dependent_services = false
  disable_on_destroy         = false
}

resource "google_project_service" "dlp" {
  count                      = var.enable_ingestion_sa ? 1 : 0
  project                    = var.project_id
  service                    = "dlp.googleapis.com"
  disable_dependent_services = false
  disable_on_destroy         = false
}

locals {
  use_cmek                            = var.enable_cmek != null ? var.enable_cmek : (var.kms_key_name != "")
  suffix_part                         = var.random_suffix != "" ? "-${var.random_suffix}" : ""
  effective_rag_bucket                = var.rag_bucket_name != "" ? var.rag_bucket_name : "${var.project_id}-rag-docs${local.suffix_part}"
  effective_artifacts_bucket          = var.artifacts_bucket_name != "" ? var.artifacts_bucket_name : "${var.project_id}-ai-artifacts${local.suffix_part}"
  manage_ingestion_dataset_iam_member = var.enable_ingestion_sa && (var.enable_ingestion_dataset_iam != null ? var.enable_ingestion_dataset_iam : !var.restrict_default_access)
}

# ------------------------------------------------------------------------------
# BigQuery Lakehouse & Vector Store Dataset
# ------------------------------------------------------------------------------
resource "google_bigquery_dataset" "ai_dataset" {
  dataset_id                  = var.dataset_id
  friendly_name               = var.dataset_friendly_name
  description                 = var.dataset_description
  location                    = var.region
  project                     = var.project_id
  default_table_expiration_ms = var.default_table_expiration_ms
  delete_contents_on_destroy  = var.delete_contents_on_destroy

  dynamic "default_encryption_configuration" {
    for_each = local.use_cmek ? [1] : []
    content {
      kms_key_name = var.kms_key_name
    }
  }

  labels = var.labels

  depends_on = [google_project_service.bigquery]
}

# ------------------------------------------------------------------------------
# BigQuery Vector Store Table (RAG Chunks & Vertex AI Embeddings)
# ------------------------------------------------------------------------------
resource "google_bigquery_table" "rag_embeddings" {
  count               = var.enable_vector_table ? 1 : 0
  project             = var.project_id
  dataset_id          = google_bigquery_dataset.ai_dataset.dataset_id
  table_id            = var.vector_table_id
  description         = "Partitioned and clustered BigQuery Vector Store for RAG chunks and Vertex AI embeddings (gemini-embedding-2)."
  deletion_protection = !var.delete_contents_on_destroy

  time_partitioning {
    type  = "DAY"
    field = "created_at"
  }

  clustering = ["doc_id"]

  dynamic "encryption_configuration" {
    for_each = local.use_cmek ? [1] : []
    content {
      kms_key_name = var.kms_key_name
    }
  }

  schema = jsonencode([
    {
      name        = "doc_id"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Logical document identifier."
    },
    {
      name        = "chunk_id"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Unique chunk identifier within a document."
    },
    {
      name        = "title"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Human-readable document title."
    },
    {
      name        = "source_uri"
      type        = "STRING"
      mode        = "NULLABLE"
      description = "Origin URI (gs:// bucket object or HTTPS URL)."
    },
    {
      name        = "content"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Text passage indexed for RAG grounding."
    },
    {
      name        = "embedding"
      type        = "FLOAT64"
      mode        = "REPEATED"
      description = "Dense embedding vector produced by Vertex AI (e.g. gemini-embedding-2)."
    },
    {
      name        = "allowed_principals"
      type        = "STRING"
      mode        = "REPEATED"
      description = "Authorized principal emails (or '*' for shared corpus docs) enforced by BigQuery Row-Level Security."
    },
    {
      name        = "created_at"
      type        = "TIMESTAMP"
      mode        = "REQUIRED"
      description = "Ingestion timestamp used for daily table partitioning."
    }
  ])

  labels = var.labels
}

# ------------------------------------------------------------------------------
# Optional Authoritative BigQuery Dataset IAM Policy (Strips projectReaders/projectWriters)
# Uses google_bigquery_dataset_iam_policy (not inline access{}) to avoid perpetual
# Terraform diff loops while authoritatively removing default projectViewer/projectEditor ACLs.
# ------------------------------------------------------------------------------
data "google_iam_policy" "ai_dataset" {
  count = var.restrict_default_access ? 1 : 0

  binding {
    role    = "roles/bigquery.dataOwner"
    members = distinct(concat(["projectOwners"], var.dataset_owner_members))
  }

  dynamic "binding" {
    for_each = (length(var.dataset_editor_members) > 0 || var.enable_ingestion_sa) ? [1] : []
    content {
      role = "roles/bigquery.dataEditor"
      members = distinct(concat(
        var.dataset_editor_members,
        var.enable_ingestion_sa ? ["serviceAccount:${google_service_account.ingestion_sa[0].email}"] : []
      ))
    }
  }

  dynamic "binding" {
    for_each = length(var.dataset_viewer_members) > 0 ? [1] : []
    content {
      role    = "roles/bigquery.dataViewer"
      members = distinct(var.dataset_viewer_members)
    }
  }
}

resource "google_bigquery_dataset_iam_policy" "ai_dataset" {
  count       = var.restrict_default_access ? 1 : 0
  project     = var.project_id
  dataset_id  = google_bigquery_dataset.ai_dataset.dataset_id
  policy_data = data.google_iam_policy.ai_dataset[0].policy_data
}

# ------------------------------------------------------------------------------
# Cloud Storage: RAG Document Store
# ------------------------------------------------------------------------------
resource "google_storage_bucket" "rag_documents" {
  name                        = local.effective_rag_bucket
  project                     = var.project_id
  location                    = var.region
  storage_class               = "STANDARD"
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"
  force_destroy               = var.force_destroy

  dynamic "encryption" {
    for_each = local.use_cmek ? [1] : []
    content {
      default_kms_key_name = var.kms_key_name
    }
  }

  versioning {
    enabled = true
  }

  dynamic "cors" {
    for_each = length(var.cors_allowed_origins) > 0 ? [1] : []
    content {
      origin          = var.cors_allowed_origins
      method          = ["GET", "HEAD", "PUT", "POST"]
      response_header = ["*"]
      max_age_seconds = 3600
    }
  }

  lifecycle_rule {
    action {
      type = "Delete"
    }
    condition {
      num_newer_versions = 3
      with_state         = "ARCHIVED"
    }
  }

  labels = var.labels
}

# ------------------------------------------------------------------------------
# Cloud Storage: Model Artifacts & Evaluation Cache
# ------------------------------------------------------------------------------
resource "google_storage_bucket" "ai_artifacts" {
  name                        = local.effective_artifacts_bucket
  project                     = var.project_id
  location                    = var.region
  storage_class               = "STANDARD"
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"
  force_destroy               = var.force_destroy

  dynamic "encryption" {
    for_each = local.use_cmek ? [1] : []
    content {
      default_kms_key_name = var.kms_key_name
    }
  }

  versioning {
    enabled = true
  }

  lifecycle_rule {
    action {
      type          = "SetStorageClass"
      storage_class = "NEARLINE"
    }
    condition {
      age        = 30
      with_state = "LIVE"
    }
  }

  lifecycle_rule {
    action {
      type          = "SetStorageClass"
      storage_class = "COLDLINE"
    }
    condition {
      age        = 60
      with_state = "LIVE"
    }
  }

  lifecycle_rule {
    action {
      type = "Delete"
    }
    condition {
      age        = 180
      with_state = "LIVE"
    }
  }

  lifecycle_rule {
    action {
      type = "Delete"
    }
    condition {
      num_newer_versions = 3
      with_state         = "ARCHIVED"
    }
  }

  labels = var.labels
}

# ------------------------------------------------------------------------------
# Dedicated RAG Ingestion & DLP Pipeline Service Account (Separated from Inference)
# ------------------------------------------------------------------------------
resource "google_service_account" "ingestion_sa" {
  count        = var.enable_ingestion_sa ? 1 : 0
  account_id   = "${trim(substr(replace(lower(var.dataset_id), "_", "-"), 0, 18), "-")}-ingest-sa"
  display_name = "Dedicated RAG Ingestion & DLP Pipeline SA"
  project      = var.project_id
}

resource "google_storage_bucket_iam_member" "ingestion_rag_bucket_user" {
  count  = var.enable_ingestion_sa ? 1 : 0
  bucket = google_storage_bucket.rag_documents.name
  role   = "roles/storage.objectUser"
  member = "serviceAccount:${google_service_account.ingestion_sa[0].email}"
}

resource "google_bigquery_dataset_iam_member" "ingestion_dataset_editor" {
  count      = local.manage_ingestion_dataset_iam_member ? 1 : 0
  project    = var.project_id
  dataset_id = google_bigquery_dataset.ai_dataset.dataset_id
  role       = "roles/bigquery.dataEditor"
  member     = "serviceAccount:${google_service_account.ingestion_sa[0].email}"
}

resource "google_project_iam_member" "ingestion_bq_job_user" {
  count   = var.enable_ingestion_sa ? 1 : 0
  project = var.project_id
  role    = "roles/bigquery.jobUser"
  member  = "serviceAccount:${google_service_account.ingestion_sa[0].email}"
}

resource "google_project_iam_member" "ingestion_aiplatform_user" {
  count      = var.enable_ingestion_sa ? 1 : 0
  project    = var.project_id
  role       = "roles/aiplatform.user"
  member     = "serviceAccount:${google_service_account.ingestion_sa[0].email}"
  depends_on = [google_project_service.aiplatform]
}

resource "google_project_iam_member" "ingestion_dlp_user" {
  count      = var.enable_ingestion_sa ? 1 : 0
  project    = var.project_id
  role       = "roles/dlp.user"
  member     = "serviceAccount:${google_service_account.ingestion_sa[0].email}"
  depends_on = [google_project_service.dlp]
}

resource "google_project_iam_member" "ingestion_log_writer" {
  count   = var.enable_ingestion_sa ? 1 : 0
  project = var.project_id
  role    = "roles/logging.logWriter"
  member  = "serviceAccount:${google_service_account.ingestion_sa[0].email}"
}

resource "google_service_account_iam_member" "ingestion_wi" {
  count              = var.enable_ingestion_sa && var.enable_gke_ingestion_workload_identity ? 1 : 0
  service_account_id = google_service_account.ingestion_sa[0].name
  role               = "roles/iam.workloadIdentityUser"
  member             = "serviceAccount:${var.project_id}.svc.id.goog[${var.gke_kubernetes_namespace}/${var.gke_ingestion_service_account}]"
}

# ------------------------------------------------------------------------------
# BigQuery Vector Store Row-Level Security (RLS) Access Policies
# ------------------------------------------------------------------------------
resource "google_bigquery_row_access_policy" "rag_embeddings_ingestion_admin" {
  count            = var.enable_vector_table && var.enable_vector_rls && var.enable_ingestion_sa ? 1 : 0
  project          = var.project_id
  dataset_id       = google_bigquery_dataset.ai_dataset.dataset_id
  table_id         = google_bigquery_table.rag_embeddings[0].table_id
  policy_id        = "rag_ingestion_full_access"
  filter_predicate = "TRUE"
  grantees         = distinct(concat(["serviceAccount:${google_service_account.ingestion_sa[0].email}"], var.vector_rls_admin_grantees))
}

resource "google_bigquery_row_access_policy" "rag_embeddings_principal_filter" {
  count            = var.enable_vector_table && var.enable_vector_rls && var.enable_vector_rls_reader_policy ? 1 : 0
  project          = var.project_id
  dataset_id       = google_bigquery_dataset.ai_dataset.dataset_id
  table_id         = google_bigquery_table.rag_embeddings[0].table_id
  policy_id        = "rag_principal_acl_filter"
  filter_predicate = "SESSION_USER() IN UNNEST(allowed_principals) OR '*' IN UNNEST(allowed_principals)"
  grantees         = distinct(var.vector_rls_reader_grantees)
}

