################################################################################
# Dialogflow CX Page Module
#
# This module creates and manages Dialogflow CX pages within a flow.
################################################################################

resource "google_dialogflow_cx_page" "page" {
  parent       = var.flow_id
  display_name = var.display_name

  # Language code (optional)
  language_code = var.language_code

  # Entry fulfillment - runs when the page is entered
  dynamic "entry_fulfillment" {
    for_each = var.entry_fulfillment != null ? [var.entry_fulfillment] : []
    content {
      return_partial_responses = entry_fulfillment.value.return_partial_responses
      tag                      = entry_fulfillment.value.tag

      dynamic "messages" {
        for_each = entry_fulfillment.value.messages != null ? entry_fulfillment.value.messages : []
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
        }
      }

      dynamic "set_parameter_actions" {
        for_each = entry_fulfillment.value.set_parameter_actions != null ? entry_fulfillment.value.set_parameter_actions : []
        content {
          parameter = set_parameter_actions.value.parameter
          value     = set_parameter_actions.value.value
        }
      }

      dynamic "conditional_cases" {
        for_each = entry_fulfillment.value.conditional_cases != null ? entry_fulfillment.value.conditional_cases : []
        content {
          cases = conditional_cases.value.cases
        }
      }

      webhook = entry_fulfillment.value.webhook
      tag     = entry_fulfillment.value.tag
    }
  }

  # Form for collecting parameters
  dynamic "form" {
    for_each = var.form != null ? [var.form] : []
    content {
      dynamic "parameters" {
        for_each = form.value.parameters != null ? form.value.parameters : []
        content {
          display_name = parameters.value.display_name
          required     = parameters.value.required
          entity_type  = parameters.value.entity_type
          is_list      = parameters.value.is_list
          redact       = parameters.value.redact

          dynamic "fill_behavior" {
            for_each = parameters.value.fill_behavior != null ? [parameters.value.fill_behavior] : []
            content {
              dynamic "initial_prompt_fulfillment" {
                for_each = fill_behavior.value.initial_prompt_fulfillment != null ? [fill_behavior.value.initial_prompt_fulfillment] : []
                content {
                  dynamic "messages" {
                    for_each = initial_prompt_fulfillment.value.messages != null ? initial_prompt_fulfillment.value.messages : []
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

                  webhook = initial_prompt_fulfillment.value.webhook
                  tag     = initial_prompt_fulfillment.value.tag
                }
              }

              dynamic "reprompt_event_handlers" {
                for_each = fill_behavior.value.reprompt_event_handlers != null ? fill_behavior.value.reprompt_event_handlers : []
                content {
                  event = reprompt_event_handlers.value.event

                  dynamic "trigger_fulfillment" {
                    for_each = reprompt_event_handlers.value.trigger_fulfillment != null ? [reprompt_event_handlers.value.trigger_fulfillment] : []
                    content {
                      dynamic "messages" {
                        for_each = trigger_fulfillment.value.messages != null ? trigger_fulfillment.value.messages : []
                        content {
                          dynamic "text" {
                            for_each = messages.value.text != null ? [messages.value.text] : []
                            content {
                              text = text.value.text
                            }
                          }
                        }
                      }
                    }
                  }
                }
              }
            }
          }

          default_value = parameters.value.default_value

          dynamic "advanced_settings" {
            for_each = parameters.value.advanced_settings != null ? [parameters.value.advanced_settings] : []
            content {
              dynamic "dtmf_settings" {
                for_each = advanced_settings.value.dtmf_settings != null ? [advanced_settings.value.dtmf_settings] : []
                content {
                  enabled      = dtmf_settings.value.enabled
                  max_digits   = dtmf_settings.value.max_digits
                  finish_digit = dtmf_settings.value.finish_digit
                }
              }
            }
          }
        }
      }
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

          dynamic "messages" {
            for_each = trigger_fulfillment.value.messages != null ? trigger_fulfillment.value.messages : []
            content {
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
          tag     = trigger_fulfillment.value.tag
        }
      }
    }
  }

  # Event handlers
  dynamic "event_handlers" {
    for_each = var.event_handlers
    content {
      event = event_handlers.value.event

      dynamic "trigger_fulfillment" {
        for_each = event_handlers.value.trigger_fulfillment != null ? [event_handlers.value.trigger_fulfillment] : []
        content {
          dynamic "messages" {
            for_each = trigger_fulfillment.value.messages != null ? trigger_fulfillment.value.messages : []
            content {
              dynamic "text" {
                for_each = messages.value.text != null ? [messages.value.text] : []
                content {
                  text = text.value.text
                }
              }
            }
          }

          webhook = trigger_fulfillment.value.webhook
          tag     = trigger_fulfillment.value.tag
        }
      }

      target_page = event_handlers.value.target_page
      target_flow = event_handlers.value.target_flow
    }
  }

  # Advanced settings
  dynamic "advanced_settings" {
    for_each = var.advanced_settings != null ? [var.advanced_settings] : []
    content {
      dynamic "dtmf_settings" {
        for_each = advanced_settings.value.dtmf_settings != null ? [advanced_settings.value.dtmf_settings] : []
        content {
          enabled      = dtmf_settings.value.enabled
          max_digits   = dtmf_settings.value.max_digits
          finish_digit = dtmf_settings.value.finish_digit
        }
      }
    }
  }

  lifecycle {
    create_before_destroy = true
  }
}
