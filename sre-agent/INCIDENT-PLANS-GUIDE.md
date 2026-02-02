# Azure SRE Agent - Incident Response Plans Configuration Guide

> **Note**: Azure SRE Agent requires manual input for each incident response plan. Copy the values below into the portal.

---

## Plan 1: High CPU Alert Response

### Filter Configuration

| Field | Value |
|-------|-------|
| **Incident type** | Default |
| **Priority** | P1, P2 |
| **Title contains** | `cpu` |
| **Impacted service** | App Service Plan |

### Autonomy Level

| Mode | Selected |
|------|----------|
| **Review** (semi-autonomous) | ✅ Yes |
| **Autonomous** | No |

### Custom Instructions (copy this entire block):

```
HIGH CPU ALERT RESPONSE PLAN

When CPU alert fires for App Service Plan asp-sre-agent-demo:

== STEP 1: GATHER DIAGNOSTIC CONTEXT ==

Collect the following information:
- Query recent deployments to app-sre-agent-demo-api-zqfptl (last 24 hours)
- Check Application Insights (appi-sre-agent-demo) for top requests by CPU consumption
- Analyze traffic patterns for unusual spikes using requests/count metric
- Review process-level CPU metrics from Azure Monitor
- Check if auto-scaling rules triggered (autoscale-sre-agent-demo-api)

== STEP 2: DETERMINE ROOT CAUSE ==

Investigate these possible causes in order:
1. Recent code deployment with performance regression
2. Traffic spike exceeding normal capacity
3. Inefficient code path or infinite loop
4. External dependency slowdown (PostgreSQL psql-sre-agent-demo-zqfptl)
5. Resource contention from other apps on same plan

== STEP 3: SUGGEST MITIGATION OPTIONS ==

Option A - Scale Out (AUTO-EXECUTE if conditions met):
- Condition: CPU > 80% for > 5 minutes AND no deployment in last 2 hours
- Action: Increase instance count from 1 to 2
- Command: az appservice plan update --name asp-sre-agent-demo --resource-group rg-sre-agent-demo --number-of-workers 2

Option B - Scale Up (REQUIRES APPROVAL):
- Action: Upgrade from P1v3 to P2v3 tier
- Estimated cost increase: ~$150/month

Option C - Rollback Deployment (REQUIRES APPROVAL):
- Condition: Deployment within last 2 hours correlates with CPU spike
- Action: Redeploy previous version

Option D - Restart App (REQUIRES APPROVAL):
- Action: Restart app instances to clear memory/thread issues
- Command: az webapp restart --name app-sre-agent-demo-api-zqfptl --resource-group rg-sre-agent-demo

== NOTIFICATIONS ==
- Create incident ticket: Yes
- Notify Teams channel: Yes
- Send email: Yes
```

---

## Plan 2: Error Rate Spike Response

### Filter Configuration

| Field | Value |
|-------|-------|
| **Incident type** | Default |
| **Priority** | P1, P2 |
| **Title contains** | `error` OR `5xx` OR `exception` |
| **Impacted service** | App Service |

### Autonomy Level

| Mode | Selected |
|------|----------|
| **Review** (semi-autonomous) | ✅ Yes |
| **Autonomous** | No |

### Custom Instructions (copy this entire block):

