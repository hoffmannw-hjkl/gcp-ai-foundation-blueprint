terraform {
  required_version = ">= 1.9.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 6.0.0"
    }
  }
}

locals {
  use_cmek             = var.enable_cmek != null ? var.enable_cmek : (var.kms_key_name != "")
  effective_dataset_id = var.create_log_dataset ? try(google_bigquery_dataset.logs[0].dataset_id, "") : var.existing_bigquery_dataset_id
  effective_log_filter = var.exclude_vpc_flow_logs ? "${var.log_filter} AND NOT (logName:\"compute.googleapis.com%2Fvpc_flows\")" : var.log_filter

  base_widgets = [
    {
      title = "GKE / Pods - CPU Utilization (mcores)"
      xyChart = {
        dataSets = [
          {
            timeSeriesQuery = {
              timeSeriesFilter = {
                filter      = "metric.type=\"kubernetes.io/container/cpu/core_usage_time\" resource.type=\"k8s_container\" project=\"${var.project_id}\""
                aggregation = { alignmentPeriod = "60s", perSeriesAligner = "ALIGN_RATE" }
              }
            }
            plotType       = "LINE"
            legendTemplate = "$${resource.label.pod_name}"
          }
        ]
        timeshiftDuration = "0s"
        yAxis             = { label = "CPU Cores", scale = "LINEAR" }
      }
    },
    {
      title = "GKE / Pods - Memory Usage (Bytes)"
      xyChart = {
        dataSets = [
          {
            timeSeriesQuery = {
              timeSeriesFilter = {
                filter      = "metric.type=\"kubernetes.io/container/memory/used_bytes\" resource.type=\"k8s_container\" project=\"${var.project_id}\""
                aggregation = { alignmentPeriod = "60s", perSeriesAligner = "ALIGN_MEAN" }
              }
            }
            plotType       = "LINE"
            legendTemplate = "$${resource.label.pod_name}"
          }
        ]
        timeshiftDuration = "0s"
        yAxis             = { label = "Memory (Bytes)", scale = "LINEAR" }
      }
    },
    {
      title = "Ingress & WAF - Request Count (req/s by response class)"
      xyChart = {
        dataSets = [
          {
            timeSeriesQuery = {
              timeSeriesFilter = {
                filter      = "metric.type=\"loadbalancing.googleapis.com/https/request_count\" resource.type=\"https_lb_rule\" project=\"${var.project_id}\""
                aggregation = { alignmentPeriod = "60s", perSeriesAligner = "ALIGN_RATE" }
              }
            }
            plotType       = "STACKED_BAR"
            legendTemplate = "HTTP $${metric.label.response_code_class}"
          }
        ]
        timeshiftDuration = "0s"
        yAxis             = { label = "Requests / sec", scale = "LINEAR" }
      }
    },
    {
      title = "Ingress - Backend Latencies P95 (ms)"
      xyChart = {
        dataSets = [
          {
            timeSeriesQuery = {
              timeSeriesFilter = {
                filter      = "metric.type=\"loadbalancing.googleapis.com/https/backend_latencies\" resource.type=\"https_lb_rule\" project=\"${var.project_id}\""
                aggregation = { alignmentPeriod = "60s", perSeriesAligner = "ALIGN_PERCENTILE_95" }
              }
            }
            plotType       = "LINE"
            legendTemplate = "Latency P95 (ms)"
          }
        ]
        timeshiftDuration = "0s"
        yAxis             = { label = "Latency (ms)", scale = "LINEAR" }
      }
    },
    {
      title = "Cloud Storage RAG Documents - Total Bytes"
      xyChart = {
        dataSets = [
          {
            timeSeriesQuery = {
              timeSeriesFilter = {
                filter      = "metric.type=\"storage.googleapis.com/storage/total_bytes\" resource.type=\"gcs_bucket\" project=\"${var.project_id}\""
                aggregation = { alignmentPeriod = "300s", perSeriesAligner = "ALIGN_MEAN" }
              }
            }
            plotType       = "LINE"
            legendTemplate = "$${resource.label.bucket_name}"
          }
        ]
        timeshiftDuration = "0s"
        yAxis             = { label = "Total Bytes", scale = "LINEAR" }
      }
    },
    {
      title = "Cloud Run - Invocations (req/s)"
      xyChart = {
        dataSets = [
          {
            timeSeriesQuery = {
              timeSeriesFilter = {
                filter      = "metric.type=\"run.googleapis.com/request_count\" resource.type=\"cloud_run_revision\" project=\"${var.project_id}\""
                aggregation = { alignmentPeriod = "60s", perSeriesAligner = "ALIGN_RATE" }
              }
            }
            plotType       = "LINE"
            legendTemplate = "Invocations $${resource.label.service_name}"
          }
        ]
        timeshiftDuration = "0s"
        yAxis             = { label = "Invocations / sec", scale = "LINEAR" }
      }
    },
    {
      title = "Cloud Run - Container CPU Utilization (P95)"
      xyChart = {
        dataSets = [
          {
            timeSeriesQuery = {
              timeSeriesFilter = {
                filter      = "metric.type=\"run.googleapis.com/container/cpu/utilizations\" resource.type=\"cloud_run_revision\" project=\"${var.project_id}\""
                aggregation = { alignmentPeriod = "60s", perSeriesAligner = "ALIGN_PERCENTILE_95" }
              }
            }
            plotType       = "LINE"
            legendTemplate = "CPU P95 $${resource.label.service_name}"
          }
        ]
        timeshiftDuration = "0s"
        yAxis             = { label = "CPU Utilization", scale = "LINEAR" }
      }
    }
  ]

  genai_widgets = [
    {
      title = "Vertex AI - Model Invocations (req/s & HTTP 429)"
      xyChart = {
        dataSets = [
          {
            timeSeriesQuery = {
              timeSeriesFilter = {
                filter      = "metric.type=\"aiplatform.googleapis.com/publisher/online_serving/model_invocation_count\" resource.type=\"aiplatform.googleapis.com/PublisherModel\" project=\"${var.project_id}\""
                aggregation = { alignmentPeriod = "60s", perSeriesAligner = "ALIGN_RATE" }
              }
            }
            plotType       = "STACKED_BAR"
            legendTemplate = "$${resource.label.model_user_id} ($${metric.label.response_code})"
          }
        ]
        timeshiftDuration = "0s"
        yAxis             = { label = "Invocations / sec", scale = "LINEAR" }
      }
    },
    {
      title = "Vertex AI - Token Consumption (Input / Output)"
      xyChart = {
        dataSets = [
          {
            timeSeriesQuery = {
              timeSeriesFilter = {
                filter      = "metric.type=\"aiplatform.googleapis.com/publisher/online_serving/token_count\" resource.type=\"aiplatform.googleapis.com/PublisherModel\" project=\"${var.project_id}\""
                aggregation = { alignmentPeriod = "60s", perSeriesAligner = "ALIGN_RATE" }
              }
            }
            plotType       = "STACKED_AREA"
            legendTemplate = "$${resource.label.model_user_id} ($${metric.label.type})"
          }
        ]
        timeshiftDuration = "0s"
        yAxis             = { label = "Tokens / sec", scale = "LINEAR" }
      }
    },
    {
      title = "Vertex AI - Model Serving Latencies P95 (ms)"
      xyChart = {
        dataSets = [
          {
            timeSeriesQuery = {
              timeSeriesFilter = {
                filter      = "metric.type=\"aiplatform.googleapis.com/publisher/online_serving/latencies\" resource.type=\"aiplatform.googleapis.com/PublisherModel\" project=\"${var.project_id}\""
                aggregation = { alignmentPeriod = "60s", perSeriesAligner = "ALIGN_PERCENTILE_95" }
              }
            }
            plotType       = "LINE"
            legendTemplate = "$${resource.label.model_user_id} P95"
          }
        ]
        timeshiftDuration = "0s"
        yAxis             = { label = "Latency (ms)", scale = "LINEAR" }
      }
    },
    {
      title = "Model Armor - Blocked Prompts & Responses (MATCH_FOUND)"
      xyChart = {
        dataSets = [
          {
            timeSeriesQuery = {
              timeSeriesFilter = {
                filter      = "metric.type=\"logging.googleapis.com/user/${try(google_logging_metric.model_armor_blocks[0].name, "${var.sink_name}_model_armor_blocks")}\" project=\"${var.project_id}\""
                aggregation = { alignmentPeriod = "300s", perSeriesAligner = "ALIGN_SUM" }
              }
            }
            plotType       = "STACKED_BAR"
            legendTemplate = "Blocked Events (5m)"
          }
        ]
        timeshiftDuration = "0s"
        yAxis             = { label = "Blocked Count", scale = "LINEAR" }
      }
    }
  ]
}

