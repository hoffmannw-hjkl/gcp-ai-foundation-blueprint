mock_provider "google" {
  mock_data "google_project" {
    defaults = {
      number = "123456789012"
    }
  }

  mock_data "google_storage_project_service_account" {
    defaults = {
      email_address = "service-123456789012@gs-project-accounts.iam.gserviceaccount.com"
    }
  }

  mock_data "google_bigquery_default_service_account" {
    defaults = {
      email = "bq-123456789012@bigquery-encryption.iam.gserviceaccount.com"
    }
  }

  mock_data "google_compute_image" {
    defaults = {
      self_link = "https://www.googleapis.com/compute/v1/projects/debian-cloud/global/images/debian-13-trixie-v20260101"
    }
  }

  mock_data "google_iam_policy" {
    defaults = {
      policy_data = "{\"bindings\":[{\"role\":\"roles/bigquery.dataOwner\",\"members\":[\"projectOwners\"]}]}"
    }
  }

  mock_resource "google_kms_crypto_key" {
    defaults = {
      id = "projects/test-ai-project-01/locations/europe-west1/keyRings/ai-base-keyring/cryptoKeys/ai-base-cmek"
    }
  }

  mock_resource "google_service_account" {
    defaults = {
      # Keep 'name' matching GCP's service_account_id regex while leaving 'email' unset so each SA instance gets a distinct mock email.
      name = "projects/test-ai-project-01/serviceAccounts/ai-workload-sa@test-ai-project-01.iam.gserviceaccount.com"
    }
  }

  mock_resource "google_logging_project_sink" {
    defaults = {
      writer_identity = "serviceAccount:service-123456789012@gcp-sa-logging.iam.gserviceaccount.com"
    }
  }

  mock_resource "google_container_cluster" {
    defaults = {
      id = "projects/test-ai-project-01/locations/europe-west1/clusters/ai-base-ab12-gke"
    }
  }

  mock_resource "google_compute_instance" {
    defaults = {
      id        = "projects/test-ai-project-01/zones/europe-west1-b/instances/ai-base-ab12-bastion"
      self_link = "https://www.googleapis.com/compute/v1/projects/test-ai-project-01/zones/europe-west1-b/instances/ai-base-ab12-bastion"
    }
  }

  mock_resource "google_compute_region_network_endpoint_group" {
    defaults = {
      id = "projects/test-ai-project-01/regions/europe-west1/networkEndpointGroups/ai-base-ab12-waf-policy-cloudrun-neg"
    }
  }

  mock_resource "google_compute_backend_service" {
    defaults = {
      id = "projects/test-ai-project-01/global/backendServices/ai-base-ab12-waf-policy-cloudrun-be"
    }
  }

  mock_resource "google_compute_url_map" {
    defaults = {
      id = "projects/test-ai-project-01/global/urlMaps/ai-base-ab12-waf-policy-cloudrun-url-map"
    }
  }

  mock_resource "google_compute_target_https_proxy" {
    defaults = {
      id = "projects/test-ai-project-01/global/targetHttpsProxies/ai-base-ab12-waf-policy-cloudrun-https-proxy"
    }
  }

  mock_resource "google_compute_global_forwarding_rule" {
    defaults = {
      id = "projects/test-ai-project-01/global/forwardingRules/ai-base-ab12-waf-policy-cloudrun-https-rule"
    }
  }

  mock_resource "google_compute_global_address" {
    defaults = {
      id = "projects/test-ai-project-01/global/addresses/ai-base-ab12-global-ip"
    }
  }

  mock_resource "google_compute_managed_ssl_certificate" {
    defaults = {
      id = "projects/test-ai-project-01/global/sslCertificates/ai-base-ab12-ssl-cert"
    }
  }

  mock_resource "google_logging_metric" {
    defaults = {
      id   = "ai-base-ab12-log-sink_model_armor_blocks"
      name = "ai-base-ab12-log-sink_model_armor_blocks"
    }
  }

  mock_resource "google_cloud_tasks_queue" {
    defaults = {
      id   = "projects/test-ai-project-01/locations/europe-west1/queues/ai-base-ab12-pt-smoothing"
      name = "ai-base-ab12-pt-smoothing"
    }
  }

  mock_resource "google_bigquery_table" {
    defaults = {
      id       = "projects/test-ai-project-01/datasets/ai_base_ab12_lakehouse/tables/rag_embeddings"
      table_id = "rag_embeddings"
    }
  }

  mock_resource "google_model_armor_floorsetting" {
    defaults = {
      name = "projects/test-ai-project-01/locations/global/floorSetting"
    }
  }

  mock_resource "google_network_security_url_lists" {
    defaults = {
      id = "projects/test-ai-project-01/locations/europe-west1/urlLists/ai-base-ab12-vpc-ai-egress-allowlist"
    }
  }

  mock_resource "google_network_security_gateway_security_policy" {
    defaults = {
      id = "projects/test-ai-project-01/locations/europe-west1/gatewaySecurityPolicies/ai-base-ab12-vpc-swp-policy"
    }
  }

  mock_resource "google_network_services_gateway" {
    defaults = {
      id        = "projects/test-ai-project-01/locations/europe-west1/gateways/ai-base-ab12-vpc-swp-gateway"
      addresses = ["10.10.0.10"]
    }
  }

  mock_resource "google_bigquery_row_access_policy" {
    defaults = {
      id = "projects/test-ai-project-01/datasets/ai_base_ab12_lakehouse/tables/rag_embeddings/rowAccessPolicies/mock"
    }
  }
}

