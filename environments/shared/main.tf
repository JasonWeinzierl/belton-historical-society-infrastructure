terraform {
  required_version = "~>1.5.7"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~>5.16.0"
    }

    github = {
      source  = "integrations/github"
      version = "~>6.13.0"
    }
  }

  backend "azurerm" {
    resource_group_name  = "bhs-production-tfstate-rg"
    storage_account_name = "tfstate1ee5v"
    container_name       = "tfstate"
    key                  = "shared.tfstate"
  }
}

provider "azurerm" {
  features {}
}

provider "github" {}

data "azurerm_client_config" "current" {}

resource "azurerm_resource_group" "bhs_shared" {
  name     = "bhs-shared-web-rg"
  location = "centralus"
}

resource "azurerm_app_configuration" "bhs" {
  name                = "bhs-shared-web-appcs"
  resource_group_name = azurerm_resource_group.bhs_shared.name
  location            = azurerm_resource_group.bhs_shared.location

  sku = "free"
}

# Provisioning keys requires this role on the appcs or one of its parents.
resource "azurerm_role_assignment" "bhs_appcs_dataowner" {
  scope                = azurerm_app_configuration.bhs.id
  role_definition_name = "App Configuration Data Owner"
  principal_id         = data.azurerm_client_config.current.object_id
}

resource "azurerm_monitor_action_group" "bhs" {
  name                = "bhs-shared-web-ag"
  resource_group_name = azurerm_resource_group.bhs_shared.name
  short_name          = "bhs-web"

  email_receiver {
    name                    = "webmaster"
    email_address           = "admin@beltonhistoricalsociety.org"
    use_common_alert_schema = true
  }
}

locals {
  deploy_app_repositories = toset([
    "bhs-astro",
    "bhs-astro-content-staging",
    "bhs-astro-content-production",
  ])
}

resource "github_actions_variable" "deploy_app_id" {
  for_each = local.deploy_app_repositories

  repository    = each.value
  variable_name = "DEPLOY_APP_ID"
  value         = var.DEPLOY_APP_CLIENT_ID
}

resource "github_actions_secret" "deploy_app_private_key" {
  for_each = local.deploy_app_repositories

  repository  = each.value
  secret_name = "DEPLOY_APP_PRIVATE_KEY"
  value       = base64decode(var.DEPLOY_APP_PRIVATE_KEY_BASE64)
}
