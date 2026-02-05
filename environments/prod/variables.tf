################################################################################
# Required Variables
################################################################################

variable "project_id" {
  description = "The GCP project ID"
  type        = string
}

variable "location" {
  description = "The location/region for Dialogflow CX"
  type        = string
  default     = "us-central1"
}

################################################################################
# Agent Configuration
################################################################################

variable "agent_name" {
  description = "Custom name for the agent"
  type        = string
  default     = ""
}

variable "description" {
  description = "Description of the agent"
  type        = string
  default     = "Production Dialogflow CX Agent"
}

variable "default_language_code" {
  description = "Default language code"
  type        = string
  default     = "en"
}

variable "time_zone" {
  description = "Time zone for the agent"
  type        = string
  default     = "America/New_York"
}

variable "supported_language_codes" {
  description = "Additional supported languages"
  type        = list(string)
  default     = []
}

variable "avatar_uri" {
  description = "URI for agent avatar"
  type        = string
  default     = ""
}

################################################################################
# Metadata
################################################################################

variable "team_name" {
  description = "Team responsible for this agent"
  type        = string
  default     = "platform"
}

variable "cost_center" {
  description = "Cost center for billing"
  type        = string
  default     = ""
}

################################################################################
# Feature Flags
################################################################################

variable "enable_spell_correction" {
  description = "Enable spell correction"
  type        = bool
  default     = true
}

variable "enable_speech_adaptation" {
  description = "Enable speech adaptation"
  type        = bool
  default     = false
}

variable "enable_answer_feedback" {
  description = "Enable answer feedback collection"
  type        = bool
  default     = false
}

variable "enable_consent_based_redaction" {
  description = "Enable GDPR-compliant consent-based redaction"
  type        = bool
  default     = true
}

variable "enable_dtmf" {
  description = "Enable DTMF for telephony"
  type        = bool
  default     = false
}

variable "dtmf_max_digits" {
  description = "Maximum DTMF digits"
  type        = number
  default     = 15
}

variable "dtmf_finish_digit" {
  description = "DTMF finish digit"
  type        = string
  default     = "#"
}

variable "enable_continuous_test" {
  description = "Enable continuous testing"
  type        = bool
  default     = true
}

################################################################################
# Security
################################################################################

variable "security_settings_id" {
  description = "Security settings resource ID (for DLP, data retention policies)"
  type        = string
  default     = null
}

################################################################################
# Audio Export
################################################################################

variable "audio_export_bucket" {
  description = "GCS bucket for audio export (compliance)"
  type        = string
  default     = ""
}

################################################################################
# Text-to-Speech Settings
################################################################################

variable "tts_settings" {
  description = "Text-to-speech configuration"
  type = object({
    synthesize_speech_configs = string
  })
  default = null
}

################################################################################
# Generative AI
################################################################################

variable "gen_app_builder_engine" {
  description = "Vertex AI Agent Builder engine ID"
  type        = string
  default     = ""
}

################################################################################
# Git Integration
################################################################################

variable "github_settings" {
  description = "GitHub integration settings"
  type = object({
    display_name    = string
    repository_uri  = string
    tracking_branch = string
    access_token    = string
    branches        = optional(list(string))
  })
  default = null
}

################################################################################
# Personalization
################################################################################

variable "personalization_settings" {
  description = "Personalization settings"
  type = object({
    default_end_user_metadata = optional(map(string))
  })
  default = null
}

################################################################################
# Webhook Configuration
################################################################################

variable "primary_webhook_uri" {
  description = "Primary webhook URI"
  type        = string
  default     = ""
}

variable "fallback_webhook_uri" {
  description = "Fallback webhook URI for HA"
  type        = string
  default     = ""
}

variable "webhook_timeout" {
  description = "Webhook timeout"
  type        = string
  default     = "10s"
}

variable "webhook_type" {
  description = "Webhook type (STANDARD or FLEXIBLE)"
  type        = string
  default     = "STANDARD"
}

variable "webhook_custom_headers" {
  description = "Custom headers for webhook"
  type        = map(string)
  default     = {}
}

variable "webhook_oauth_config" {
  description = "OAuth config for webhook authentication"
  type = object({
    client_id      = string
    client_secret  = string
    token_endpoint = string
    scopes         = optional(list(string))
  })
  default = null
}

variable "use_service_agent_auth" {
  description = "Use GCP service agent authentication for webhook"
  type        = bool
  default     = false
}

################################################################################
# Service Account
################################################################################

variable "service_account_id" {
  description = "Custom service account ID"
  type        = string
  default     = ""
}

################################################################################
# IAM
################################################################################

variable "dialogflow_admin_members" {
  description = "Members with Dialogflow Admin access (limit in production)"
  type        = list(string)
  default     = []
}

variable "dialogflow_client_members" {
  description = "Members with Dialogflow Client access"
  type        = list(string)
  default     = []
}

variable "dialogflow_reader_members" {
  description = "Members with Dialogflow Reader access"
  type        = list(string)
  default     = []
}

################################################################################
# Versioning
################################################################################

variable "flow_versions" {
  description = "Specific flow versions to deploy in production"
  type = list(object({
    version = string
  }))
  default = []
}

################################################################################
# Testing
################################################################################

variable "test_cases" {
  description = "Production test cases for monitoring"
  type = list(object({
    display_name = string
    tags         = optional(list(string), [])
    notes        = optional(string)
    conversation_turns = optional(list(object({
      user_input = optional(object({
        input = optional(object({
          text = optional(object({
            text = string
          }))
          language_code = optional(string, "en")
        }))
        is_webhook_enabled = optional(bool, true)
      }))
    })))
  }))
  default = []
}

################################################################################
# Monitoring and Alerting
################################################################################

variable "enable_monitoring" {
  description = "Enable monitoring alerts"
  type        = bool
  default     = true
}

variable "notification_channels" {
  description = "Notification channel IDs for alerts"
  type        = list(string)
  default     = []
}

variable "error_threshold" {
  description = "Error rate threshold per minute"
  type        = number
  default     = 10
}

variable "latency_threshold_ms" {
  description = "P99 latency threshold in milliseconds"
  type        = number
  default     = 5000
}

################################################################################
# Audit Logging
################################################################################

variable "audit_log_bucket" {
  description = "GCS bucket for audit logs"
  type        = string
  default     = ""
}

################################################################################
# BigQuery Export
################################################################################

variable "enable_bigquery_export" {
  description = "Enable BigQuery export for analytics"
  type        = bool
  default     = false
}

variable "bigquery_table_expiration_days" {
  description = "BigQuery table expiration in days"
  type        = number
  default     = 365
}
