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
# Optional Variables
################################################################################

variable "agent_name" {
  description = "Custom name for the agent (optional)"
  type        = string
  default     = ""
}

variable "default_language_code" {
  description = "Default language code for the agent"
  type        = string
  default     = "en"
}

variable "time_zone" {
  description = "Time zone for the agent"
  type        = string
  default     = "America/New_York"
}

variable "supported_language_codes" {
  description = "Additional supported language codes"
  type        = list(string)
  default     = []
}

variable "enable_speech_adaptation" {
  description = "Enable speech adaptation"
  type        = bool
  default     = false
}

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
