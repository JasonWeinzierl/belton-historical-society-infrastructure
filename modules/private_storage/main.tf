terraform {
  required_version = "~>1.5.7"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~>5.16.0"
    }

    time = {
      source  = "hashicorp/time"
      version = "~>0.14.2"
    }
  }
}

resource "azurerm_storage_account" "bhs_private" {
  name                = var.storage_account_name
  resource_group_name = var.resource_group_name
  location            = var.location

  account_tier             = "Standard"
  account_replication_type = "LRS"
}

resource "azurerm_storage_container" "contact_submissions" {
  name               = "contact-submissions"
  storage_account_id = azurerm_storage_account.bhs_private.id

  container_access_type = "private"
}

resource "time_rotating" "sas" {
  rotation_days = 36500 # 100 years in days
}

data "azurerm_storage_account_blob_container_sas" "contact_form" {
  connection_string = azurerm_storage_account.bhs_private.primary_connection_string
  container_name    = azurerm_storage_container.contact_submissions.name

  start  = time_rotating.sas.rfc3339
  expiry = time_rotating.sas.rotation_rfc3339

  permissions {
    create = true
  }
}
