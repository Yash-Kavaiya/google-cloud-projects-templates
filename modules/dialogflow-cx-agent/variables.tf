################################################################################
# Required Variables
################################################################################

variable "project_id" {
  description = "The GCP project ID where the Dialogflow CX agent will be created"
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]$", var.project_id))
    error_message = "Project ID must be between 6 and 30 characters, start with a letter, and contain only lowercase letters, numbers, and hyphens."
  }
}

variable "location" {
  description = "The location/region for the Dialogflow CX agent. See: https://cloud.google.com/dialogflow/cx/docs/concept/region"
  type        = string

  validation {
    condition = contains([
      "global",
      "us-central1",
      "us-east1",
      "us-west1",
      "europe-west1",
      "europe-west2",
      "europe-west3",
      "asia-northeast1",
      "asia-southeast1",
      "australia-southeast1",
      "northamerica-northeast1",
      "southamerica-east1"
    ], var.location)
    error_message = "Location must be a valid Dialogflow CX region."
  }
}

variable "default_language_code" {
  description = "The default language code for the agent (e.g., 'en' for English)"
  type        = string
  default     = "en"

  validation {
    condition     = can(regex("^[a-z]{2}(-[A-Z]{2})?$", var.default_language_code))
    error_message = "Language code must be in format 'xx' or 'xx-XX' (e.g., 'en' or 'en-US')."
  }
}

################################################################################
# Optional Variables - Basic Configuration
################################################################################

variable "agent_name" {
  description = "Display name of the Dialogflow CX agent. If empty, a name will be generated."
  type        = string
  default     = ""

  validation {
    condition     = var.agent_name == "" || (length(var.agent_name) >= 1 && length(var.agent_name) <= 64)
    error_message = "Agent name must be between 1 and 64 characters if provided."
  }
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod", "test", "uat"], var.environment)
    error_message = "Environment must be one of: dev, staging, prod, test, uat."
  }
}

variable "description" {
  description = "Description of the Dialogflow CX agent"
  type        = string
  default     = "Dialogflow CX Agent managed by Terraform"

  validation {
    condition     = length(var.description) <= 500
    error_message = "Description must be 500 characters or less."
  }
}

variable "time_zone" {
  description = "Time zone for the agent (IANA format, e.g., 'America/New_York')"
  type        = string
  default     = "America/New_York"
}

variable "supported_language_codes" {
  description = "List of additional supported language codes"
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for lang in var.supported_language_codes : can(regex("^[a-z]{2}(-[A-Z]{2})?$", lang))])
    error_message = "All language codes must be in format 'xx' or 'xx-XX'."
  }
}

variable "avatar_uri" {
  description = "URI of the agent's avatar image"
  type        = string
  default     = ""
}

################################################################################
# Optional Variables - Features
################################################################################

variable "enable_stackdriver_logging" {
  description = "Enable Cloud Logging for conversation history"
  type        = bool
  default     = true
}

variable "enable_spell_correction" {
  description = "Enable automatic spell correction for user queries"
  type        = bool
  default     = true
}

variable "enable_speech_adaptation" {
  description = "Enable speech adaptation for improved speech recognition"
  type        = bool
  default     = false
}

variable "enable_answer_feedback" {
  description = "Enable answer feedback collection from users"
  type        = bool
  default     = false
}

variable "security_settings_id" {
  description = "ID of the Security Settings resource for data handling policies"
  type        = string
  default     = null
}

################################################################################
# Optional Variables - Advanced Settings
################################################################################

variable "advanced_settings" {
  description = "Advanced settings for the agent including audio export, DTMF, and logging"
  type = object({
    audio_export_gcs_destination = optional(object({
      uri = string
    }))
    dtmf_settings = optional(object({
      enabled      = bool
      max_digits   = optional(number, 15)
      finish_digit = optional(string, "#")
    }))
    logging_settings = optional(object({
      enable_stackdriver_logging     = optional(bool, true)
      enable_interaction_logging     = optional(bool, true)
      enable_consent_based_redaction = optional(bool, false)
    }))
  })
  default = null
}

variable "git_integration_settings" {
  description = "Git integration settings for version control"
  type = object({
    github_settings = optional(object({
      display_name    = string
      repository_uri  = string
      tracking_branch = string
      access_token    = string
      branches        = optional(list(string))
    }))
  })
  default = null
}

variable "text_to_speech_settings" {
  description = "Text-to-speech settings for voice responses"
  type = object({
    synthesize_speech_configs = string
  })
  default = null
}

variable "gen_app_builder_settings" {
  description = "Generative AI App Builder settings"
  type = object({
    engine = string
  })
  default = null
}

variable "personalization_settings" {
  description = "Personalization settings for end-user experiences"
  type = object({
    default_end_user_metadata = optional(map(string))
  })
  default = null
}

################################################################################
# Optional Variables - IAM
################################################################################

variable "dialogflow_admin_members" {
  description = "List of members to grant Dialogflow Admin role"
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for member in var.dialogflow_admin_members : can(regex("^(user|serviceAccount|group|domain):.+$", member))])
    error_message = "IAM members must be in format 'type:identifier' (e.g., 'user:email@domain.com')."
  }
}

variable "dialogflow_client_members" {
  description = "List of members to grant Dialogflow Client role (for API access)"
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for member in var.dialogflow_client_members : can(regex("^(user|serviceAccount|group|domain):.+$", member))])
    error_message = "IAM members must be in format 'type:identifier'."
  }
}

variable "dialogflow_reader_members" {
  description = "List of members to grant Dialogflow Reader role"
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for member in var.dialogflow_reader_members : can(regex("^(user|serviceAccount|group|domain):.+$", member))])
    error_message = "IAM members must be in format 'type:identifier'."
  }
}

################################################################################
# Optional Variables - Service Account
################################################################################

variable "create_service_account" {
  description = "Whether to create a dedicated service account for the agent"
  type        = bool
  default     = true
}

variable "service_account_id" {
  description = "ID for the service account (if create_service_account is true)"
  type        = string
  default     = ""

  validation {
    condition     = var.service_account_id == "" || can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]$", var.service_account_id))
    error_message = "Service account ID must be between 6 and 30 characters if provided."
  }
}

variable "service_account_roles" {
  description = "List of IAM roles to grant to the service account"
  type        = list(string)
  default = [
    "roles/dialogflow.client",
    "roles/logging.logWriter",
    "roles/monitoring.metricWriter"
  ]
}

################################################################################
# Optional Variables - API Management
################################################################################

variable "enable_apis" {
  description = "Whether to enable required Google Cloud APIs"
  type        = bool
  default     = true
}
