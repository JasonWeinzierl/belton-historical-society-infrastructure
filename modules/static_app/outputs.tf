output "default_host_name" {
  value       = azurerm_static_web_app.this.default_host_name
  description = "The default host name of the static app."
}

output "app_id" {
  value       = azurerm_static_web_app.this.id
  description = "The ID of the static app."
}
