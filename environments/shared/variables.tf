variable "DEPLOY_APP_CLIENT_ID" {
  description = "The client ID of the GitHub App."
  type        = string
  sensitive   = true
}

variable "DEPLOY_APP_PRIVATE_KEY_BASE64" {
  description = "The GitHub App's private key in base64."
  type        = string
  sensitive   = true
}
