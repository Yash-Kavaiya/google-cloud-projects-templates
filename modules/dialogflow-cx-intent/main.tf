################################################################################
# Dialogflow CX Intent Module
#
# This module creates and manages Dialogflow CX intents with training phrases,
# parameters, and advanced configurations.
################################################################################

resource "google_dialogflow_cx_intent" "intent" {
  parent       = var.agent_id
  display_name = var.display_name
  description  = var.description
  priority     = var.priority
  is_fallback  = var.is_fallback

  # Labels for organization
  labels = var.labels

  # Training phrases for intent recognition
  dynamic "training_phrases" {
    for_each = var.training_phrases
    content {
      repeat_count = training_phrases.value.repeat_count

      dynamic "parts" {
        for_each = training_phrases.value.parts
        content {
          text         = parts.value.text
          parameter_id = parts.value.parameter_id
        }
      }
    }
  }

  # Intent parameters (entities)
  dynamic "parameters" {
    for_each = var.parameters
    content {
      id          = parameters.value.id
      entity_type = parameters.value.entity_type
      is_list     = parameters.value.is_list
      redact      = parameters.value.redact
    }
  }

  lifecycle {
    create_before_destroy = true
  }
}
