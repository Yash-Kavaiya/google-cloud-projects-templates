################################################################################
# Required Variables
################################################################################

variable "agent_id" {
  description = "The agent ID to create the webhook for (format: projects/<project>/locations/<location>/agents/<agent>)"
  type        = string
}

variable "display_name" {
  description = "Display name of the webhook"
  type        = string

  validation {
    condition     = length(var.display_name) >= 1 && length(var.display_name) <= 64
    error_message = "Display name must be between 1 and 64 characters."
  }
}

################################################################################
# Optional Variables
################################################################################

variable "timeout" {
  description = "Webhook timeout in seconds (default: 5s, max: 30s)"
  type        = string
  default     = "5s"

  validation {
    condition     = can(regex("^\\d+s$", var.timeout))
    error_message = "Timeout must be in format 'Ns' where N is seconds (e.g., '5s')."
  }
}

variable "disabled" {
  description = "Whether the webhook is disabled"
  type        = bool
  default     = false
}

variable "generic_web_service" {
  description = "Generic web service configuration"
  type = object({
    uri               = string
    username          = optional(string)
    password          = optional(string)
    request_headers   = optional(map(string))
    allowed_ca_certs  = optional(list(string))
    webhook_type      = optional(string, "STANDARD")
    http_method       = optional(string, "POST")
    request_body      = optional(string)
    parameter_mapping = optional(map(string))
    oauth_config = optional(object({
      client_id      = string
      client_secret  = string
      token_endpoint = string
      scopes         = optional(list(string))
    }))
    service_agent_auth = optional(object({
      service_agent_auth = string
    }))
  })
  default = null
}

variable "service_directory" {
  description = "Service Directory configuration for private endpoints"
  type = object({
    service = string
    generic_web_service = optional(object({
      uri              = string
      username         = optional(string)
      password         = optional(string)
      request_headers  = optional(map(string))
      allowed_ca_certs = optional(list(string))
    }))
  })
  default = null
}

variable "security_settings" {
  description = "Security settings reference"
  type        = string
  default     = null
}

variable "enable_stackdriver_logging" {
  description = "Enable Cloud Logging for webhook calls"
  type        = bool
  default     = true
}

variable "enable_spell_correction" {
  description = "Enable spell correction"
  type        = bool
  default     = false
}