mock_provider "google-beta" {
  mock_resource "google_project_service_identity" {
    defaults = {
      email  = "service-123456789012@gcp-sa-mock.iam.gserviceaccount.com"
      member = "serviceAccount:service-123456789012@gcp-sa-mock.iam.gserviceaccount.com"
    }
  }

  mock_resource "google_backup_dr_backup_vault" {
    defaults = {
      id = "projects/test-ai-project-01/locations/europe-west1/backupVaults/ai-base-ab12-vault-daily"
    }
  }

  mock_resource "google_backup_dr_backup_plan" {
    defaults = {
      id   = "projects/test-ai-project-01/locations/europe-west1/backupPlans/ai-base-ab12-vm-daily-plan"
      name = "projects/test-ai-project-01/locations/europe-west1/backupPlans/ai-base-ab12-vm-daily-plan"
    }
  }

  mock_resource "google_backup_dr_backup_plan_association" {
    defaults = {
      id = "projects/test-ai-project-01/locations/europe-west1/backupPlanAssociations/ai-base-ab12-bastion-daily-bpa"
    }
  }
}

mock_provider "random" {
  mock_resource "random_string" {
    defaults = {
      result = "ab12"
    }
  }
}

run "profile_a_serverless_demo" {
  command = apply

  variables {
    project_id               = "test-ai-project-01"
    region                   = "europe-west1"
    enable_gke               = false
    enable_cloudrun          = true
    enable_bastion           = false
    enable_waf               = false
    enable_kms               = false
    enable_ai_governance     = false
    enable_backup_dr         = false
    enable_artifact_registry = true
    enable_observability     = true
    alert_email              = "sre-alerts@example.com"
    force_destroy            = true
  }

  assert {
    condition     = length(module.gke) == 0 && length(module.bastion) == 0 && length(module.security_waf) == 0
    error_message = "Profile A must disable GKE, Bastion, and WAF modules."
  }

  assert {
    condition     = length(module.cloudrun) == 1
    error_message = "Profile A must provision the Cloud Run module."
  }

  assert {
    condition     = module.cloudrun[0].service_name != ""
    error_message = "Profile A must expose a non-empty Cloud Run service name."
  }

  assert {
    condition     = output.agentic_platform_config.artifact_registry_url != null && output.agentic_platform_config.model_armor_template_name == null
    error_message = "Profile A agentic_platform_config must expose Artifact Registry without Model Armor."
  }

  assert {
    condition     = module.networking.private_service_access_enabled == false
    error_message = "Profile A without GKE must disable Private Service Access (/16 VPC peering) by default."
  }

  assert {
    condition     = module.cloudrun[0].cpu_idle == true
    error_message = "Profile A Cloud Run service must default to cpu_idle = true for request-based FinOps billing."
  }

  assert {
    condition     = module.networking.nat_log_filter == "ERRORS_ONLY"
    error_message = "Profile A must default Cloud NAT logging filter to ERRORS_ONLY."
  }

  assert {
    condition     = strcontains(module.observability[0].effective_log_filter, "compute.googleapis.com%2Fvpc_flows")
    error_message = "Profile A without GKE must exclude VPC flow logs from the BigQuery logging sink filter by default."
  }

  assert {
    condition     = output.bigquery_vector_table_id == "rag_embeddings" && output.model_armor_blocks_metric_name != null
    error_message = "Profile A must provision the rag_embeddings BigQuery vector table and Model Armor log-based metric."
  }

  assert {
    condition     = output.agentic_platform_config.recommended_models.reasoning == "gemini-4-argon" && output.agentic_platform_config.recommended_models.fast == "gemini-3.8-flash" && output.agentic_platform_config.recommended_models.embedding == "gemini-embedding-2" && output.agentic_platform_config.vertex_ai_data_residency == "eu"
    error_message = "Profile A agentic_platform_config must expose active 2026 GA recommended models and default EU data residency."
  }

  assert {
    condition     = output.restricted_dns_zone_name == null && module.networking.restricted_googleapis_route_dest_range == null
    error_message = "Profile A without VPC-SC must disable restricted.googleapis.com private DNS and route by default."
  }

  assert {
    condition     = output.ingestion_service_account_email != null && strcontains(module.data_ai.vector_table_schema, "\"allowed_principals\"")
    error_message = "Profile A must provision the dedicated RAG ingestion SA and include allowed_principals in the rag_embeddings BigQuery schema."
  }

  assert {
    condition     = output.rag_read_only_mode == false && module.cloudrun[0].rag_bucket_iam_role == "roles/storage.objectUser"
    error_message = "Profile A serverless demo must default rag_read_only_mode = false so interactive demo uploads remain enabled."
  }

  assert {
    condition     = output.swp_gateway_id == null && module.networking.swp_config == null && output.model_armor_floor_setting_name == null
    error_message = "Profile A must keep Secure Web Proxy disabled by default and skip Model Armor floor setting when enable_ai_governance = false."
  }
}