# ------------------------------------------------------------------------------
# BigQuery Dataset for Centralized Operational Logs
# ------------------------------------------------------------------------------
resource "google_bigquery_dataset" "logs" {
  count                       = var.enable_log_sink && var.create_log_dataset ? 1 : 0
  dataset_id                  = var.log_dataset_name
  friendly_name               = "AI Foundation Logs"
  description                 = "Centralized BigQuery sink dataset for application, container, and infrastructure logs"
  location                    = var.region
  project                     = var.project_id
  default_table_expiration_ms = 7776000000 # 90 days log retention
  delete_contents_on_destroy  = var.force_destroy

  dynamic "default_encryption_configuration" {
    for_each = local.use_cmek ? [1] : []
    content {
      kms_key_name = var.kms_key_name
    }
  }

  labels = {
    tier = "observability"
  }
}

# ------------------------------------------------------------------------------
# Cloud Logging Sink to BigQuery (Hardened Schema Drift Protection)
# ------------------------------------------------------------------------------
resource "google_logging_project_sink" "bq_sink" {
  count       = var.enable_log_sink ? 1 : 0
  name        = var.sink_name
  project     = var.project_id
  destination = "bigquery.googleapis.com/projects/${var.project_id}/datasets/${local.effective_dataset_id}"
  filter      = local.effective_log_filter

  unique_writer_identity = true

  bigquery_options {
    use_partitioned_tables = true
  }
}

