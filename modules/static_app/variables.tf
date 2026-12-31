variable "environment" {
  description = "The non-abbreviated environment name."
  type        = string
}

variable "location" {
  description = "The geographic region in Azure."
  type        = string
}

variable "resource_group_name" {
  description = "The Azure resource group name."
  type        = string
}

variable "insights_conn_str" {
  description = "The connection string to the Application Insights instance."
  type        = string
  sensitive   = true
}

variable "insights_id" {
  description = "The resource ID of the Application Insights instance receiving the app's API telemetry."
  type        = string
}

variable "alert_action_group_id" {
  description = "The resource ID of the action group notified when the app's API fails."
  type        = string
}

variable "insights_proxy_url" {
  description = "The proxy URL for the Application Insights client ingestion endpoint."
  type        = string
}

variable "app_name" {
  description = "The globally unique name for the static app."
  type        = string
}

variable "github_repo_full_name" {
  description = "The GitHub repository deploying the static app."
  type        = string
}

variable "sendgrid_api_key" {
  description = "The API key for SendGrid."
  type        = string
  sensitive   = true
}

variable "contact_to_addresses" {
  description = "The email address(es) to send contact form submissions to. Comma-separated."
  type        = string
}

variable "contact_from_address" {
  description = "The email address to send contact form submissions from."
  type        = string
}

variable "contact_container_sas_url" {
  description = "The SAS URL for the contact container."
  type        = string
  sensitive   = true
}