```
ERROR RATE SPIKE RESPONSE PLAN

When error rate alert fires for app-sre-agent-demo-api-zqfptl:

== STEP 1: GATHER ERROR DETAILS ==

Query Application Insights (appi-sre-agent-demo):
- Get exception types and stack traces from last 30 minutes
- Identify affected endpoints and their individual error rates
- Check requests/failed by operation name
- Analyze dependency failures:
  * PostgreSQL: psql-sre-agent-demo-zqfptl
  * External APIs if any

KQL Query to run:
```
exceptions
| where timestamp > ago(30m)
| summarize count() by type, outerMessage
| order by count_ desc
| take 10
```

Check correlation:
- Recent deployments (last 4 hours)
- Configuration changes
- Traffic pattern anomalies

== STEP 2: CATEGORIZE AND ANALYZE ERRORS ==

Possible root causes:
1. Application bug introduced in recent deployment
2. Database connectivity issues (check psql-sre-agent-demo-zqfptl status)
3. External API dependency failure
4. Configuration change causing failures
5. Resource exhaustion (memory, connections, threads)
6. Security attack attempts (check for unusual patterns)

== STEP 3: MITIGATION OPTIONS ==

Option A - Rollback Deployment (REQUIRES APPROVAL):
- Condition: Error spike correlates with deployment in last 4 hours
- Action: Redeploy previous known-good version
- Verify: Check deployment history in Azure Portal

Option B - Scale Database (REQUIRES APPROVAL):
- Condition: Database errors or connection timeouts detected
- Action: Scale psql-sre-agent-demo-zqfptl to higher SKU

Option C - Restart Services (REQUIRES APPROVAL):
- Action: Restart to clear transient connection/state issues
- Command: az webapp restart --name app-sre-agent-demo-api-zqfptl --resource-group rg-sre-agent-demo

Option D - Enable Circuit Breaker (MANUAL):
- For problematic external dependencies
- Fail fast instead of timeout

== NOTIFICATIONS ==
- Create incident ticket: Yes
- Page on-call: Yes (PagerDuty)
- Notify Teams channel: Yes
- Send email: Yes
```

---

## Plan 3: Memory Pressure Response

### Filter Configuration

| Field | Value |
|-------|-------|
| **Incident type** | Default |
| **Priority** | P2, P3 |
| **Title contains** | `memory` |
| **Impacted service** | App Service Plan |

### Autonomy Level

| Mode | Selected |
|------|----------|
| **Review** (semi-autonomous) | ✅ Yes |
| **Autonomous** | No |

### Custom Instructions (copy this entire block):

```
MEMORY PRESSURE RESPONSE PLAN

When memory alert fires for App Service Plan asp-sre-agent-demo:

== STEP 1: MEMORY DIAGNOSTICS ==

Collect metrics from Azure Monitor:
- Current memory percentage
- Memory trend over last 1 hour (growing = potential leak)
- GC collection frequency and duration
- Large object heap size

Check Application Insights (appi-sre-agent-demo):
- Process memory metrics
- performanceCounters where category == "Process"

Identify memory consumers:
- In-memory cache sizes
- Session state accumulation
- Large file uploads or downloads in progress

== STEP 2: IDENTIFY MEMORY ISSUE ==

Possible causes:
1. Memory leak in application code (growing trend over hours)
2. Cache growing unbounded (check Redis/in-memory caches)
3. Large file uploads consuming memory buffers
4. Session state accumulation
5. Inefficient data structures holding references

Leak detection heuristic:
- If memory grows >5% per hour consistently = likely leak
- If memory spikes then stabilizes = traffic-related

== STEP 3: MITIGATION OPTIONS ==

Option A - Scale Out (AUTO-EXECUTE if conditions met):
- Condition: Memory > 85% AND no leak pattern detected
- Action: Add instances to distribute memory load
- Command: az appservice plan update --name asp-sre-agent-demo --resource-group rg-sre-agent-demo --number-of-workers 2

Option B - Restart App (REQUIRES APPROVAL):
- Action: Graceful restart to clear memory
- Note: Will cause brief service interruption
- Command: az webapp restart --name app-sre-agent-demo-api-zqfptl --resource-group rg-sre-agent-demo

Option C - Clear Memory Leaks via API (if available):
- Endpoint: POST /api/memory-leak (DELETE method)
- This demo API has an endpoint to clear simulated leaks

Option D - Capture Memory Dump (MANUAL):
- For persistent issues, capture dump for analysis
- Create GitHub issue for engineering investigation

== NOTIFICATIONS ==
- Create incident ticket: No (unless escalated)
- Notify Teams channel: Yes
- Send email: No
```

---

## Plan 4: Availability Drop Response

### Filter Configuration

| Field | Value |
|-------|-------|
| **Incident type** | Major |
| **Priority** | P1 |
| **Title contains** | `availability` OR `down` OR `unhealthy` |
| **Impacted service** | Application Insights |