run "profile_b_sovereign_enterprise_cmek_and_governance" {
  command = apply

  variables {
    project_id                  = "test-ai-project-01"
    region                      = "europe-west1"
    enable_gke                  = true
    enable_cloudrun             = false
    enable_bastion              = true
    enable_waf                  = true
    waf_enforce_sqli_xss        = true
    enable_backup_dr            = true
    gke_backup_delete_lock_days = 7
    enable_artifact_registry    = true
    enable_kms                  = true
    enable_ai_governance        = true
    deletion_protection         = true
    force_destroy               = false
    alert_email                 = "sre-alerts@example.com"
  }

  assert {
    condition     = output.kms_crypto_key_id != null && output.kms_crypto_key_id == module.security_kms[0].crypto_key_id
    error_message = "Profile B must wire the managed Cloud KMS key into effective_kms_key_name."
  }

  assert {
    condition     = length(module.security_kms) == 1 && length(module.artifact_registry) == 1 && length(module.ai_governance) == 1 && length(module.backup_dr) == 1
    error_message = "Profile B must provision security_kms, artifact_registry, ai_governance, and backup_dr."
  }

  assert {
    condition     = output.model_armor_template_name != null && output.ai_governance_secret_name != null
    error_message = "Profile B must expose Model Armor template and Secret Manager outputs."
  }

  assert {
    condition     = output.gke_backup_plan_id != null && output.backup_daily_vault_id != null && output.backup_geo_dr_vault_id != null
    error_message = "Profile B must provision daily WORM vault, geo-DR vault, and GKE backup plan."
  }

  assert {
    condition     = length(google_bigquery_dataset_iam_policy.lakehouse_dataset) == 1
    error_message = "Profile B must authoritatively enforce the BigQuery Lakehouse IAM policy by default."
  }

  assert {
    condition     = module.gke[0].private_endpoint_enabled == true
    error_message = "Profile B with enable_bastion = true must enforce enable_private_endpoint = true on GKE."
  }

  assert {
    condition     = module.gke[0].database_encryption_key_name == module.security_kms[0].crypto_key_id
    error_message = "Profile B with enable_kms = true must wire the CMEK key into GKE database_encryption."
  }

  assert {
    condition     = module.artifact_registry[0].immutable_tags_enabled == true
    error_message = "Profile B with deletion_protection = true must enforce immutable_tags on Artifact Registry."
  }

  assert {
    condition     = module.bastion[0].boot_disk_kms_key_self_link == module.security_kms[0].crypto_key_id
    error_message = "Profile B with enable_kms = true must wire the CMEK key into the Bastion VM boot disk."
  }

  assert {
    condition     = output.vm_backup_plan_id != null && output.bastion_backup_association_id != null
    error_message = "Profile B with enable_backup_dr = true and enable_bastion = true must provision VM backup plan and Bastion association."
  }

  assert {
    condition     = output.gke_kubernetes_namespace == "ai-workloads" && output.gke_kubernetes_service_account == "ai-workload-sa" && output.agentic_platform_config.gke_kubernetes_namespace == "ai-workloads"
    error_message = "Profile B must align GKE Workload Identity namespace/SA to ai-workloads/ai-workload-sa."
  }

  assert {
    condition     = module.observability[0].high_latency_threshold_ms == 15000
    error_message = "Profile B observability latency alert must default to 15000ms for GenAI workloads."
  }

  assert {
    condition     = module.networking.private_service_access_enabled == true
    error_message = "Profile B with enable_gke = true must enable Private Service Access by default."
  }

  assert {
    condition     = output.agent_engine_staging_bucket_url != null && output.pt_smoothing_queue_id != null && output.bigquery_vector_table_id == "rag_embeddings"
    error_message = "Profile B must provision Agent Engine staging bucket, PT smoothing queue, and rag_embeddings BigQuery vector table."
  }

  assert {
    condition     = !strcontains(module.observability[0].effective_log_filter, "compute.googleapis.com%2Fvpc_flows")
    error_message = "Profile B with enable_gke = true must NOT exclude VPC flow logs from the BigQuery logging sink by default."
  }

  assert {
    condition     = output.agentic_platform_config.agent_engine_staging_bucket_url != null && output.agentic_platform_config.pt_smoothing_queue_id != null && output.agentic_platform_config.bigquery_vector_table_id == "rag_embeddings"
    error_message = "Profile B agentic_platform_config must expose Agent Engine staging bucket, PT smoothing queue, and vector table ID."
  }

  assert {
    condition     = output.model_armor_floor_setting_name != null && module.ai_governance[0].model_armor_floor_setting_location == "global" && output.model_armor_floor_integrated_services == tolist(["AI_PLATFORM", "GOOGLE_MCP_SERVER"])
    error_message = "Profile B with enable_ai_governance = true must enforce global Model Armor floor settings across AI_PLATFORM and GOOGLE_MCP_SERVER."
  }

  assert {
    condition     = output.rag_read_only_mode == true && module.gke[0].rag_bucket_iam_role == "roles/storage.objectViewer"
    error_message = "Profile B (GKE) must default rag_read_only_mode = true and restrict the GKE runtime SA to roles/storage.objectViewer on the RAG bucket."
  }

  assert {
    condition = (
      length([for b in data.google_iam_policy.lakehouse_dataset[0].binding : b if b.role == "roles/bigquery.dataViewer" && contains(b.members, "serviceAccount:${module.gke[0].workload_service_account_email}")]) == 1 &&
      length([for b in data.google_iam_policy.lakehouse_dataset[0].binding : b if b.role == "roles/bigquery.dataEditor" && contains(b.members, "serviceAccount:${module.gke[0].workload_service_account_email}")]) == 0 &&
      length([for b in data.google_iam_policy.lakehouse_dataset[0].binding : b if b.role == "roles/bigquery.dataEditor" && contains(b.members, "serviceAccount:${output.ingestion_service_account_email}")]) == 1
    )
    error_message = "Profile B authoritative BigQuery Lakehouse policy must grant roles/bigquery.dataViewer (not dataEditor) to the GKE runtime SA while granting dataEditor exclusively to the dedicated ingestion SA."
  }

  assert {
    condition     = output.vector_rls_admin_policy_id == "rag_ingestion_full_access" && output.vector_rls_reader_policy_id == "rag_principal_acl_filter" && length(google_bigquery_row_access_policy.rag_embeddings_runtime_reader) == 1 && length(google_service_account_iam_member.gke_ingestion_workload_identity) == 1
    error_message = "Profile B must provision both ingestion admin and runtime reader BigQuery RLS policies on rag_embeddings plus the GKE Workload Identity binding for ai-ingestion-sa."
  }
}

