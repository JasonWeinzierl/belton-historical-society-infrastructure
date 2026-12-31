output "bhs_web_name" {
  description = "The name of the web app."
  value       = azurerm_linux_web_app.bhs_web.name
}

output "bhs_web_verification_id" {
  description = "The verification ID for the custom domain."
  value       = azurerm_linux_web_app.bhs_web.custom_domain_verification_id
}

# Just outputting this for the static web app too.
# TODO: move this out.
output "bhs_web_sendgrid_api_key" {
  description = "The SendGrid API key used by the web app."
  value       = sendgrid_api_key.bhs_mail_send.api_key
  sensitive   = true
}
