# Database Resources - Azure PostgreSQL Flexible Server

# Current Azure config for AAD admin
data "azurerm_client_config" "current" {}

# PostgreSQL Flexible Server (conditional)
resource "azurerm_postgresql_flexible_server" "main" {
  count                         = var.create_sql_database ? 1 : 0
  name                          = "psql-${local.resource_prefix}-${local.unique_suffix}"
  location                      = azurerm_resource_group.main.location
  resource_group_name           = azurerm_resource_group.main.name
  version                       = "16"
  administrator_login           = var.sql_admin_username
  administrator_password        = var.sql_admin_password
  zone                          = "1"
  storage_mb                    = 32768
  sku_name                      = "B_Standard_B1ms"
  backup_retention_days         = 7
  geo_redundant_backup_enabled  = false # Intentional - for availability demo
  public_network_access_enabled = true
  tags                          = local.common_tags

  authentication {
    active_directory_auth_enabled = true
    password_auth_enabled         = true
    tenant_id                     = data.azurerm_client_config.current.tenant_id
  }
}

# PostgreSQL Database (conditional)
resource "azurerm_postgresql_flexible_server_database" "main" {
  count     = var.create_sql_database ? 1 : 0
  name      = "sredemodb"
  server_id = azurerm_postgresql_flexible_server.main[0].id
  collation = "en_US.utf8"
  charset   = "utf8"
}

# PostgreSQL Firewall Rules (conditional)

# Allow Azure Services (required for App Service)
resource "azurerm_postgresql_flexible_server_firewall_rule" "azure_services" {
  count            = var.create_sql_database ? 1 : 0
  name             = "AllowAzureServices"
  server_id        = azurerm_postgresql_flexible_server.main[0].id
  start_ip_address = "0.0.0.0"
  end_ip_address   = "0.0.0.0"
}

# Intentionally insecure firewall rule for demo (conditional)
resource "azurerm_postgresql_flexible_server_firewall_rule" "allow_all" {
  count            = var.create_sql_database && var.create_security_gaps ? 1 : 0
  name             = "AllowAll-INSECURE"
  server_id        = azurerm_postgresql_flexible_server.main[0].id
  start_ip_address = "0.0.0.0"
  end_ip_address   = "255.255.255.255"
}

# Diagnostic settings for PostgreSQL (conditional)
resource "azurerm_monitor_diagnostic_setting" "postgresql" {
  count                      = var.create_sql_database ? 1 : 0
  name                       = "diag-psql-${local.resource_prefix}"
  target_resource_id         = azurerm_postgresql_flexible_server.main[0].id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.main.id

  enabled_log {
    category = "PostgreSQLLogs"
  }

  metric {
    category = "AllMetrics"
    enabled  = true
  }
}

# Outputs (conditional)
output "postgresql_server_name" {
  value = var.create_sql_database ? azurerm_postgresql_flexible_server.main[0].name : "N/A (PostgreSQL disabled)"
}

output "postgresql_server_fqdn" {
  value = var.create_sql_database ? azurerm_postgresql_flexible_server.main[0].fqdn : "N/A (PostgreSQL disabled)"
}

output "postgresql_database_name" {
  value = var.create_sql_database ? azurerm_postgresql_flexible_server_database.main[0].name : "N/A (PostgreSQL disabled)"
}

output "postgresql_connection_string" {
  value     = var.create_sql_database ? "Host=${azurerm_postgresql_flexible_server.main[0].fqdn};Database=${azurerm_postgresql_flexible_server_database.main[0].name};Username=${var.sql_admin_username};Password=${var.sql_admin_password};SSL Mode=Require;" : "N/A (PostgreSQL disabled)"
  sensitive = true
}