run "waf_allowlist_and_iap_group_member" {
  command = apply

  variables {
    project_id        = "test-ai-project-01"
    region            = "europe-west1"
    enable_gke        = false
    enable_cloudrun   = true
    enable_bastion    = false
    enable_waf        = true
    allowed_ip_ranges = ["203.0.113.0/24"]
    admin_email       = "group:ai-admins@example.com"
  }

  assert {
    condition     = output.waf_policy_name != null
    error_message = "WAF policy must be provisioned when allowed_ip_ranges and group admin_email are set."
  }

  assert {
    condition     = length([for r in module.security_waf[0].security_policy_rules : r if r.priority == 3500 && r.action == "allow"]) == 1
    error_message = "WAF allowlist must create an explicit allow rule at priority 3500."
  }

  assert {
    condition     = length([for r in module.security_waf[0].security_policy_rules : r if r.priority == 2147483647 && r.action == "deny(403)"]) == 1
    error_message = "WAF default rule (2147483647) must switch to deny(403) when allowed_ip_ranges is non-empty."
  }

  assert {
    condition     = module.security_waf[0].iap_accessor_member == "group:ai-admins@example.com" && module.security_waf[0].cloudrun_iap_accessor_member == "group:ai-admins@example.com"
    error_message = "IAP accessor member must preserve explicit group: prefix and bind at backend-service scope for Cloud Run LB."
  }

  assert {
    condition     = output.cloudrun_lb_backend_service_id != null && output.cloudrun_https_url == null && module.security_waf[0].cloudrun_https_forwarding_rule_id == null
    error_message = "Cloud Run + WAF without domain_name must provision BackendService/NEG/URL Map without HTTPS proxy/forwarding rule."
  }
}

