# Azure SRE Agent - Scheduled Tasks Configuration Guide

> **Note**: Azure SRE Agent requires manual input for each scheduled task. Copy the values below into the portal.

---

## Task 1: Weekly Security Audit

| Field | Value |
|-------|-------|
| **Name** | `Weekly Security Audit` |
| **Description** | `Comprehensive security compliance check against organizational standards` |
| **When should this task run?** | `Mondays at 9am UTC` |
| **How often should it run?** | `Weekly on Mondays at 9am UTC` |
| **Cron expression** | `0 9 * * 1` |

### Agent Instructions (copy this entire block):

```
Review all resources in resource group rg-sre-agent-demo for security compliance using organizational standards.

Specifically check:

1. NSG RULES - Check for overly permissive access:
   - Look for rules allowing 0.0.0.0/0 on sensitive ports (22, 3389, 1433, 5432, 8080-8090)
   - Resource: nsg-app-sre-agent-demo

2. POSTGRESQL FIREWALL - Check for public access:
   - Look for firewall rules allowing 0.0.0.0 - 255.255.255.255
   - Resource: psql-sre-agent-demo-zqfptl

3. APP SERVICE HTTPS - Check if HTTPS is enforced:
   - Verify https_only setting is true
   - Resource: app-sre-agent-demo-api-zqfptl

4. MANAGED IDENTITY - Check if apps use Managed Identity:
   - Verify system-assigned identity is enabled
   - Resources: app-sre-agent-demo-api-zqfptl, app-sre-agent-demo-frontend-zqfptl

Generate a report with findings categorized by severity:
- CRITICAL: Open database firewall (0.0.0.0/0), public storage access
- HIGH: HTTP allowed (HTTPS not enforced), overly permissive NSG rules (8080-8090)
- MEDIUM: Missing managed identity usage
- LOW: Missing compliance tags

Output format: Markdown report with table of findings, risk level, and remediation steps.
```

---

## Task 2: Weekly Cost Review

| Field | Value |
|-------|-------|
| **Name** | `Weekly Cost Review` |
| **Description** | `Identify cost optimization opportunities and waste` |
| **When should this task run?** | `Fridays at 2pm UTC` |
| **How often should it run?** | `Weekly on Fridays at 2pm UTC` |
| **Cron expression** | `0 14 * * 5` |

### Agent Instructions (copy this entire block):

```
Analyze resource utilization and costs in resource group rg-sre-agent-demo.

Look for these cost optimization opportunities:

1. UNDERUTILIZED RESOURCES:
   - Find resources with less than 20% average utilization over past 7 days
   - Check CPU, memory, and storage metrics

2. UNATTACHED MANAGED DISKS:
   - Resource: disk-orphaned-sre-agent-demo (256GB Premium SSD)
   - This disk is intentionally unattached for demo
   - Estimated waste: ~$35/month

3. OVERSIZED APP SERVICE PLANS:
   - Resource: asp-sre-agent-demo-oversized (P2v3 tier)
   - This plan has no apps assigned
   - Estimated waste: ~$300/month

4. DATABASE RIGHT-SIZING:
   - Resource: psql-sre-agent-demo-zqfptl
   - Check if current SKU (B_Standard_B1ms) matches actual usage

5. IDLE RESOURCES:
   - Check for resources with no activity in last 30 days

Calculate potential monthly savings for each finding.

Output format: Markdown report with:
- Summary table of findings
- Estimated monthly savings per item
- Total potential savings
- Prioritized recommendations (highest savings first)
```

---

## Task 3: Daily Performance Review

| Field | Value |
|-------|-------|
| **Name** | `Daily Performance Review` |
| **Description** | `Check SLO compliance and performance trends` |
| **When should this task run?** | `Daily at 6am UTC` |
| **How often should it run?** | `Every day at 6am UTC` |
| **Cron expression** | `0 6 * * *` |

### Agent Instructions (copy this entire block):

```
Query Application Insights and Azure Monitor for the past 24 hours.

Check SLO compliance against these targets:

1. AVAILABILITY (Target: 99.5%)
   - Query: availabilityResults/availabilityPercentage
   - Resource: appi-sre-agent-demo
   - Alert if: below 99%

2. RESPONSE TIME (Target: P95 < 500ms)
   - Query: requests/duration percentile 95
   - Resource: app-sre-agent-demo-api-zqfptl
   - Alert if: P95 exceeds 1000ms

3. ERROR RATE (Target: < 0.1%)
   - Query: requests/failed percentage
   - Resource: app-sre-agent-demo-api-zqfptl
   - Alert if: exceeds 1%

4. ANOMALY DETECTION
   - Compare current metrics against 7-day rolling average
   - Flag deviations greater than 2 standard deviations

Health check endpoint: https://app-sre-agent-demo-api-zqfptl.azurewebsites.net/api/health

Output format: Brief summary (only alert if issues found)
- Current values vs targets
- Trend direction (improving/degrading/stable)
- Only notify if SLO breach detected
```