### Autonomy Level

| Mode | Selected |
|------|----------|
| **Review** (semi-autonomous) | ✅ Yes |
| **Autonomous** | No |

### Custom Instructions (copy this entire block):

```
AVAILABILITY DROP RESPONSE PLAN - PRIORITY 1

When availability drops below 99% for app-sre-agent-demo-api:

== STEP 1: IMMEDIATE DIAGNOSTICS ==

Check availability test results:
- Resource: webtest-health-sre-agent-demo
- Which test locations are failing? (Singapore, Hong Kong, Sydney)
- Is failure consistent or intermittent?

Direct health check:
- URL: https://app-sre-agent-demo-api-zqfptl.azurewebsites.net/api/health
- Expected: "Healthy" response with 200 status

Verify infrastructure:
- DNS resolution for app-sre-agent-demo-api-zqfptl.azurewebsites.net
- App Service status in Azure Portal (Running/Stopped/Error)
- Check for platform issues on Azure Status page

Check dependencies:
- PostgreSQL: psql-sre-agent-demo-zqfptl (connection status)
- Application Insights: any dependency failures logged

== STEP 2: IDENTIFY AVAILABILITY ISSUE ==

Root cause candidates (check in order):
1. App Service instance unhealthy (check instance health)
2. Database connectivity lost (check PostgreSQL status)
3. Network misconfiguration (NSG rules, VNet)
4. Certificate expiration (check SSL cert validity)
5. Regional Azure outage (check status.azure.com)
6. DNS issues (check resolution from multiple locations)

== STEP 3: MITIGATION OPTIONS ==

Option A - Restart App Service (AUTO-EXECUTE if conditions met):
- Condition: Health check failing AND dependencies (PostgreSQL) are healthy
- Action: Restart unhealthy instances
- Command: az webapp restart --name app-sre-agent-demo-api-zqfptl --resource-group rg-sre-agent-demo
- Verify: Wait 60 seconds, check health endpoint again

Option B - Check Azure Status (AUTO-EXECUTE):
- Query: https://status.azure.com
- If regional outage detected: Notify team, document incident
- No remediation possible for platform outages

Option C - Failover to Secondary Region (REQUIRES APPROVAL):
- Note: This demo does not have multi-region setup
- In production: Route traffic via Traffic Manager to secondary

Option D - Emergency Database Restart (REQUIRES APPROVAL):
- If PostgreSQL is the issue
- Command: az postgres flexible-server restart --name psql-sre-agent-demo-zqfptl --resource-group rg-sre-agent-demo

== NOTIFICATIONS ==
- Create incident ticket: Yes (P1)
- Page on-call: Yes (immediately)
- Notify Teams channel: Yes
- Send email: Yes
- Update status page: Yes
```

---

## Plan 5: PostgreSQL CPU High Response

### Filter Configuration

| Field | Value |
|-------|-------|
| **Incident type** | Default |
| **Priority** | P2, P3 |
| **Title contains** | `postgresql` OR `database` OR `cpu` |
| **Impacted service** | PostgreSQL Flexible Server |

### Autonomy Level

| Mode | Selected |
|------|----------|
| **Review** (semi-autonomous) | ✅ Yes |
| **Autonomous** | No |

### Custom Instructions (copy this entire block):

