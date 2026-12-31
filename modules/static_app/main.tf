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
}

data "github_repository" "this" {
  full_name = var.github_repo_full_name
}

resource "azurerm_static_web_app" "this" {
  name                = var.app_name
  resource_group_name = var.resource_group_name
  location            = var.location

  sku_tier = "Free"
  sku_size = "Free"

  app_settings = {
    APPLICATIONINSIGHTS_CONNECTION_STRING = var.insights_conn_str

    SENDGRID_API_KEY          = var.sendgrid_api_key
    CONTACT_TO_ADDRESSES      = var.contact_to_addresses
    CONTACT_FROM_ADDRESS      = var.contact_from_address
    CONTACT_CONTAINER_SAS_URL = var.contact_container_sas_url
  }

  lifecycle {
    ignore_changes = [
      # Managed by Application Insights.
      tags["hidden-link: /app-insights-conn-string"],
      tags["hidden-link: /app-insights-instrumentation-key"],
      tags["hidden-link: /app-insights-resource-id"],
      # Managed by GitHub Actions.
      repository_branch,
      repository_url,
    ]
  }
}

resource "github_repository_environment" "this" {
  repository  = data.github_repository.this.name
  environment = var.environment

  deployment_branch_policy {
    protected_branches     = false
    custom_branch_policies = true
  }
}

resource "github_repository_environment_deployment_policy" "main" {
  repository     = data.github_repository.this.name
  environment    = github_repository_environment.this.environment
  branch_pattern = "main"
}

resource "github_actions_environment_secret" "api_key" {
  repository  = data.github_repository.this.name
  environment = github_repository_environment.this.environment
  secret_name = "AZURE_STATIC_WEB_APPS_API_TOKEN"
  value       = azurerm_static_web_app.this.api_key
}

resource "github_actions_environment_variable" "insights_conn_str" {
  repository    = data.github_repository.this.name
  environment   = github_repository_environment.this.environment
  variable_name = "APPLICATIONINSIGHTS_CONNECTION_STRING"
  value         = var.insights_conn_str
}

resource "github_actions_environment_variable" "insights_proxy_url" {
  repository    = data.github_repository.this.name
  environment   = github_repository_environment.this.environment
  variable_name = "APPLICATIONINSIGHTS_PROXY_URL"
  value         = var.insights_proxy_url
}

resource "azurerm_monitor_metric_alert" "contact_form_failed" {
  name                = "bhs-${var.environment}-contact-form-failed"
  resource_group_name = var.resource_group_name
  description         = "The contact form errored."

  scopes      = [var.insights_id]
  severity    = 1
  frequency   = "PT5M"
  window_size = "PT15M"

  criteria {
    metric_namespace = "Microsoft.Insights/components"
    # The Functions host records a returned 500 as a success, so requests/failed misses it.
    metric_name = "requests/count"
    aggregation = "Count"
    operator    = "GreaterThan"
    threshold   = 0

    dimension {
      name     = "cloud/roleName"
      operator = "Include"
      values   = [azurerm_static_web_app.this.name]
    }

    dimension {
      name     = "request/resultCode"
      operator = "StartsWith"
      values   = ["5"]
    }
  }

  action {
    action_group_id = var.alert_action_group_id
  }
}
