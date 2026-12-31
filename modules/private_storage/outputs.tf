output "contact_form_sas" {
  value     = data.azurerm_storage_account_blob_container_sas.contact_form.sas
  sensitive = true
}

output "contact_submissions_url" {
  value = azurerm_storage_container.contact_submissions.url
}