```
POSTGRESQL CPU HIGH RESPONSE PLAN

When CPU alert fires for psql-sre-agent-demo-zqfptl:

== STEP 1: DATABASE DIAGNOSTICS ==

Query Azure Monitor for PostgreSQL metrics:
- cpu_percent (current and trend)
- memory_percent
- active_connections
- connections_failed

Check Query Performance Insight:
- Top resource-consuming queries
- Long-running queries (> 5 seconds)
- Queries with high execution count

Analyze wait statistics:
- Lock waits
- IO waits
- CPU waits

Check for:
- Connection pool exhaustion
- Blocking queries or deadlocks
- Missing indexes on frequently queried tables

== STEP 2: IDENTIFY DATABASE BOTTLENECK ==

Possible causes:
1. Inefficient queries without proper indexes
2. Full table scans on large tables
3. Long-running transactions holding locks
4. Connection pool exhaustion from application
5. vCore limits being hit during peak load
6. Statistics out of date causing bad query plans

Demo-specific check:
- The slow-query endpoint (POST /api/slow-query) executes pg_sleep()
- If triggered, this will show as high wait time

== STEP 3: MITIGATION OPTIONS ==

Option A - Analyze Tables (AUTO-EXECUTE):
- Action: Refresh table statistics
- SQL: ANALYZE;
- This helps query planner make better decisions

Option B - Add Missing Indexes (REQUIRES REVIEW):
- Check Query Performance Insight recommendations
- Generate CREATE INDEX statements
- Review impact before applying

Option C - Scale Database (REQUIRES APPROVAL):
- Current SKU: B_Standard_B1ms (1 vCore, 2GB RAM)
- Scale to: B_Standard_B2s (2 vCores, 4GB RAM)
- Estimated cost increase: ~$30/month
- Command: az postgres flexible-server update --name psql-sre-agent-demo-zqfptl --resource-group rg-sre-agent-demo --sku-name Standard_B2s

Option D - Kill Long-Running Queries (REQUIRES APPROVAL):
- Identify PID of blocking queries
- SQL: SELECT pg_terminate_backend(pid);

Option E - Optimize Application Queries (MANUAL):
- Create GitHub issue for engineering team
- Include query plan and recommendations

== NOTIFICATIONS ==
- Create incident ticket: No (unless P1)
- Notify Teams channel: Yes
- Send email: No
```

---

## Quick Reference: Portal Navigation

1. **Open Azure Portal** → Search "SRE Agent"
2. **Select your agent** → **Incident Management** tab
3. **Click "Create response plan"** (or edit existing)
4. **Configure filters** from tables above
5. **Set autonomy level** (Review recommended for demo)
6. **Check "Add custom instructions"**
7. **Paste instructions** from code blocks above
8. **Click "Generate"** to let AI suggest tools
9. **Review and adjust tools** as needed
10. **Test with "Test incident response"** tab

---

## Testing Incident Response Plans

### Test Against Historical Incidents

1. In plan editor, go to **Test incident response** tab
2. Select an incident from the dropdown
3. Click **Run test**
4. Review agent's proposed actions (read-only mode)

### Trigger Demo Incidents

```bash
# Trigger CPU spike (will fire CPU alert after ~5 min)
curl -X POST "https://app-sre-agent-demo-api-zqfptl.azurewebsites.net/api/heavy-compute?durationSeconds=300&intensity=90"

# Trigger error burst (will fire error rate alert)
curl -X POST "https://app-sre-agent-demo-api-zqfptl.azurewebsites.net/api/error-burst?count=100"

# Trigger memory leak (will fire memory alert)
curl -X POST "https://app-sre-agent-demo-api-zqfptl.azurewebsites.net/api/memory-leak?allocationMb=100&iterations=10"

# Trigger slow database query
curl -X POST "https://app-sre-agent-demo-api-zqfptl.azurewebsites.net/api/slow-query?delaySeconds=30"

# Chaos mode - all issues at once
curl -X POST "https://app-sre-agent-demo-api-zqfptl.azurewebsites.net/api/chaos"
```

---

## Alert Rules Reference (Already Created)

| Alert Name | Metric | Threshold | Fires Plan |
|------------|--------|-----------|------------|
| alert-cpu-high-sre-agent-demo | CpuPercentage | > 80% | High CPU |
| alert-memory-high-sre-agent-demo | MemoryPercentage | > 85% | Memory Pressure |
| alert-error-rate-sre-agent-demo | Http5xx | > 10 | Error Rate Spike |
| alert-response-time-sre-agent-demo | HttpResponseTime | > 2s | (manual) |
| alert-postgresql-cpu-sre-agent-demo | cpu_percent | > 80% | PostgreSQL CPU |
| alert-availability-sre-agent-demo | availabilityPercentage | < 99% | Availability Drop |
