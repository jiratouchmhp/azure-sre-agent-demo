# All Outputs Consolidated

output "summary" {
  value = <<-EOT
    ============================================
    Azure SRE Agent Demo - Deployment Summary
    ============================================

    Resource Group: ${azurerm_resource_group.main.name}
    Location: ${azurerm_resource_group.main.location}

    APPLICATION URLS:
    -----------------
    Frontend: https://${azurerm_linux_web_app.frontend.default_hostname}
    API: https://${azurerm_linux_web_app.api.default_hostname}
    Health Check: https://${azurerm_linux_web_app.api.default_hostname}/api/health

    DEMO TRIGGER ENDPOINTS:
    -----------------------
    CPU Spike: POST https://${azurerm_linux_web_app.api.default_hostname}/api/heavy-compute
    Memory Leak: POST https://${azurerm_linux_web_app.api.default_hostname}/api/memory-leak
    Slow Query: POST https://${azurerm_linux_web_app.api.default_hostname}/api/slow-query
    Error Burst: POST https://${azurerm_linux_web_app.api.default_hostname}/api/error-burst

    AZURE PORTAL LINKS:
    -------------------
    Resource Group: https://portal.azure.com/#@/resource${azurerm_resource_group.main.id}
    Application Insights: https://portal.azure.com/#@/resource${azurerm_application_insights.main.id}
    Log Analytics: https://portal.azure.com/#@/resource${azurerm_log_analytics_workspace.main.id}

    INTENTIONAL ISSUES FOR DEMO:
    ----------------------------
    Security Gaps Created: ${var.create_security_gaps}
    Oversized Resources Created: ${var.create_oversized_resources}

    ${var.create_security_gaps ? "⚠️  Security issues: HTTP allowed, public storage, PostgreSQL firewall open" : ""}
    ${var.create_oversized_resources ? "⚠️  Cost issues: Oversized App Service Plan, orphaned disk, idle storage" : ""}

    ============================================
  EOT
}
