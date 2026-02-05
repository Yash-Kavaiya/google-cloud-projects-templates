output "webhook_id" {
  description = "The unique identifier of the webhook"
  value       = google_dialogflow_cx_webhook.webhook.id
}

output "webhook_name" {
  description = "The resource name of the webhook"
  value       = google_dialogflow_cx_webhook.webhook.name
}

output "display_name" {
  description = "The display name of the webhook"
  value       = google_dialogflow_cx_webhook.webhook.display_name
}

output "start_flow" {
  description = "The start flow associated with the webhook"
  value       = google_dialogflow_cx_webhook.webhook.start_flow
}