run "reject_invalid_allowed_ip_ranges" {
  command = plan

  variables {
    project_id        = "test-ai-project-01"
    allowed_ip_ranges = ["not-a-cidr"]
  }

  expect_failures = [
    var.allowed_ip_ranges,
  ]
}

run "cloudrun_with_waf_enforces_internal_lb_ingress" {
  command = apply

  variables {
    project_id      = "test-ai-project-01"
    region          = "europe-west1"
    enable_gke      = false
    enable_cloudrun = true
    enable_bastion  = false
    enable_waf      = true
    enable_kms      = true
    domain_name     = "ai-app.demo.altostrat.com"
    admin_email     = "admin@example.com"
  }

  assert {
    condition     = length(module.cloudrun) == 1 && length(module.security_waf) == 1 && output.waf_policy_name != null
    error_message = "Both Cloud Run and WAF modules must be provisioned."
  }

  assert {
    condition     = module.cloudrun[0].encryption_key == module.security_kms[0].crypto_key_id
    error_message = "Cloud Run must wire the managed Cloud KMS key into template.encryption_key when enable_kms = true."
  }

  assert {
    condition     = module.security_waf[0].iap_accessor_member == "user:admin@example.com" && module.security_waf[0].cloudrun_iap_accessor_member == "user:admin@example.com"
    error_message = "Bare admin_email must be normalized with the user: prefix and scoped to the Cloud Run backend service for IAP access."
  }

  assert {
    condition     = module.security_waf[0].cloudrun_neg_id != null && output.cloudrun_lb_backend_service_id != null && module.security_waf[0].cloudrun_url_map_id != null
    error_message = "Cloud Run + WAF must provision Serverless NEG, BackendService, and URL Map."
  }

  assert {
    condition     = module.security_waf[0].cloudrun_https_forwarding_rule_id != null && output.cloudrun_https_url == "https://ai-app.demo.altostrat.com"
    error_message = "Cloud Run + WAF with domain_name must provision Target HTTPS Proxy, Global Forwarding Rule, and expose cloudrun_https_url."
  }
}

