################################################################################
# Dialogflow CX Webhook Module
#
# This module creates and manages Dialogflow CX webhooks for fulfillment
# with support for generic web services, Cloud Functions, and Service Directory.
################################################################################

resource "google_dialogflow_cx_webhook" "webhook" {
  parent       = var.agent_id
  display_name = var.display_name

  # Timeout for webhook calls
  timeout = var.timeout

  # Disabled state
  disabled = var.disabled

  # Generic web service configuration
  dynamic "generic_web_service" {
    for_each = var.generic_web_service != null ? [var.generic_web_service] : []
    content {
      uri                   = generic_web_service.value.uri
      username              = generic_web_service.value.username
      password              = generic_web_service.value.password
      request_headers       = generic_web_service.value.request_headers
      allowed_ca_certs      = generic_web_service.value.allowed_ca_certs
      webhook_type          = generic_web_service.value.webhook_type
      http_method           = generic_web_service.value.http_method
      request_body          = generic_web_service.value.request_body
      parameter_mapping     = generic_web_service.value.parameter_mapping

      # OAuth configuration for secure authentication
      dynamic "oauth_config" {
        for_each = generic_web_service.value.oauth_config != null ? [generic_web_service.value.oauth_config] : []
        content {
          client_id     = oauth_config.value.client_id
          client_secret = oauth_config.value.client_secret
          token_endpoint = oauth_config.value.token_endpoint
          scopes        = oauth_config.value.scopes
        }
      }

      # Service Agent Auth for GCP authentication
      dynamic "service_agent_auth" {
        for_each = generic_web_service.value.service_agent_auth != null ? [generic_web_service.value.service_agent_auth] : []
        content {
          service_agent_auth = service_agent_auth.value.service_agent_auth
        }
      }
    }
  }

  # Service Directory configuration (for private endpoints)
  dynamic "service_directory" {
    for_each = var.service_directory != null ? [var.service_directory] : []
    content {
      service = service_directory.value.service

      dynamic "generic_web_service" {
        for_each = service_directory.value.generic_web_service != null ? [service_directory.value.generic_web_service] : []
        content {
          uri             = generic_web_service.value.uri
          username        = generic_web_service.value.username
          password        = generic_web_service.value.password
          request_headers = generic_web_service.value.request_headers
          allowed_ca_certs = generic_web_service.value.allowed_ca_certs
        }
      }
    }
  }

  # Security settings (optional)
  security_settings = var.security_settings

  # Enable secure access only
  enable_stackdriver_logging = var.enable_stackdriver_logging
  enable_spell_correction    = var.enable_spell_correction

  lifecycle {
    create_before_destroy = true
  }
}
