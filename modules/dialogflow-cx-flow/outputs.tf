output "flow_id" {
  description = "The unique identifier of the flow"
  value       = google_dialogflow_cx_flow.flow.id
}

output "flow_name" {
  description = "The resource name of the flow"
  value       = google_dialogflow_cx_flow.flow.name
}

output "display_name" {
  description = "The display name of the flow"
  value       = google_dialogflow_cx_flow.flow.display_name
}
