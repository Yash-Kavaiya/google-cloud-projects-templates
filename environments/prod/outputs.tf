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

output "agent_display_name" {
  description = "The Dialogflow CX agent display name"
  value       = module.dialogflow_agent.agent_display_name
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

output "service_account_name" {
  description = "Service account resource name"
  value       = module.dialogflow_agent.service_account_name
}

################################################################################
# Environment Outputs
################################################################################

output "production_environment_id" {
  description = "Production environment ID"
  value       = module.production_environment.environment_id
}

output "production_environment_name" {
  description = "Production environment resource name"
  value       = module.production_environment.environment_name
}

################################################################################
# Webhook Outputs
################################################################################

output "primary_webhook_id" {
  description = "Primary webhook ID"
  value       = length(module.primary_webhook) > 0 ? module.primary_webhook[0].webhook_id : null
}

output "primary_webhook_name" {
  description = "Primary webhook resource name"
  value       = length(module.primary_webhook) > 0 ? module.primary_webhook[0].webhook_name : null
}

output "fallback_webhook_id" {
  description = "Fallback webhook ID"
  value       = length(module.fallback_webhook) > 0 ? module.fallback_webhook[0].webhook_id : null
}

################################################################################
# Monitoring Outputs
################################################################################

output "error_alert_policy_id" {
  description = "Error rate alert policy ID"
  value       = var.enable_monitoring ? google_monitoring_alert_policy.dialogflow_errors[0].name : null
}

output "latency_alert_policy_id" {
  description = "Latency alert policy ID"
  value       = var.enable_monitoring ? google_monitoring_alert_policy.dialogflow_latency[0].name : null
}

################################################################################
# BigQuery Outputs
################################################################################

output "bigquery_dataset_id" {
  description = "BigQuery analytics dataset ID"
  value       = var.enable_bigquery_export ? google_bigquery_dataset.dialogflow_analytics[0].dataset_id : null
}

################################################################################
# Integration Information
################################################################################

output "integration_info" {
  description = "Information needed for integrating with the Dialogflow agent"
  value = {
    project_id      = var.project_id
    location        = var.location
    agent_id        = module.dialogflow_agent.agent_id
    api_endpoint    = module.dialogflow_agent.api_endpoint
    environment     = "Production"
    service_account = module.dialogflow_agent.service_account_email
  }
}
