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
  default     = true
}

variable "enable_advanced_settings" {
  description = "Enable advanced settings"
  type        = bool
  default     = true
}

variable "enable_consent_based_redaction" {
  description = "Enable consent-based redaction for GDPR compliance"
  type        = bool
  default     = false
}

variable "enable_dtmf" {
  description = "Enable DTMF for telephony"
  type        = bool
  default     = false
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
  description = "Security settings resource ID"
  type        = string
  default     = null
}

################################################################################
# Webhook Configuration
################################################################################

variable "webhook_uri" {
  description = "URI for the staging webhook"
  type        = string
  default     = ""
}

variable "webhook_timeout" {
  description = "Webhook timeout"
  type        = string
  default     = "10s"
}

################################################################################
# IAM
################################################################################

variable "dialogflow_admin_members" {
  description = "Members with Dialogflow Admin access"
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
  description = "Flow versions to deploy"
  type = list(object({
    version = string
  }))
  default = []
}

################################################################################
# Testing
################################################################################

variable "test_cases" {
  description = "Additional test cases"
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
