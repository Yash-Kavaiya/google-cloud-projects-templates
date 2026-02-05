################################################################################
# Dialogflow CX Environment Module
#
# This module creates and manages Dialogflow CX environments for
# versioning and deployment management (dev, staging, prod, etc.)
################################################################################

resource "google_dialogflow_cx_environment" "environment" {
  parent       = var.agent_id
  display_name = var.display_name
  description  = var.description

  # Version configuration - reference specific flow versions
  dynamic "version_configs" {
    for_each = var.version_configs
    content {
      version = version_configs.value.version
    }
  }
}

################################################################################
# Test Cases for the Environment (optional)
################################################################################

resource "google_dialogflow_cx_test_case" "test_cases" {
  for_each = { for tc in var.test_cases : tc.display_name => tc }

  parent       = var.agent_id
  display_name = each.value.display_name
  tags         = each.value.tags
  notes        = each.value.notes

  dynamic "test_config" {
    for_each = each.value.test_config != null ? [each.value.test_config] : []
    content {
      tracking_parameters = test_config.value.tracking_parameters
      flow                = test_config.value.flow
      page                = test_config.value.page
    }
  }

  dynamic "test_case_conversation_turns" {
    for_each = each.value.conversation_turns != null ? each.value.conversation_turns : []
    content {
      dynamic "user_input" {
        for_each = test_case_conversation_turns.value.user_input != null ? [test_case_conversation_turns.value.user_input] : []
        content {
          dynamic "input" {
            for_each = user_input.value.input != null ? [user_input.value.input] : []
            content {
              dynamic "text" {
                for_each = input.value.text != null ? [input.value.text] : []
                content {
                  text = input.value.text.text
                }
              }
              language_code = input.value.language_code
            }
          }
          injected_parameters  = user_input.value.injected_parameters
          is_webhook_enabled   = user_input.value.is_webhook_enabled
          enable_sentiment_analysis = user_input.value.enable_sentiment_analysis
        }
      }

      dynamic "virtual_agent_output" {
        for_each = test_case_conversation_turns.value.virtual_agent_output != null ? [test_case_conversation_turns.value.virtual_agent_output] : []
        content {
          dynamic "current_page" {
            for_each = virtual_agent_output.value.current_page != null ? [virtual_agent_output.value.current_page] : []
            content {
              name = current_page.value.name
            }
          }

          dynamic "text_responses" {
            for_each = virtual_agent_output.value.text_responses != null ? virtual_agent_output.value.text_responses : []
            content {
              text = text_responses.value.text
            }
          }

          dynamic "triggered_intent" {
            for_each = virtual_agent_output.value.triggered_intent != null ? [virtual_agent_output.value.triggered_intent] : []
            content {
              name = triggered_intent.value.name
            }
          }

          session_parameters = virtual_agent_output.value.session_parameters
        }
      }
    }
  }
}

################################################################################
# Continuous Test Config (for automated testing in CI/CD)
################################################################################

resource "google_dialogflow_cx_agent" "continuous_test" {
  count = var.enable_continuous_test ? 1 : 0

  project      = split("/", var.agent_id)[1]
  location     = split("/", var.agent_id)[3]
  display_name = "${var.display_name}-continuous-test"

  default_language_code      = "en"
  time_zone                  = "America/New_York"
  enable_stackdriver_logging = true
}
