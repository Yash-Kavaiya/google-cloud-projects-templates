################################################################################
# Agent Outputs
################################################################################

output "agent_id" {
  description = "The unique identifier of the Dialogflow CX agent"
  value       = google_dialogflow_cx_agent.agent.id
}

output "agent_name" {
  description = "The resource name of the agent"
  value       = google_dialogflow_cx_agent.agent.name
}

output "agent_display_name" {
  description = "The display name of the agent"
  value       = google_dialogflow_cx_agent.agent.display_name
}

output "start_flow" {
  description = "The start flow resource name"
  value       = google_dialogflow_cx_agent.agent.start_flow
}

output "location" {
  description = "The location/region of the agent"
  value       = google_dialogflow_cx_agent.agent.location
}

output "project" {
  description = "The project ID where the agent is created"
  value       = google_dialogflow_cx_agent.agent.project
}

################################################################################
# Service Account Outputs
################################################################################

output "service_account_email" {
  description = "The email address of the created service account"
  value       = var.create_service_account ? google_service_account.dialogflow_sa[0].email : null
}

output "service_account_id" {
  description = "The unique ID of the created service account"
  value       = var.create_service_account ? google_service_account.dialogflow_sa[0].unique_id : null
}

output "service_account_name" {
  description = "The fully-qualified name of the created service account"
  value       = var.create_service_account ? google_service_account.dialogflow_sa[0].name : null
}

################################################################################
# Integration Outputs
################################################################################

output "agent_uri" {
  description = "The URI to access the agent in the Dialogflow Console"
  value       = "https://dialogflow.cloud.google.com/cx/${google_dialogflow_cx_agent.agent.location}/${google_dialogflow_cx_agent.agent.project}/${google_dialogflow_cx_agent.agent.name}/edit"
}

output "api_endpoint" {
  description = "The API endpoint for this agent based on location"
  value       = var.location == "global" ? "dialogflow.googleapis.com" : "${var.location}-dialogflow.googleapis.com"
}

output "agent_webhook_uri" {
  description = "Base URI pattern for agent webhooks"
  value       = "https://${var.location == "global" ? "" : "${var.location}-"}dialogflow.googleapis.com/v3/${google_dialogflow_cx_agent.agent.name}"
}

################################################################################
# Configuration Outputs
################################################################################

output "default_language_code" {
  description = "The default language code of the agent"
  value       = google_dialogflow_cx_agent.agent.default_language_code
}

output "supported_language_codes" {
  description = "List of supported language codes"
  value       = google_dialogflow_cx_agent.agent.supported_language_codes
}

output "time_zone" {
  description = "The time zone configured for the agent"
  value       = google_dialogflow_cx_agent.agent.time_zone
}

output "environment" {
  description = "The environment name"
  value       = var.environment
}
