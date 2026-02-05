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

output "staging_environment_id" {
  description = "Staging environment ID"
  value       = module.staging_environment.environment_id
}

output "staging_environment_name" {
  description = "Staging environment resource name"
  value       = module.staging_environment.environment_name
}

################################################################################
# Webhook Outputs
################################################################################

output "webhook_id" {
  description = "Webhook ID (if configured)"
  value       = length(module.staging_webhook) > 0 ? module.staging_webhook[0].webhook_id : null
}

output "webhook_name" {
  description = "Webhook resource name (if configured)"
  value       = length(module.staging_webhook) > 0 ? module.staging_webhook[0].webhook_name : null
}