# Authoritative IAM policy on newly created log dataset: strips default projectReaders/projectWriters
# while preserving projectOwners and granting dataEditor solely to the logging sink writer.
data "google_iam_policy" "logs_dataset" {
  count = var.enable_log_sink && var.create_log_dataset && var.restrict_default_access ? 1 : 0

  binding {
    role    = "roles/bigquery.dataOwner"
    members = distinct(concat(["projectOwners"], var.dataset_owner_members))
  }

  binding {
    role    = "roles/bigquery.dataEditor"
    members = [google_logging_project_sink.bq_sink[0].writer_identity]
  }

  dynamic "binding" {
    for_each = length(var.dataset_viewer_members) > 0 ? [1] : []
    content {
      role    = "roles/bigquery.dataViewer"
      members = distinct(var.dataset_viewer_members)
    }
  }
}

resource "google_bigquery_dataset_iam_policy" "logs_dataset" {
  count       = var.enable_log_sink && var.create_log_dataset && var.restrict_default_access ? 1 : 0
  project     = var.project_id
  dataset_id  = local.effective_dataset_id
  policy_data = data.google_iam_policy.logs_dataset[0].policy_data
}

# Additive fallback when targeting an existing dataset or when restrict_default_access = false
resource "google_bigquery_dataset_iam_member" "sink_writer" {
  count      = var.enable_log_sink && ((var.create_log_dataset && !var.restrict_default_access) || (!var.create_log_dataset && var.existing_bigquery_dataset_id != "")) ? 1 : 0
  project    = var.project_id
  dataset_id = local.effective_dataset_id
  role       = "roles/bigquery.dataEditor"
  member     = google_logging_project_sink.bq_sink[0].writer_identity
}


# ------------------------------------------------------------------------------
# Cloud Monitoring: Notification Channel & Alert Policy
# ------------------------------------------------------------------------------
resource "google_monitoring_notification_channel" "email" {
  count        = var.alert_email_address != "" ? 1 : 0
  project      = var.project_id
  display_name = "AI Foundation Alert Email"
  type         = "email"
  labels = {
    email_address = var.alert_email_address
  }
}

resource "google_monitoring_alert_policy" "high_error_rate" {
  count        = var.alert_email_address != "" ? 1 : 0
  project      = var.project_id
  display_name = "AI Foundation - High Error Rate Alert"
  combiner     = "OR"

  conditions {
    display_name = "HTTP 5xx error rate > 5% over 5m"
    condition_threshold {
      filter             = "metric.type=\"loadbalancing.googleapis.com/https/request_count\" resource.type=\"https_lb_rule\" metric.label.response_code_class=\"500\""
      denominator_filter = "metric.type=\"loadbalancing.googleapis.com/https/request_count\" resource.type=\"https_lb_rule\""
      duration           = "300s"
      comparison         = "COMPARISON_GT"
      threshold_value    = 0.05
      trigger {
        count = 1
      }
      aggregations {
        alignment_period     = "60s"
        per_series_aligner   = "ALIGN_RATE"
        cross_series_reducer = "REDUCE_SUM"
      }
      denominator_aggregations {
        alignment_period     = "60s"
        per_series_aligner   = "ALIGN_RATE"
        cross_series_reducer = "REDUCE_SUM"
      }
    }
  }

  notification_channels = [google_monitoring_notification_channel.email[0].id]
}

