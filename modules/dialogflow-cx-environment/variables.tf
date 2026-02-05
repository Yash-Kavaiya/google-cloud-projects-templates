################################################################################
# Required Variables
################################################################################

variable "agent_id" {
  description = "The agent ID to create the environment for (format: projects/<project>/locations/<location>/agents/<agent>)"
  type        = string
}

variable "display_name" {
  description = "Display name of the environment"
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
  description = "Description of the environment"
  type        = string
  default     = ""
}

variable "version_configs" {
  description = "Version configurations - list of flow versions to include in this environment"
  type = list(object({
    version = string
  }))
  default = []
}

variable "test_cases" {
  description = "Test cases for the environment"
  type = list(object({
    display_name = string
    tags         = optional(list(string), [])
    notes        = optional(string)
    test_config = optional(object({
      tracking_parameters = optional(list(string))
      flow                = optional(string)
      page                = optional(string)
    }))
    conversation_turns = optional(list(object({
      user_input = optional(object({
        input = optional(object({
          text = optional(object({
            text = string
          }))
          language_code = optional(string, "en")
        }))
        injected_parameters       = optional(string)
        is_webhook_enabled        = optional(bool, true)
        enable_sentiment_analysis = optional(bool, false)
      }))
      virtual_agent_output = optional(object({
        current_page = optional(object({
          name = string
        }))
        text_responses = optional(list(object({
          text = list(string)
        })))
        triggered_intent = optional(object({
          name = string
        }))
        session_parameters = optional(string)
      }))
    })))
  }))
  default = []
}

variable "enable_continuous_test" {
  description = "Enable continuous testing for the environment"
  type        = bool
  default     = false
}
