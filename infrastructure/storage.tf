# Storage Resources
# Note: Storage containers and diagnostics requiring key-based auth are disabled
# due to Azure policy restrictions on this subscription

# Variable to control storage creation (can be disabled if blocked by policy)
locals {
  create_storage = false # Disabled - Azure policy blocks key-based authentication
}

# Primary Storage Account (conditional)
resource "azurerm_storage_account" "main" {
  count                           = local.create_storage ? 1 : 0
  name                            = "st${replace(local.resource_prefix, "-", "")}${local.unique_suffix}"
  location                        = azurerm_resource_group.main.location
  resource_group_name             = azurerm_resource_group.main.name
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  min_tls_version                 = "TLS1_2"
  shared_access_key_enabled       = true
  default_to_oauth_authentication = false
  tags                            = local.common_tags

  allow_nested_items_to_be_public = var.create_security_gaps
  public_network_access_enabled   = true
  https_traffic_only_enabled      = !var.create_security_gaps

  blob_properties {
    versioning_enabled = false

    delete_retention_policy {
      days = 7
    }

    container_delete_retention_policy {
      days = 7
    }
  }
}

# Blob container for app assets (conditional)
resource "azurerm_storage_container" "assets" {
  count                 = local.create_storage ? 1 : 0
  name                  = "assets"
  storage_account_name  = azurerm_storage_account.main[0].name
  container_access_type = var.create_security_gaps ? "blob" : "private"
}

# Blob container for logs (conditional)
resource "azurerm_storage_container" "logs" {
  count                 = local.create_storage ? 1 : 0
  name                  = "logs"
  storage_account_name  = azurerm_storage_account.main[0].name
  container_access_type = "private"
}

# Idle storage account for cost demo (disabled)
resource "azurerm_storage_account" "idle" {
  count                           = local.create_storage && var.create_oversized_resources ? 1 : 0
  name                            = "stidle${local.unique_suffix}"
  location                        = azurerm_resource_group.main.location
  resource_group_name             = azurerm_resource_group.main.name
  account_tier                    = "Premium"
  account_kind                    = "BlockBlobStorage"
  account_replication_type        = "LRS"
  shared_access_key_enabled       = true
  default_to_oauth_authentication = false
  tags = merge(local.common_tags, {
    demo_purpose = "cost-optimization-demo"
    note         = "Intentionally idle storage for SRE Agent cost review"
  })
}

# Unattached managed disk for cost demo
resource "azurerm_managed_disk" "orphaned" {
  count                = var.create_oversized_resources ? 1 : 0
  name                 = "disk-orphaned-${local.resource_prefix}"
  location             = azurerm_resource_group.main.location
  resource_group_name  = azurerm_resource_group.main.name
  storage_account_type = "Premium_LRS"
  create_option        = "Empty"
  disk_size_gb         = 256
  tags = merge(local.common_tags, {
    demo_purpose = "cost-optimization-demo"
    note         = "Unattached disk for SRE Agent cost review"
  })
}

# Diagnostic settings for storage (conditional)
resource "azurerm_monitor_diagnostic_setting" "storage" {
  count                      = local.create_storage ? 1 : 0
  name                       = "diag-${azurerm_storage_account.main[0].name}"
  target_resource_id         = "${azurerm_storage_account.main[0].id}/blobServices/default"
  log_analytics_workspace_id = azurerm_log_analytics_workspace.main.id

  enabled_log {
    category = "StorageRead"
  }

  enabled_log {
    category = "StorageWrite"
  }

  enabled_log {
    category = "StorageDelete"
  }

  metric {
    category = "Transaction"
    enabled  = true
  }

  metric {
    category = "Capacity"
    enabled  = true
  }
}

# Outputs
output "storage_account_name" {
  value = local.create_storage ? azurerm_storage_account.main[0].name : "N/A (storage disabled)"
}

output "storage_account_primary_endpoint" {
  value = local.create_storage ? azurerm_storage_account.main[0].primary_blob_endpoint : "N/A (storage disabled)"
}

output "storage_account_connection_string" {
  value     = local.create_storage ? azurerm_storage_account.main[0].primary_connection_string : "N/A (storage disabled)"
  sensitive = true
}
