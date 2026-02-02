variable "project_name" {
  type        = string
  default     = "sre-demo"
  description = "Project name used for resource naming"
}

variable "location" {
  type        = string
  default     = "eastus2"
  description = "Azure region for resources"
}

variable "environment" {
  type        = string
  default     = "demo"
  description = "Environment name"
}

variable "sql_admin_username" {
  type        = string
  default     = "sqladmin"
  description = "SQL Server admin username"
}

variable "sql_admin_password" {
  type        = string
  sensitive   = true
  description = "SQL Server admin password"
}

variable "app_service_sku" {
  type        = string
  default     = "S1"
  description = "App Service Plan SKU (S1 for Standard, allows scaling)"
}

variable "sql_database_sku" {
  type        = string
  default     = "Basic"
  description = "Azure SQL Database SKU"
}

variable "alert_email" {
  type        = string
  default     = ""
  description = "Email address for alert notifications"
}

variable "tags" {
  type = map(string)
  default = {
    environment = "demo"
    purpose     = "sre-agent-showcase"
    managed_by  = "terraform"
  }
  description = "Tags to apply to all resources"
}

# Intentional security gaps for demo
variable "create_security_gaps" {
  type        = bool
  default     = true
  description = "Create intentional security gaps for SRE Agent demo"
}

# Oversized resources for cost demo
variable "create_oversized_resources" {
  type        = bool
  default     = true
  description = "Create intentionally oversized resources for cost optimization demo"
}

# SQL Database (can be disabled if policy blocks it)
variable "create_sql_database" {
  type        = bool
  default     = true
  description = "Create Azure SQL Database (set to false if blocked by policy)"
}
