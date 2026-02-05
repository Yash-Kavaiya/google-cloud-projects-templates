output "intent_id" {
  description = "The unique identifier of the intent"
  value       = google_dialogflow_cx_intent.intent.id
}

output "intent_name" {
  description = "The resource name of the intent"
  value       = google_dialogflow_cx_intent.intent.name
}

output "display_name" {
  description = "The display name of the intent"
  value       = google_dialogflow_cx_intent.intent.display_name
}
