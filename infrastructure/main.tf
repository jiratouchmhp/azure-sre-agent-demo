# Azure SRE Agent Demo - Main Configuration

# Random string for unique resource names
resource "random_string" "unique" {
  length  = 6
  special = false
  upper   = false
}

# Resource Group
resource "azurerm_resource_group" "main" {
  name     = "rg-${var.project_name}"
  location = var.location
  tags     = var.tags
}

# Local values for consistent naming
locals {
  resource_prefix = var.project_name
  unique_suffix   = random_string.unique.result

  common_tags = merge(var.tags, {
    project = var.project_name
  })
}

# Outputs consolidated here for easy reference
output "resource_group_name" {
  value = azurerm_resource_group.main.name
}

output "resource_group_location" {
  value = azurerm_resource_group.main.location
}
