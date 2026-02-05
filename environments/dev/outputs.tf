################################################################################
# Agent Outputs
################################################################################

output "agent_id" {
  description = "The Dialogflow CX agent ID"
  value       = module.dialogflow_agent.agent_id
}

output "agent_name" {
  description = "The Dialogflow CX agent resource name"
  value       = module.dialogflow_agent.agent_name
}

output "agent_uri" {
  description = "URI to access the agent in Dialogflow Console"
  value       = module.dialogflow_agent.agent_uri
}

output "api_endpoint" {
  description = "API endpoint for the agent"
  value       = module.dialogflow_agent.api_endpoint
}

output "start_flow" {
  description = "The start flow resource name"
  value       = module.dialogflow_agent.start_flow
}

################################################################################
# Service Account Outputs
################################################################################

output "service_account_email" {
  description = "Service account email"
  value       = module.dialogflow_agent.service_account_email
}

################################################################################
# Environment Outputs
################################################################################

output "dev_environment_id" {
  description = "Development environment ID"
  value       = module.dev_environment.environment_id
}

################################################################################
# Intent Outputs
################################################################################

output "welcome_intent_id" {
  description = "Welcome intent ID"
  value       = module.welcome_intent.intent_id
}

output "goodbye_intent_id" {
  description = "Goodbye intent ID"
  value       = module.goodbye_intent.intent_id
}

################################################################################
# Flow Outputs
################################################################################

output "main_flow_id" {
  description = "Main flow ID"
  value       = module.main_flow.flow_id
}