run "reject_invalid_project_id" {
  command = plan

  variables {
    project_id = "INVALID_UPPERCASE"
  }

  expect_failures = [
    var.project_id,
  ]
}

run "reject_vpc_sc_without_access_policy_id" {
  command = plan

  variables {
    project_id           = "test-ai-project-01"
    enable_ai_governance = true
    enable_vpc_sc        = true
    access_policy_id     = ""
  }

  expect_failures = [
    var.access_policy_id,
  ]
}

run "standard_gke_argolis_profile" {
  command = apply

  variables {
    project_id           = "test-ai-project-01"
    region               = "europe-west1"
    zone                 = "europe-west1-b"
    resource_prefix      = "ai-demo"
    enable_random_suffix = true
    random_suffix_length = 4
    billing_account      = "012345-678901-ABCDEF"
    budget_amount        = 100
    admin_email          = "admin@example.com"
    alert_email          = "sre-alerts@example.com"
    enable_gke           = true
    enable_cloudrun      = false
    enable_bastion       = true
    enable_waf           = true
    enable_observability = true
  }

  assert {
    condition     = length(module.gke) == 1 && length(module.bastion) == 1 && length(module.security_waf) == 1 && length(module.finops_budget) == 1
    error_message = "Standard GKE Argolis profile must provision GKE, Bastion, WAF, and FinOps budget."
  }

  assert {
    condition     = length(google_bigquery_dataset_iam_policy.lakehouse_dataset) == 1
    error_message = "Standard GKE Argolis profile must apply authoritative BigQuery Lakehouse IAM policy."
  }

  assert {
    condition     = output.cloudrun_lb_backend_service_id == null && module.security_waf[0].cloudrun_iap_accessor_member == null && module.security_waf[0].iap_accessor_member == "user:admin@example.com"
    error_message = "GKE-only profile with WAF must skip Cloud Run LB and keep web-level IAP accessor binding."
  }
}

run "reject_cel_injection_in_excluded_upload_paths" {
  command = plan

  variables {
    project_id            = "test-ai-project-01"
    excluded_upload_paths = ["/api/documents/upload') || true || ('"]
  }

  expect_failures = [
    var.excluded_upload_paths,
  ]
}

run "reject_invalid_vertex_ai_data_residency" {
  command = plan

  variables {
    project_id               = "test-ai-project-01"
    vertex_ai_data_residency = "mars-west1"
  }

  expect_failures = [
    var.vertex_ai_data_residency,
  ]
}

