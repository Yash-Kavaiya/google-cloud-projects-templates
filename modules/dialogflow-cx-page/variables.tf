################################################################################
# Required Variables
################################################################################

variable "flow_id" {
  description = "The flow ID to create the page in (format: projects/<project>/locations/<location>/agents/<agent>/flows/<flow>)"
  type        = string
}

variable "display_name" {
  description = "Display name of the page"
  type        = string

  validation {
    condition     = length(var.display_name) >= 1 && length(var.display_name) <= 64
    error_message = "Display name must be between 1 and 64 characters."
  }
}

################################################################################
# Optional Variables
################################################################################

variable "language_code" {
  description = "Language code for this page (defaults to flow's language)"
  type        = string
  default     = null
}

variable "entry_fulfillment" {
  description = "Fulfillment when the page is entered"
  type = object({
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
    })))
    set_parameter_actions = optional(list(object({
      parameter = string
      value     = string
    })))
    conditional_cases = optional(list(object({
      cases = string
    })))
    webhook = optional(string)
  })
  default = null
}

variable "form" {
  description = "Form configuration for parameter collection"
  type = object({
    parameters = optional(list(object({
      display_name = string
      entity_type  = string
      required     = optional(bool, true)
      is_list      = optional(bool, false)
      redact       = optional(bool, false)
      fill_behavior = optional(object({
        initial_prompt_fulfillment = optional(object({
          messages = optional(list(object({
            channel = optional(string)
            text = optional(object({
              text = list(string)
            }))
          })))
          webhook = optional(string)
          tag     = optional(string)
        }))
        reprompt_event_handlers = optional(list(object({
          event = string
          trigger_fulfillment = optional(object({
            messages = optional(list(object({
              text = optional(object({
                text = list(string)
              }))
            })))
          }))
        })))
      }))
      default_value = optional(string)
      advanced_settings = optional(object({
        dtmf_settings = optional(object({
          enabled      = bool
          max_digits   = optional(number, 15)
          finish_digit = optional(string, "#")
        }))
      }))
    })))
  })
  default = null
}

variable "transition_route_groups" {
  description = "List of transition route group IDs"
  type        = list(string)
  default     = []
}

variable "transition_routes" {
  description = "Transition routes for the page"
  type = list(object({
    condition   = optional(string)
    intent      = optional(string)
    target_page = optional(string)
    target_flow = optional(string)
    trigger_fulfillment = optional(object({
      return_partial_responses = optional(bool, false)
      messages = optional(list(object({
        text = optional(object({
          text = list(string)
        }))
      })))
      set_parameter_actions = optional(list(object({
        parameter = string
        value     = string
      })))
      webhook = optional(string)
      tag     = optional(string)
    }))
  }))
  default = []
}

variable "event_handlers" {
  description = "Event handlers for the page"
  type = list(object({
    event = string
    trigger_fulfillment = optional(object({
      messages = optional(list(object({
        text = optional(object({
          text = list(string)
        }))
      })))
      webhook = optional(string)
      tag     = optional(string)
    }))
    target_page = optional(string)
    target_flow = optional(string)
  }))
  default = []
}

variable "advanced_settings" {
  description = "Advanced settings for the page"
  type = object({
    dtmf_settings = optional(object({
      enabled      = bool
      max_digits   = optional(number, 15)
      finish_digit = optional(string, "#")
    }))
  })
  default = null
}
