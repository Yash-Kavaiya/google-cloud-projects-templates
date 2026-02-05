output "environment_id" {
  description = "The unique identifier of the environment"
  value       = google_dialogflow_cx_environment.environment.id
}

output "environment_name" {
  description = "The resource name of the environment"
  value       = google_dialogflow_cx_environment.environment.name
}

output "display_name" {
  description = "The display name of the environment"
  value       = google_dialogflow_cx_environment.environment.display_name
}

output "update_time" {
  description = "The last update time of the environment"
  value       = google_dialogflow_cx_environment.environment.update_time
}

output "test_case_ids" {
  description = "Map of test case display names to their IDs"
  value       = { for k, v in google_dialogflow_cx_test_case.test_cases : k => v.id }
}

output "test_case_names" {
  description = "Map of test case display names to their resource names"
  value       = { for k, v in google_dialogflow_cx_test_case.test_cases : k => v.name }
}