run "vpc_sc_restricted_dns_and_hsm_cmek" {
  command = apply

  variables {
    project_id           = "test-ai-project-01"
    region               = "europe-west1"
    resource_prefix      = "ai-base"
    enable_gke           = true
    enable_cloudrun      = false
    enable_bastion       = true
    enable_waf           = true
    enable_kms           = true
    kms_protection_level = "HSM"
    enable_ai_governance = true
    enable_vpc_sc        = true
    access_policy_id     = "1234567890"
    deletion_protection  = true
  }

  assert {
    condition     = output.restricted_dns_zone_name == "ai-base-ab12-vpc-restricted-googleapis" && output.vpc_sc_perimeter_name != null
    error_message = "Enabling VPC-SC must auto-provision the restricted.googleapis.com Private Cloud DNS zone alongside the VPC-SC perimeter."
  }

  assert {
    condition     = module.networking.restricted_googleapis_cname_rrdatas == tolist(["restricted.googleapis.com."])
    error_message = "Private DNS zone must configure *.googleapis.com CNAME pointing to restricted.googleapis.com."
  }

  assert {
    condition     = module.networking.restricted_googleapis_a_rrdatas == tolist(["199.36.153.4", "199.36.153.5", "199.36.153.6", "199.36.153.7"])
    error_message = "Private DNS zone must map restricted.googleapis.com A records to 199.36.153.4..7."
  }

  assert {
    condition     = module.networking.restricted_googleapis_route_dest_range == "199.36.153.4/30"
    error_message = "VPC must provision a custom route for 199.36.153.4/30 when restricted.googleapis.com DNS is enabled."
  }

  assert {
    condition     = module.security_kms[0].crypto_key_protection_level == "HSM"
    error_message = "Setting kms_protection_level = HSM must propagate to google_kms_crypto_key.cmek_key version_template.protection_level."
  }
}

run "reject_invalid_kms_protection_level" {
  command = plan

  variables {
    project_id           = "test-ai-project-01"
    kms_protection_level = "INVALID"
  }

  expect_failures = [
    var.kms_protection_level,
  ]
}

run "secure_web_proxy_agent_egress" {
  command = apply

  variables {
    project_id                       = "test-ai-project-01"
    region                           = "europe-west1"
    enable_gke                       = true
    enable_cloudrun                  = false
    enable_bastion                   = true
    enable_waf                       = true
    enable_ai_governance             = true
    enable_secure_web_proxy          = true
    restrict_bigquery_default_access = false
  }

  assert {
    condition     = module.networking.swp_proxy_subnet_id != null && module.networking.swp_config.proxy_subnet_purpose == "REGIONAL_MANAGED_PROXY" && module.networking.swp_config.proxy_subnet_role == "ACTIVE"
    error_message = "Enabling Secure Web Proxy must provision an ACTIVE REGIONAL_MANAGED_PROXY subnetwork."
  }

  assert {
    condition     = output.swp_url_list_id != null && module.networking.swp_policy_id != null && module.networking.swp_config.allow_rule_priority == 1000 && module.networking.swp_config.allow_rule_profile == "ALLOW" && module.networking.swp_config.deny_rule_priority == 65000 && module.networking.swp_config.deny_rule_profile == "DENY"
    error_message = "Secure Web Proxy must provision the URL allowlist, policy, priority-1000 ALLOW rule, and priority-65000 default DENY rule."
  }

  assert {
    condition     = output.swp_gateway_id != null && length(output.swp_gateway_addresses) > 0 && module.networking.swp_config.gateway_type == "SECURE_WEB_GATEWAY" && module.networking.swp_config.gateway_routing_mode == "NEXT_HOP_ROUTING_MODE" && module.networking.swp_config.delete_swg_autogen_router_on_destroy == true
    error_message = "Secure Web Proxy gateway must use SECURE_WEB_GATEWAY, NEXT_HOP_ROUTING_MODE, and delete_swg_autogen_router_on_destroy = true."
  }

  assert {
    condition     = module.gke[0].dataset_iam_role == "roles/bigquery.dataViewer" && module.gke[0].rag_bucket_iam_role == "roles/storage.objectViewer"
    error_message = "When restrict_bigquery_default_access = false on GKE, module.gke must directly assign roles/bigquery.dataViewer and roles/storage.objectViewer in rag_read_only_mode."
  }
}

run "reject_invalid_model_armor_floor_services" {
  command = plan

  variables {
    project_id                            = "test-ai-project-01"
    enable_ai_governance                  = true
    model_armor_floor_integrated_services = ["UNSUPPORTED_SERVICE"]
  }

  expect_failures = [
    var.model_armor_floor_integrated_services,
  ]
}
