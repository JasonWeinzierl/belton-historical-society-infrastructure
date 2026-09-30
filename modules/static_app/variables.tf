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

variable "app_name" {
  description = "The globally unique name for the static app."
  type        = string
}

variable "github_repo_full_name" {
  description = "The GitHub repository deploying the static app."
  type        = string
}

variable "github_deploy_secret_name" {
  description = "The name of the secret to add to the GitHub repo for deployment via Azure/static-web-apps-deploy."
  type        = string
}
