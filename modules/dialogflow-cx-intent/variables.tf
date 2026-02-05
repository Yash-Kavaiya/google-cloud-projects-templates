################################################################################
# Required Variables
################################################################################

variable "agent_id" {
  description = "The agent ID to create the intent for (format: projects/<project>/locations/<location>/agents/<agent>)"
  type        = string
}

variable "display_name" {
  description = "Display name of the intent"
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
  description = "Description of the intent"
  type        = string
  default     = ""
}

variable "priority" {
  description = "Priority of the intent (higher = more priority)"
  type        = number
  default     = 500000

  validation {
    condition     = var.priority >= 0 && var.priority <= 1000000
    error_message = "Priority must be between 0 and 1000000."
  }
}

variable "is_fallback" {
  description = "Whether this is a fallback intent"
  type        = bool
  default     = false
}

variable "labels" {
  description = "Labels to apply to the intent"
  type        = map(string)
  default     = {}
}

variable "training_phrases" {
  description = "List of training phrases for the intent"
  type = list(object({
    repeat_count = optional(number, 1)
    parts = list(object({
      text         = string
      parameter_id = optional(string)
    }))
  }))
  default = []
}

variable "parameters" {
  description = "List of parameters for the intent"
  type = list(object({
    id          = string
    entity_type = string
    is_list     = optional(bool, false)
    redact      = optional(bool, false)
  }))
  default = []
}
