# Compute Resources - App Service

# App Service Plan
resource "azurerm_service_plan" "main" {
  name                = "asp-${local.resource_prefix}"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  os_type             = "Linux"
  sku_name            = var.app_service_sku
  tags                = local.common_tags

  # For demo: allow auto-scaling
  worker_count = 1
}

# Oversized App Service Plan for cost demo
resource "azurerm_service_plan" "oversized" {
  count               = var.create_oversized_resources ? 1 : 0
  name                = "asp-${local.resource_prefix}-oversized"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  os_type             = "Linux"
  sku_name            = "P2v3" # Premium - intentionally oversized
  tags = merge(local.common_tags, {
    demo_purpose = "cost-optimization-demo"
    note         = "Intentionally oversized for SRE Agent cost review"
  })
}

# Backend API App Service
resource "azurerm_linux_web_app" "api" {
  name                = "app-${local.resource_prefix}-api-${local.unique_suffix}"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  service_plan_id     = azurerm_service_plan.main.id
  tags                = local.common_tags

  # HTTPS only (but can be toggled for security demo)
  https_only = !var.create_security_gaps

  site_config {
    always_on = var.app_service_sku != "F1" # Not supported in Free tier

    application_stack {
      dotnet_version = "8.0"
    }

    health_check_path = "/api/health"
  }

  app_settings = {
    "APPLICATIONINSIGHTS_CONNECTION_STRING"      = azurerm_application_insights.main.connection_string
    "ApplicationInsightsAgent_EXTENSION_VERSION" = "~3"
    "ASPNETCORE_ENVIRONMENT"                     = "Production"
    "POSTGRESQL_CONNECTION_STRING"               = var.create_sql_database ? "Host=${azurerm_postgresql_flexible_server.main[0].fqdn};Database=${azurerm_postgresql_flexible_server_database.main[0].name};Username=${var.sql_admin_username};Password=${var.sql_admin_password};SSL Mode=Require;" : ""
  }

  identity {
    type = "SystemAssigned"
  }

  logs {
    detailed_error_messages = true
    failed_request_tracing  = true

    http_logs {
      file_system {
        retention_in_days = 7
        retention_in_mb   = 35
      }
    }

    application_logs {
      file_system_level = "Information"
    }
  }
}

# Frontend Web App
resource "azurerm_linux_web_app" "frontend" {
  name                = "app-${local.resource_prefix}-frontend-${local.unique_suffix}"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  service_plan_id     = azurerm_service_plan.main.id
  tags                = local.common_tags

  https_only = !var.create_security_gaps

  site_config {
    always_on = var.app_service_sku != "F1" # Not supported in Free tier

    application_stack {
      node_version = "20-lts"
    }
  }

  app_settings = {
    "APPLICATIONINSIGHTS_CONNECTION_STRING" = azurerm_application_insights.main.connection_string
    "API_BASE_URL"                          = "https://${azurerm_linux_web_app.api.default_hostname}"
    "WEBSITE_NODE_DEFAULT_VERSION"          = "~20"
  }

  identity {
    type = "SystemAssigned"
  }
}

# Autoscale settings for reactive demo (not supported in Free tier)
resource "azurerm_monitor_autoscale_setting" "api" {
  count               = var.app_service_sku != "F1" ? 1 : 0
  name                = "autoscale-${local.resource_prefix}-api"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  target_resource_id  = azurerm_service_plan.main.id
  tags                = local.common_tags

  profile {
    name = "default"

    capacity {
      default = 1
      minimum = 1
      maximum = 5
    }

    # Scale out on high CPU
    rule {
      metric_trigger {
        metric_name        = "CpuPercentage"
        metric_resource_id = azurerm_service_plan.main.id
        time_grain         = "PT1M"
        statistic          = "Average"
        time_window        = "PT5M"
        time_aggregation   = "Average"
        operator           = "GreaterThan"
        threshold          = 70
      }

      scale_action {
        direction = "Increase"
        type      = "ChangeCount"
        value     = "1"
        cooldown  = "PT5M"
      }
    }

    # Scale in on low CPU
    rule {
      metric_trigger {
        metric_name        = "CpuPercentage"
        metric_resource_id = azurerm_service_plan.main.id
        time_grain         = "PT1M"
        statistic          = "Average"
        time_window        = "PT10M"
        time_aggregation   = "Average"
        operator           = "LessThan"
        threshold          = 30
      }

      scale_action {
        direction = "Decrease"
        type      = "ChangeCount"
        value     = "1"
        cooldown  = "PT10M"
      }
    }

    # Scale out on high memory
    rule {
      metric_trigger {
        metric_name        = "MemoryPercentage"
        metric_resource_id = azurerm_service_plan.main.id
        time_grain         = "PT1M"
        statistic          = "Average"
        time_window        = "PT5M"
        time_aggregation   = "Average"
        operator           = "GreaterThan"
        threshold          = 80
      }

      scale_action {
        direction = "Increase"
        type      = "ChangeCount"
        value     = "1"
        cooldown  = "PT5M"
      }
    }
  }

  notification {
    email {
      send_to_subscription_administrator    = false
      send_to_subscription_co_administrator = false
      custom_emails                         = var.alert_email != "" ? [var.alert_email] : []
    }
  }
}

# Outputs
output "api_app_name" {
  value = azurerm_linux_web_app.api.name
}

output "api_app_url" {
  value = "https://${azurerm_linux_web_app.api.default_hostname}"
}

output "frontend_app_name" {
  value = azurerm_linux_web_app.frontend.name
}

output "frontend_app_url" {
  value = "https://${azurerm_linux_web_app.frontend.default_hostname}"
}

output "api_identity_principal_id" {
  value = azurerm_linux_web_app.api.identity[0].principal_id
}
