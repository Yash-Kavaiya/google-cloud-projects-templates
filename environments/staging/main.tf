################################################################################
# Staging Environment - Dialogflow CX Agent
#
# This configuration deploys a Dialogflow CX agent for staging/pre-production.
# Features: Production-like setup, integration testing, QA validation
################################################################################

locals {
  environment = "staging"
  project_id  = var.project_id
  location    = var.location
}

################################################################################
# Dialogflow CX Agent
################################################################################

module "dialogflow_agent" {
  source = "../../modules/dialogflow-cx-agent"

  project_id            = local.project_id
  location              = local.location
  environment           = local.environment
  agent_name            = var.agent_name != "" ? var.agent_name : "${local.project_id}-agent-${local.environment}"
  default_language_code = var.default_language_code
  time_zone             = var.time_zone
  description           = "Staging Dialogflow CX Agent for ${local.project_id}"

  # Staging features - mirror production
  enable_stackdriver_logging = true
  enable_spell_correction    = var.enable_spell_correction
  enable_speech_adaptation   = var.enable_speech_adaptation
  enable_answer_feedback     = var.enable_answer_feedback

  # Supported languages
  supported_language_codes = var.supported_language_codes

  # Security settings (if configured)
  security_settings_id = var.security_settings_id

  # Advanced settings for staging
  advanced_settings = var.enable_advanced_settings ? {
    logging_settings = {
      enable_stackdriver_logging     = true
      enable_interaction_logging     = true
      enable_consent_based_redaction = var.enable_consent_based_redaction
    }
    dtmf_settings = var.enable_dtmf ? {
      enabled      = true
      max_digits   = 15
      finish_digit = "#"
    } : null
  } : null

  # IAM - More restricted than dev
  dialogflow_admin_members  = var.dialogflow_admin_members
  dialogflow_client_members = var.dialogflow_client_members
  dialogflow_reader_members = var.dialogflow_reader_members

  # Service account
  create_service_account = true
  service_account_roles = [
    "roles/dialogflow.client",
    "roles/logging.logWriter",
    "roles/monitoring.metricWriter"
  ]

  enable_apis = true
}

################################################################################
# Webhook for Backend Integration Testing
################################################################################

module "staging_webhook" {
  source = "../../modules/dialogflow-cx-webhook"
  count  = var.webhook_uri != "" ? 1 : 0

  agent_id     = module.dialogflow_agent.agent_name
  display_name = "Staging Backend Webhook"
  timeout      = var.webhook_timeout

  generic_web_service = {
    uri = var.webhook_uri
    request_headers = {
      "X-Environment" = "staging"
    }
  }

  enable_stackdriver_logging = true
}

################################################################################
# Staging Environment Configuration
################################################################################

module "staging_environment" {
  source = "../../modules/dialogflow-cx-environment"

  agent_id     = module.dialogflow_agent.agent_name
  display_name = "Staging"
  description  = "Staging environment for QA and integration testing"

  version_configs = var.flow_versions

  # Comprehensive test cases for staging
  test_cases = concat(var.test_cases, [
    {
      display_name = "End-to-End Flow Test"
      tags         = ["e2e", "staging", "regression"]
      notes        = "Complete flow test for staging validation"
      conversation_turns = [
        {
          user_input = {
            input = {
              text = {
                text = "Hello"
              }
              language_code = var.default_language_code
            }
            is_webhook_enabled = true
          }
        }
      ]
    }
  ])

  enable_continuous_test = var.enable_continuous_test
}
