################################################################################
# Production Environment - Dialogflow CX Agent
#
# This configuration deploys a production-ready Dialogflow CX agent with
# full security, monitoring, and enterprise-grade features.
################################################################################

locals {
  environment = "prod"
  project_id  = var.project_id
  location    = var.location

  # Standard labels for production resources
  labels = {
    environment = local.environment
    managed_by  = "terraform"
    project     = local.project_id
    team        = var.team_name
    cost_center = var.cost_center
  }
}

################################################################################
# Dialogflow CX Agent - Production
################################################################################

module "dialogflow_agent" {
  source = "../../modules/dialogflow-cx-agent"

  project_id            = local.project_id
  location              = local.location
  environment           = local.environment
  agent_name            = var.agent_name != "" ? var.agent_name : "${local.project_id}-agent-${local.environment}"
  default_language_code = var.default_language_code
  time_zone             = var.time_zone
  description           = var.description

  # Production avatar
  avatar_uri = var.avatar_uri

  # Production features
  enable_stackdriver_logging = true
  enable_spell_correction    = var.enable_spell_correction
  enable_speech_adaptation   = var.enable_speech_adaptation
  enable_answer_feedback     = var.enable_answer_feedback

  # Multi-language support
  supported_language_codes = var.supported_language_codes

  # Security settings - CRITICAL for production
  security_settings_id = var.security_settings_id

  # Advanced settings for production
  advanced_settings = {
    # Audio export for compliance/audit
    audio_export_gcs_destination = var.audio_export_bucket != "" ? {
      uri = "gs://${var.audio_export_bucket}/dialogflow-audio/"
    } : null

    # DTMF settings for telephony integration
    dtmf_settings = var.enable_dtmf ? {
      enabled      = true
      max_digits   = var.dtmf_max_digits
      finish_digit = var.dtmf_finish_digit
    } : null

    # Logging settings with compliance features
    logging_settings = {
      enable_stackdriver_logging     = true
      enable_interaction_logging     = true
      enable_consent_based_redaction = var.enable_consent_based_redaction
    }
  }

  # Text-to-speech for voice channels
  text_to_speech_settings = var.tts_settings

  # Generative AI settings (if using Agent Builder)
  gen_app_builder_settings = var.gen_app_builder_engine != "" ? {
    engine = var.gen_app_builder_engine
  } : null

  # Git integration for version control
  git_integration_settings = var.github_settings != null ? {
    github_settings = var.github_settings
  } : null

  # Personalization settings
  personalization_settings = var.personalization_settings

  # IAM - Strictly controlled in production
  dialogflow_admin_members  = var.dialogflow_admin_members
  dialogflow_client_members = var.dialogflow_client_members
  dialogflow_reader_members = var.dialogflow_reader_members

  # Dedicated service account for production
  create_service_account = true
  service_account_id     = var.service_account_id
  service_account_roles = [
    "roles/dialogflow.client",
    "roles/logging.logWriter",
    "roles/monitoring.metricWriter",
    "roles/cloudtrace.agent"
  ]

  enable_apis = true
}

################################################################################
# Production Webhooks
################################################################################

module "primary_webhook" {
  source = "../../modules/dialogflow-cx-webhook"
  count  = var.primary_webhook_uri != "" ? 1 : 0

  agent_id     = module.dialogflow_agent.agent_name
  display_name = "Production Backend Webhook"
  timeout      = var.webhook_timeout

  generic_web_service = {
    uri = var.primary_webhook_uri
    request_headers = merge(
      {
        "X-Environment" = "production"
        "X-Agent-ID"    = module.dialogflow_agent.agent_id
      },
      var.webhook_custom_headers
    )
    webhook_type = var.webhook_type

    # OAuth configuration for secure authentication
    oauth_config = var.webhook_oauth_config

    # Service Agent Auth for GCP-to-GCP calls
    service_agent_auth = var.use_service_agent_auth ? {
      service_agent_auth = "SERVICE_AGENT_AUTH"
    } : null
  }

  enable_stackdriver_logging = true
}

# Fallback webhook for high availability
module "fallback_webhook" {
  source = "../../modules/dialogflow-cx-webhook"
  count  = var.fallback_webhook_uri != "" ? 1 : 0

  agent_id     = module.dialogflow_agent.agent_name
  display_name = "Fallback Backend Webhook"
  timeout      = var.webhook_timeout

  generic_web_service = {
    uri = var.fallback_webhook_uri
    request_headers = {
      "X-Environment" = "production"
      "X-Fallback"    = "true"
    }
    webhook_type = var.webhook_type
  }

  enable_stackdriver_logging = true
}

################################################################################
# Production Environment
################################################################################

module "production_environment" {
  source = "../../modules/dialogflow-cx-environment"

  agent_id     = module.dialogflow_agent.agent_name
  display_name = "Production"
  description  = "Production environment - ${var.description}"

