################################################################################
# Dialogflow CX Flow Module
#
# This module creates and manages Dialogflow CX flows with event handlers,
# transition routes, and NLU settings.
################################################################################

resource "google_dialogflow_cx_flow" "flow" {
  parent       = var.agent_id
  display_name = var.display_name
  description  = var.description

  # Language for this flow
  language_code = var.language_code

  # NLU settings for intent classification
  dynamic "nlu_settings" {
    for_each = var.nlu_settings != null ? [var.nlu_settings] : []
    content {
      model_type                   = nlu_settings.value.model_type
      classification_threshold     = nlu_settings.value.classification_threshold
      model_training_mode          = nlu_settings.value.model_training_mode
    }
  }

  # Event handlers for the flow
  dynamic "event_handlers" {
    for_each = var.event_handlers
    content {
      event = event_handlers.value.event

      dynamic "trigger_fulfillment" {
        for_each = event_handlers.value.trigger_fulfillment != null ? [event_handlers.value.trigger_fulfillment] : []
        content {
          return_partial_responses = trigger_fulfillment.value.return_partial_responses
          tag                      = trigger_fulfillment.value.tag

          dynamic "messages" {
            for_each = trigger_fulfillment.value.messages != null ? trigger_fulfillment.value.messages : []
            content {
              channel = messages.value.channel

              dynamic "text" {
                for_each = messages.value.text != null ? [messages.value.text] : []
                content {
                  text = text.value.text
                }
              }

              dynamic "conversation_success" {
                for_each = messages.value.conversation_success != null ? [messages.value.conversation_success] : []
                content {
                  metadata = conversation_success.value.metadata
                }
              }

              dynamic "live_agent_handoff" {
                for_each = messages.value.live_agent_handoff != null ? [messages.value.live_agent_handoff] : []
                content {
                  metadata = live_agent_handoff.value.metadata
                }
              }

              dynamic "play_audio" {
                for_each = messages.value.play_audio != null ? [messages.value.play_audio] : []
                content {
                  audio_uri = play_audio.value.audio_uri
                }
              }

              dynamic "telephony_transfer_call" {
                for_each = messages.value.telephony_transfer_call != null ? [messages.value.telephony_transfer_call] : []
                content {
                  phone_number = telephony_transfer_call.value.phone_number
                }
              }
            }
          }

          dynamic "conditional_cases" {
            for_each = trigger_fulfillment.value.conditional_cases != null ? trigger_fulfillment.value.conditional_cases : []
            content {
              cases = conditional_cases.value.cases
            }
          }

          dynamic "set_parameter_actions" {
            for_each = trigger_fulfillment.value.set_parameter_actions != null ? trigger_fulfillment.value.set_parameter_actions : []
            content {
              parameter = set_parameter_actions.value.parameter
              value     = set_parameter_actions.value.value
            }
          }
        }
      }

      target_page = event_handlers.value.target_page
      target_flow = event_handlers.value.target_flow
    }
  }

  # Transition route groups
  transition_route_groups = var.transition_route_groups

  # Transition routes
  dynamic "transition_routes" {
    for_each = var.transition_routes
    content {
      condition   = transition_routes.value.condition
      intent      = transition_routes.value.intent
      target_page = transition_routes.value.target_page
      target_flow = transition_routes.value.target_flow

      dynamic "trigger_fulfillment" {
        for_each = transition_routes.value.trigger_fulfillment != null ? [transition_routes.value.trigger_fulfillment] : []
        content {
          return_partial_responses = trigger_fulfillment.value.return_partial_responses
          tag                      = trigger_fulfillment.value.tag

          dynamic "messages" {
            for_each = trigger_fulfillment.value.messages != null ? trigger_fulfillment.value.messages : []
            content {
              channel = messages.value.channel

              dynamic "text" {
                for_each = messages.value.text != null ? [messages.value.text] : []
                content {
                  text = text.value.text
                }
              }
            }
          }

          dynamic "set_parameter_actions" {
            for_each = trigger_fulfillment.value.set_parameter_actions != null ? trigger_fulfillment.value.set_parameter_actions : []
            content {
              parameter = set_parameter_actions.value.parameter
              value     = set_parameter_actions.value.value
            }
          }

          webhook = trigger_fulfillment.value.webhook
        }
      }
    }
  }

  # Advanced settings for the flow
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
          enable_stackdriver_logging     = logging_settings.value.enable_stackdriver_logging
          enable_interaction_logging     = logging_settings.value.enable_interaction_logging
          enable_consent_based_redaction = logging_settings.value.enable_consent_based_redaction
        }
      }
    }
  }

  lifecycle {
    create_before_destroy = true
  }
}
