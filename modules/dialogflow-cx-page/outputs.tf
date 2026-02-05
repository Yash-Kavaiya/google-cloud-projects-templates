output "page_id" {
  description = "The unique identifier of the page"
  value       = google_dialogflow_cx_page.page.id
}

output "page_name" {
  description = "The resource name of the page"
  value       = google_dialogflow_cx_page.page.name
}

output "display_name" {
  description = "The display name of the page"
  value       = google_dialogflow_cx_page.page.display_name
}