  # Deploy specific versions in production
  version_configs = var.flow_versions

  # Production test cases for monitoring
  test_cases = var.test_cases

  enable_continuous_test = var.enable_continuous_test
}

################################################################################
# Monitoring and Alerting
################################################################################

resource "google_monitoring_alert_policy" "dialogflow_errors" {
  count = var.enable_monitoring ? 1 : 0

  project      = local.project_id
  display_name = "Dialogflow CX Agent - Error Rate Alert"
  combiner     = "OR"

  conditions {
    display_name = "Dialogflow API Error Rate"
    condition_threshold {
      filter          = "resource.type=\"consumed_api\" AND resource.labels.service=\"dialogflow.googleapis.com\" AND metric.type=\"serviceruntime.googleapis.com/api/request_count\" AND metric.labels.response_code_class!=\"2xx\""
      duration        = "300s"
      comparison      = "COMPARISON_GT"
      threshold_value = var.error_threshold

      aggregations {
        alignment_period     = "60s"
        per_series_aligner   = "ALIGN_RATE"
        cross_series_reducer = "REDUCE_SUM"
      }
    }
  }

  notification_channels = var.notification_channels

  alert_strategy {
    auto_close = "604800s" # 7 days
  }

  documentation {
    content   = "Dialogflow CX Agent error rate has exceeded ${var.error_threshold} errors per minute."
    mime_type = "text/markdown"
  }
}

resource "google_monitoring_alert_policy" "dialogflow_latency" {
  count = var.enable_monitoring ? 1 : 0

  project      = local.project_id
  display_name = "Dialogflow CX Agent - High Latency Alert"
  combiner     = "OR"

  conditions {
    display_name = "Dialogflow API Latency"
    condition_threshold {
      filter          = "resource.type=\"consumed_api\" AND resource.labels.service=\"dialogflow.googleapis.com\" AND metric.type=\"serviceruntime.googleapis.com/api/request_latencies\""
      duration        = "300s"
      comparison      = "COMPARISON_GT"
      threshold_value = var.latency_threshold_ms

      aggregations {
        alignment_period     = "60s"
        per_series_aligner   = "ALIGN_PERCENTILE_99"
        cross_series_reducer = "REDUCE_MEAN"
      }
    }
  }

  notification_channels = var.notification_channels

  alert_strategy {
    auto_close = "604800s"
  }

  documentation {
    content   = "Dialogflow CX Agent P99 latency has exceeded ${var.latency_threshold_ms}ms."
    mime_type = "text/markdown"
  }
}

################################################################################
# Cloud Logging Sink for Audit Logs
################################################################################

resource "google_logging_project_sink" "dialogflow_audit_sink" {
  count = var.audit_log_bucket != "" ? 1 : 0

  name        = "dialogflow-cx-audit-logs"
  project     = local.project_id
  destination = "storage.googleapis.com/${var.audit_log_bucket}"

  filter = <<-EOT
    resource.type="audited_resource"
    protoPayload.serviceName="dialogflow.googleapis.com"
  EOT

  unique_writer_identity = true
}

resource "google_storage_bucket_iam_member" "audit_sink_writer" {
  count = var.audit_log_bucket != "" ? 1 : 0

  bucket = var.audit_log_bucket
  role   = "roles/storage.objectCreator"
  member = google_logging_project_sink.dialogflow_audit_sink[0].writer_identity
}

################################################################################
# BigQuery Export for Analytics
################################################################################

resource "google_bigquery_dataset" "dialogflow_analytics" {
  count = var.enable_bigquery_export ? 1 : 0

  project    = local.project_id
  dataset_id = "dialogflow_cx_analytics"
  location   = local.location

  default_table_expiration_ms = var.bigquery_table_expiration_days * 24 * 60 * 60 * 1000

  labels = local.labels

  access {
    role          = "OWNER"
    special_group = "projectOwners"
  }

  access {
    role          = "READER"
    special_group = "projectReaders"
  }
}

resource "google_logging_project_sink" "dialogflow_bq_sink" {
  count = var.enable_bigquery_export ? 1 : 0

  name        = "dialogflow-cx-bigquery-sink"
  project     = local.project_id
  destination = "bigquery.googleapis.com/projects/${local.project_id}/datasets/${google_bigquery_dataset.dialogflow_analytics[0].dataset_id}"

  filter = <<-EOT
    resource.type="global"
    logName:"dialogflow"
  EOT

  unique_writer_identity = true

  bigquery_options {
    use_partitioned_tables = true
  }
}

resource "google_bigquery_dataset_iam_member" "bq_sink_writer" {
  count = var.enable_bigquery_export ? 1 : 0

  project    = local.project_id
  dataset_id = google_bigquery_dataset.dialogflow_analytics[0].dataset_id
  role       = "roles/bigquery.dataEditor"
  member     = google_logging_project_sink.dialogflow_bq_sink[0].writer_identity
}
