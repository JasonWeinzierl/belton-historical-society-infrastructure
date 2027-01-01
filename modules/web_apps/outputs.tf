output "bhs_web_name" {
  description = "The name of the web app."
  value       = azurerm_linux_web_app.bhs_web.name
}

# Just outputting this for the static web app too.
# TODO: move this out.
output "bhs_web_sendgrid_api_key" {
  description = "The SendGrid API key used by the web app."
  value       = sendgrid_api_key.bhs_mail_send.api_key
  sensitive   = true
}