resource "google_monitoring_alert_policy" "high_latency" {
  count        = var.alert_email_address != "" ? 1 : 0
  project      = var.project_id
  display_name = "AI Foundation - High P95 Latency Alert (>${var.high_latency_threshold_ms}ms)"
  combiner     = "OR"

  conditions {
    display_name = "P95 Backend Latency > ${var.high_latency_threshold_ms}ms over 5m"
    condition_threshold {
      filter          = "metric.type=\"loadbalancing.googleapis.com/https/backend_latencies\" resource.type=\"https_lb_rule\""
      duration        = "300s"
      comparison      = "COMPARISON_GT"
      threshold_value = var.high_latency_threshold_ms
      trigger {
        count = 1
      }
      aggregations {
        alignment_period   = "60s"
        per_series_aligner = "ALIGN_PERCENTILE_95"
      }
    }
  }

  notification_channels = [google_monitoring_notification_channel.email[0].id]
}

resource "google_monitoring_alert_policy" "cloudrun_high_error_rate" {
  count        = var.alert_email_address != "" && var.enable_cloudrun_alerts ? 1 : 0
  project      = var.project_id
  display_name = "AI Foundation - Cloud Run High 5xx Error Rate Alert"
  combiner     = "OR"

  conditions {
    display_name = "Cloud Run HTTP 5xx error rate > 5% over 5m"
    condition_threshold {
      filter             = "metric.type=\"run.googleapis.com/request_count\" resource.type=\"cloud_run_revision\" metric.label.response_code_class=\"5xx\""
      denominator_filter = "metric.type=\"run.googleapis.com/request_count\" resource.type=\"cloud_run_revision\""
      duration           = "300s"
      comparison         = "COMPARISON_GT"
      threshold_value    = 0.05
      trigger {
        count = 1
      }
      aggregations {
        alignment_period     = "60s"
        per_series_aligner   = "ALIGN_RATE"
        cross_series_reducer = "REDUCE_SUM"
      }
      denominator_aggregations {
        alignment_period     = "60s"
        per_series_aligner   = "ALIGN_RATE"
        cross_series_reducer = "REDUCE_SUM"
      }
    }
  }

  notification_channels = [google_monitoring_notification_channel.email[0].id]
}

# ------------------------------------------------------------------------------
# GenAI SecOps: Model Armor Log-Based Metric & Spike Alert Policy
# ------------------------------------------------------------------------------
resource "google_logging_metric" "model_armor_blocks" {
  count       = var.enable_genai_observability ? 1 : 0
  project     = var.project_id
  name        = "${var.sink_name}_model_armor_blocks"
  description = "Counts prompts and model responses blocked by Model Armor guardrails (MATCH_FOUND)."
  filter      = "protoPayload.serviceName=\"modelarmor.googleapis.com\" AND (protoPayload.response.sanitizationResult.filterMatchState=\"MATCH_FOUND\" OR jsonPayload.filterMatchState=\"MATCH_FOUND\")"

  metric_descriptor {
    metric_kind = "DELTA"
    value_type  = "INT64"
    unit        = "1"
  }
}

resource "google_monitoring_alert_policy" "model_armor_blocks" {
  count        = var.alert_email_address != "" && var.enable_genai_observability ? 1 : 0
  project      = var.project_id
  display_name = "AI Foundation - Model Armor Blocked Prompts Spike (>${var.model_armor_alert_threshold}/5m)"
  combiner     = "OR"

  conditions {
    display_name = "Model Armor blocked prompts/responses > ${var.model_armor_alert_threshold} over 5m"
    condition_threshold {
      filter          = "metric.type=\"logging.googleapis.com/user/${google_logging_metric.model_armor_blocks[0].name}\""
      duration        = "0s"
      comparison      = "COMPARISON_GT"
      threshold_value = var.model_armor_alert_threshold
      trigger {
        count = 1
      }
      aggregations {
        alignment_period     = "300s"
        per_series_aligner   = "ALIGN_SUM"
        cross_series_reducer = "REDUCE_SUM"
      }
    }
  }

  notification_channels = [google_monitoring_notification_channel.email[0].id]
}

# ------------------------------------------------------------------------------
# Unified Cloud Monitoring Dashboard
# ------------------------------------------------------------------------------
resource "google_monitoring_dashboard" "ai_dashboard" {
  count   = var.enable_dashboard ? 1 : 0
  project = var.project_id
  dashboard_json = jsonencode({
    displayName = var.dashboard_display_name
    gridLayout = {
      columns = "2"
      widgets = concat(local.base_widgets, var.enable_genai_observability ? local.genai_widgets : [])
    }
  })
}
