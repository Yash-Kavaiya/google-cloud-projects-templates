################################################################################
# Dialogflow CX Agent Module
#
# This module creates a production-ready Dialogflow CX Agent with all
# necessary configurations for enterprise deployments.
################################################################################

locals {
  agent_name = var.agent_name != "" ? var.agent_name : "${var.project_id}-cx-agent-${var.environment}"

  # Merge default and custom speech settings
  speech_to_text_settings = var.enable_speech_adaptation ? {
    enable_speech_adaptation = true
  } : null

  # Common labels
  default_labels = {
    managed_by  = "terraform"
    environment = var.environment
    project     = var.project_id
  }
}

################################################################################
# Dialogflow CX Agent
################################################################################

resource "google_dialogflow_cx_agent" "agent" {
  project      = var.project_id
  location     = var.location
  display_name = local.agent_name

  # Required: Default language for the agent
  default_language_code = var.default_language_code

  # Supported languages (in addition to default)
  supported_language_codes = var.supported_language_codes

  # Time zone for the agent (affects time-based features)
  time_zone = var.time_zone

  # Description for documentation purposes
  description = var.description

  # Avatar URI for visual representation in UI
  avatar_uri = var.avatar_uri

  # Enable/disable stackdriver logging for conversation history
  enable_stackdriver_logging = var.enable_stackdriver_logging

  # Enable/disable spell correction
  enable_spell_correction = var.enable_spell_correction

  # Security settings reference (for DLP, data retention, etc.)
  security_settings = var.security_settings_id

  # Speech-to-text settings for voice interactions
  dynamic "speech_to_text_settings" {
    for_each = local.speech_to_text_settings != null ? [1] : []
    content {
      enable_speech_adaptation = local.speech_to_text_settings.enable_speech_adaptation
    }
  }

  # Advanced speech settings for enhanced voice features
  dynamic "advanced_settings" {
    for_each = var.advanced_settings != null ? [var.advanced_settings] : []
    content {
      dynamic "audio_export_gcs_destination" {
        for_each = advanced_settings.value.audio_export_gcs_destination != null ? [advanced_settings.value.audio_export_gcs_destination] : []
        content {
          uri = audio_export_gcs_destination.value.uri
        }
      }

      dynamic "dtmf_settings" {
        for_each = advanced_settings.value.dtmf_settings != null ? [advanced_settings.value.dtmf_settings] : []
        content {
          enabled      = dtmf_settings.value.enabled
          max_digits   = dtmf_settings.value.max_digits
          finish_digit = dtmf_settings.value.finish_digit
        }
      }

      dynamic "logging_settings" {
        for_each = advanced_settings.value.logging_settings != null ? [advanced_settings.value.logging_settings] : []
        content {
          enable_stackdriver_logging       = logging_settings.value.enable_stackdriver_logging
          enable_interaction_logging       = logging_settings.value.enable_interaction_logging
          enable_consent_based_redaction   = logging_settings.value.enable_consent_based_redaction
        }
      }
    }
  }

  # Git integration settings for version control
  dynamic "git_integration_settings" {
    for_each = var.git_integration_settings != null ? [var.git_integration_settings] : []
    content {
      dynamic "github_settings" {
        for_each = git_integration_settings.value.github_settings != null ? [git_integration_settings.value.github_settings] : []
        content {
          display_name  = github_settings.value.display_name
          repository_uri = github_settings.value.repository_uri
          tracking_branch = github_settings.value.tracking_branch
          access_token   = github_settings.value.access_token
          branches       = github_settings.value.branches
        }
      }
    }
  }

  # Text-to-speech settings
  dynamic "text_to_speech_settings" {
    for_each = var.text_to_speech_settings != null ? [var.text_to_speech_settings] : []
    content {
      synthesize_speech_configs = text_to_speech_settings.value.synthesize_speech_configs
    }
  }

  # Generative AI settings (for LLM-powered features)
  dynamic "gen_app_builder_settings" {
    for_each = var.gen_app_builder_settings != null ? [var.gen_app_builder_settings] : []
    content {
      engine = gen_app_builder_settings.value.engine
    }
  }

  # Answer feedback settings
  dynamic "answer_feedback_settings" {
    for_each = var.enable_answer_feedback ? [1] : []
    content {
      enable_answer_feedback = true
    }
  }

  # Personalization settings
  dynamic "personalization_settings" {
    for_each = var.personalization_settings != null ? [var.personalization_settings] : []
    content {
      default_end_user_metadata = personalization_settings.value.default_end_user_metadata
    }
  }

  lifecycle {
    # Prevent accidental deletion of production agents
    prevent_destroy = false  # Set to true in production

    ignore_changes = [
      # Ignore changes to start_flow as it's managed separately
    ]
  }
}

################################################################################
# IAM Bindings for the Agent
################################################################################

resource "google_project_iam_member" "dialogflow_api_admin" {
  for_each = toset(var.dialogflow_admin_members)

  project = var.project_id
  role    = "roles/dialogflow.admin"
  member  = each.value
}

resource "google_project_iam_member" "dialogflow_api_client" {
  for_each = toset(var.dialogflow_client_members)

  project = var.project_id
  role    = "roles/dialogflow.client"
  member  = each.value
}

resource "google_project_iam_member" "dialogflow_api_reader" {
  for_each = toset(var.dialogflow_reader_members)

  project = var.project_id
  role    = "roles/dialogflow.reader"
  member  = each.value
}

################################################################################
# Service Account for Dialogflow CX Agent
################################################################################

resource "google_service_account" "dialogflow_sa" {
  count = var.create_service_account ? 1 : 0

  project      = var.project_id
  account_id   = var.service_account_id != "" ? var.service_account_id : "dialogflow-cx-${var.environment}"
  display_name = "Dialogflow CX Agent Service Account - ${var.environment}"
  description  = "Service account for Dialogflow CX Agent operations"
}

resource "google_project_iam_member" "dialogflow_sa_roles" {
  for_each = var.create_service_account ? toset(var.service_account_roles) : toset([])

  project = var.project_id
  role    = each.value
  member  = "serviceAccount:${google_service_account.dialogflow_sa[0].email}"
}

################################################################################
# Enable Required APIs
################################################################################

resource "google_project_service" "dialogflow_api" {
  count = var.enable_apis ? 1 : 0

  project = var.project_id
  service = "dialogflow.googleapis.com"

  disable_dependent_services = false
  disable_on_destroy         = false
}

resource "google_project_service" "speech_api" {
  count = var.enable_apis && var.enable_speech_adaptation ? 1 : 0

  project = var.project_id
  service = "speech.googleapis.com"

  disable_dependent_services = false
  disable_on_destroy         = false
}

resource "google_project_service" "texttospeech_api" {
  count = var.enable_apis && var.text_to_speech_settings != null ? 1 : 0

  project = var.project_id
  service = "texttospeech.googleapis.com"

  disable_dependent_services = false
  disable_on_destroy         = false
}
