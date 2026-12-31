output "contact_form_sas" {
  value = data.azurerm_storage_account_blob_container_sas.contact_form.sas
}
