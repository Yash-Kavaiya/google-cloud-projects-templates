################################################################################
# Required Variables
################################################################################

variable "agent_id" {
  description = "The agent ID to create the flow for (format: projects/<project>/locations/<location>/agents/<agent>)"
  type        = string
}

variable "display_name" {
  description = "Display name of the flow"
  type        = string

  validation {
    condition     = length(var.display_name) >= 1 && length(var.display_name) <= 64
    error_message = "Display name must be between 1 and 64 characters."
  }
}

################################################################################
# Optional Variables
################################################################################

variable "description" {
  description = "Description of the flow"
  type        = string
  default     = ""
}

variable "language_code" {
  description = "Language code for this flow (defaults to agent's default language)"
  type        = string
  default     = null
}

variable "nlu_settings" {
  description = "NLU settings for intent classification"
  type = object({
    model_type               = optional(string, "MODEL_TYPE_STANDARD")
    classification_threshold = optional(number, 0.3)
    model_training_mode      = optional(string, "MODEL_TRAINING_MODE_AUTOMATIC")
  })
  default = null
}

variable "event_handlers" {
  description = "Event handlers for the flow"
  type = list(object({
    event = string
    trigger_fulfillment = optional(object({
      return_partial_responses = optional(bool, false)
      tag                      = optional(string)
      messages = optional(list(object({
        channel = optional(string)
        text = optional(object({
          text = list(string)
        }))
        conversation_success = optional(object({
          metadata = optional(string)
        }))
        live_agent_handoff = optional(object({
          metadata = optional(string)
        }))
        play_audio = optional(object({
          audio_uri = string
        }))
        telephony_transfer_call = optional(object({
          phone_number = string
        }))
      })))
      conditional_cases = optional(list(object({
        cases = string
      })))
      set_parameter_actions = optional(list(object({
        parameter = string
        value     = string
      })))
    }))
    target_page = optional(string)
    target_flow = optional(string)
  }))
  default = []
}

variable "transition_route_groups" {
  description = "List of transition route group IDs to attach to this flow"
  type        = list(string)
  default     = []
}

variable "transition_routes" {
  description = "Transition routes for the flow"
  type = list(object({
    condition   = optional(string)
    intent      = optional(string)
    target_page = optional(string)
    target_flow = optional(string)
    trigger_fulfillment = optional(object({
      return_partial_responses = optional(bool, false)
      tag                      = optional(string)
      messages = optional(list(object({
        channel = optional(string)
        text = optional(object({
          text = list(string)
        }))
      })))
      set_parameter_actions = optional(list(object({
        parameter = string
        value     = string
      })))
      webhook = optional(string)
    }))
  }))
  default = []
}

variable "advanced_settings" {
  description = "Advanced settings for the flow"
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