---

## Task 4: Weekly Availability Audit

| Field | Value |
|-------|-------|
| **Name** | `Weekly Availability Audit` |
| **Description** | `Verify resilience and disaster recovery readiness` |
| **When should this task run?** | `Wednesdays at 9am UTC` |
| **How often should it run?** | `Weekly on Wednesdays at 9am UTC` |
| **Cron expression** | `0 9 * * 3` |

### Agent Instructions (copy this entire block):

```
Audit all resources in rg-sre-agent-demo for availability and resilience.

Check these availability concerns:

1. DATABASE BACKUP REDUNDANCY:
   - Resource: psql-sre-agent-demo-zqfptl
   - Check: geo_redundant_backup_enabled setting
   - Expected finding: Currently disabled (intentional for demo)
   - Risk: Data loss in regional outage

2. APP SERVICE INSTANCES:
   - Resource: asp-sre-agent-demo
   - Check: worker_count setting
   - Expected finding: Single instance (1)
   - Risk: No redundancy, single point of failure

3. AVAILABILITY TESTS:
   - Resource: webtest-health-sre-agent-demo
   - Check: Test is enabled and passing
   - Endpoint: https://app-sre-agent-demo-api-zqfptl.azurewebsites.net/api/health

4. HEALTH PROBES:
   - Check: health_check_path configured on App Service
   - Expected: /api/health

5. SINGLE POINTS OF FAILURE:
   - Identify components without redundancy
   - Database: single instance, no read replicas
   - App Service: single instance

Generate a RESILIENCE SCORECARD:

| Component | Redundancy | Backup | Health Check | Score |
|-----------|------------|--------|--------------|-------|
| API App   | ❌ Single  | N/A    | ✅ Yes       | 2/3   |
| PostgreSQL| ❌ Single  | ❌ LRS | N/A          | 0/2   |
| Frontend  | ❌ Single  | N/A    | ❌ No        | 0/2   |

Overall Risk Level: HIGH (multiple single points of failure)

Output format: Markdown resilience scorecard with risk assessment
```

---

## Quick Reference: Portal Navigation

1. **Open Azure Portal** → Search "SRE Agent"
2. **Select your agent** → **Scheduled Tasks** tab
3. **Click "Create scheduled task"**
4. **Fill in fields** from tables above
5. **Copy Agent Instructions** into the instructions field
6. **Click "Create scheduled task"**

---

## Demo Resources Reference

| Resource | Type | Purpose |
|----------|------|---------|
| `rg-sre-agent-demo` | Resource Group | Main container |
| `app-sre-agent-demo-api-zqfptl` | App Service | Backend API |
| `app-sre-agent-demo-frontend-zqfptl` | App Service | Frontend |
| `asp-sre-agent-demo` | App Service Plan | Main plan (P1v3) |
| `asp-sre-agent-demo-oversized` | App Service Plan | Idle P2v3 (cost demo) |
| `psql-sre-agent-demo-zqfptl` | PostgreSQL | Database |
| `disk-orphaned-sre-agent-demo` | Managed Disk | Unattached (cost demo) |
| `appi-sre-agent-demo` | Application Insights | Monitoring |
| `law-sre-agent-demo` | Log Analytics | Logs |
| `nsg-app-sre-agent-demo` | NSG | Network security |

---

## Intentional Issues for Demo Discovery

| Issue | Resource | Severity | Expected Finding |
|-------|----------|----------|------------------|
| PostgreSQL firewall open | `psql-sre-agent-demo-zqfptl` | CRITICAL | 0.0.0.0 - 255.255.255.255 |
| NSG overly permissive | `nsg-app-sre-agent-demo` | HIGH | Ports 8080-8090 open |
| HTTP allowed | `app-sre-agent-demo-api-zqfptl` | HIGH | https_only = false |
| Unattached disk | `disk-orphaned-sre-agent-demo` | MEDIUM | 256GB Premium (~$35/mo) |
| Oversized plan | `asp-sre-agent-demo-oversized` | MEDIUM | P2v3 unused (~$300/mo) |
| Single instance | `asp-sre-agent-demo` | MEDIUM | worker_count = 1 |
| No geo-backup | `psql-sre-agent-demo-zqfptl` | MEDIUM | geo_redundant = false |
