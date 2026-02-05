################################################################################
# Development Environment - Dialogflow CX Agent
#
# This configuration deploys a Dialogflow CX agent for development/testing.
# Features: Minimal resources, enhanced logging, rapid iteration support
################################################################################

locals {
  environment = "dev"
  project_id  = var.project_id
  location    = var.location
}

################################################################################
# Dialogflow CX Agent
################################################################################

module "dialogflow_agent" {
  source = "../../modules/dialogflow-cx-agent"

  project_id            = local.project_id
  location              = local.location
  environment           = local.environment
  agent_name            = var.agent_name != "" ? var.agent_name : "${local.project_id}-agent-${local.environment}"
  default_language_code = var.default_language_code
  time_zone             = var.time_zone
  description           = "Development Dialogflow CX Agent for ${local.project_id}"

  # Development features
  enable_stackdriver_logging = true  # Always enable logging in dev
  enable_spell_correction    = true
  enable_speech_adaptation   = var.enable_speech_adaptation
  enable_answer_feedback     = true  # Collect feedback for improvement

  # Supported languages
  supported_language_codes = var.supported_language_codes

  # IAM - Grant broader access in dev for easier testing
  dialogflow_admin_members  = var.dialogflow_admin_members
  dialogflow_client_members = var.dialogflow_client_members
  dialogflow_reader_members = var.dialogflow_reader_members

  # Service account
  create_service_account = true
  service_account_roles = [
    "roles/dialogflow.client",
    "roles/logging.logWriter",
    "roles/monitoring.metricWriter",
    "roles/storage.objectViewer"
  ]

  # Enable APIs
  enable_apis = true
}

################################################################################
# Sample Intents for Development Testing
################################################################################

module "welcome_intent" {
  source = "../../modules/dialogflow-cx-intent"

  agent_id     = module.dialogflow_agent.agent_name
  display_name = "welcome"
  description  = "Welcome intent triggered when user starts conversation"
  priority     = 500000

  training_phrases = [
    {
      parts = [{ text = "Hi" }]
    },
    {
      parts = [{ text = "Hello" }]
    },
    {
      parts = [{ text = "Hey" }]
    },
    {
      parts = [{ text = "Good morning" }]
    },
    {
      parts = [{ text = "Good afternoon" }]
    },
    {
      parts = [{ text = "Start" }]
    }
  ]

  labels = {
    environment = local.environment
    type        = "greeting"
  }
}

module "goodbye_intent" {
  source = "../../modules/dialogflow-cx-intent"

  agent_id     = module.dialogflow_agent.agent_name
  display_name = "goodbye"
  description  = "Goodbye intent triggered when user ends conversation"
  priority     = 500000

  training_phrases = [
    {
      parts = [{ text = "Bye" }]
    },
    {
      parts = [{ text = "Goodbye" }]
    },
    {
      parts = [{ text = "See you later" }]
    },
    {
      parts = [{ text = "Thanks, bye" }]
    },
    {
      parts = [{ text = "That's all" }]
    }
  ]

  labels = {
    environment = local.environment
    type        = "farewell"
  }
}

################################################################################
# Sample Flow for Development Testing
################################################################################

module "main_flow" {
  source = "../../modules/dialogflow-cx-flow"

  agent_id     = module.dialogflow_agent.agent_name
  display_name = "Main Flow"
  description  = "Primary conversation flow for the agent"

  nlu_settings = {
    model_type               = "MODEL_TYPE_STANDARD"
    classification_threshold = 0.3
    model_training_mode      = "MODEL_TRAINING_MODE_AUTOMATIC"
  }

  event_handlers = [
    {
      event = "sys.no-match-default"
      trigger_fulfillment = {
        messages = [
          {
            text = {
              text = ["I didn't understand that. Could you please rephrase?"]
            }
          }
        ]
      }
    },
    {
      event = "sys.no-input-default"
      trigger_fulfillment = {
        messages = [
          {
            text = {
              text = ["I didn't hear you. Could you please repeat?"]
            }
          }
        ]
      }
    }
  ]
}

################################################################################
# Development Environment for Testing
################################################################################

module "dev_environment" {
  source = "../../modules/dialogflow-cx-environment"

  agent_id     = module.dialogflow_agent.agent_name
  display_name = "Development"
  description  = "Development environment for testing and iteration"

  # In dev, we typically use the draft version
  version_configs = []

  # Sample test cases
  test_cases = [
    {
      display_name = "Welcome Test"
      tags         = ["greeting", "smoke-test"]
      notes        = "Tests the welcome intent"
      conversation_turns = [
        {
          user_input = {
            input = {
              text = {
                text = "Hello"
              }
              language_code = "en"
            }
          }
        }
      ]
    }
  ]
}
