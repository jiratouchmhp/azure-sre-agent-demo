# Azure SRE Agent Demo

> A hands-on demo environment showcasing Azure SRE Agent's **proactive** and **reactive** capabilities for customer presentations.

---

## Table of Contents

- [What's Included](#whats-included)
- [Architecture](#architecture)
- [Prerequisites](#prerequisites)
- [Quick Start (5 minutes)](#quick-start-5-minutes)
- [Demo Guide](#demo-guide)
- [Triggering Incidents](#triggering-incidents)
- [API Reference](#api-reference)
- [Project Structure](#project-structure)
- [Costs & Cleanup](#costs--cleanup)
- [Troubleshooting](#troubleshooting)

---

## What's Included

| Component | Description |
|-----------|-------------|
| **Multi-tier App** | React frontend + .NET 8 API + PostgreSQL database |
| **Monitoring Stack** | Azure Monitor, Application Insights, Log Analytics |
| **Security Gaps** | Intentional issues for SRE Agent to detect |
| **Cost Waste** | Oversized resources for cost optimization demos |
| **Demo Triggers** | API endpoints to simulate incidents in real-time |
| **SRE Agent Configs** | Ready-to-use scheduled checks and incident plans |

---

## Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                    Azure SRE Agent Demo                         │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│  ┌──────────────┐    ┌──────────────┐    ┌──────────────┐       │
│  │   Frontend   │───▶│   Backend    │───▶│  PostgreSQL  │       │
│  │  (App Svc)   │    │  (App Svc)   │    │   Flexible   │       │
│  └──────────────┘    └──────────────┘    └──────────────┘       │
│         │                   │                   │               │
│         └───────────────────┼───────────────────┘               │
│                             ▼                                   │
│                  ┌──────────────────┐                           │
│                  │  Azure Monitor   │                           │
│                  │  App Insights    │                           │
│                  │  Log Analytics   │                           │
│                  └────────┬─────────┘                           │
│                           │                                     │
│                           ▼                                     │
│                  ┌──────────────────┐                           │
│                  │  Azure SRE Agent │                           │
│                  │  ┌────────────┐  │                           │
│                  │  │ Proactive  │  │◀── Scheduled Checks       │ 
│                  │  └────────────┘  │                           │
│                  │  ┌────────────┐  │                           │
│                  │  │ Reactive   │  │◀── Alert Triggers         │ 
│                  │  └────────────┘  │                           │
│                  └──────────────────┘                           │
│                                                                 │
└─────────────────────────────────────────────────────────────────┘
```

---

## Prerequisites

Before you begin, ensure you have:

| Tool | Version | Installation |
|------|---------|--------------|
| Azure CLI | 2.50+ | [Install Guide](https://docs.microsoft.com/en-us/cli/azure/install-azure-cli) |
| Terraform | 1.5+ | [Download](https://www.terraform.io/downloads.html) |
| .NET SDK | 8.0 | [Download](https://dotnet.microsoft.com/download) |
| Node.js | 20 LTS | [Download](https://nodejs.org/) |

**Azure Requirements:**
- Azure subscription with **Contributor** access
- Resource providers registered: `Microsoft.Web`, `Microsoft.Sql`, `Microsoft.Insights`

**Verify your setup:**
```bash
az --version          # Should show 2.50+
terraform --version   # Should show 1.5+
dotnet --version      # Should show 8.x
node --version        # Should show 20.x
```

---

## Quick Start (5 minutes)

### Step 1: Clone & Deploy

```bash
# Clone the repository
git clone <repo-url>
cd azure-sre-demo

# Make scripts executable
chmod +x scripts/*.sh

# Run the deployment (follow the prompts)
./scripts/deploy.sh
```

The script will:
1. Verify all prerequisites
2. Prompt you to login to Azure
3. Create `terraform.tfvars` with your configuration
4. Deploy all Azure infrastructure (~10 minutes)
5. Build and deploy the backend API
6. Build and deploy the frontend

**After deployment, you'll see:**
```
========================================
       Deployment Complete!
========================================

Frontend URL: https://frontend-xxx.azurewebsites.net
API URL: https://api-xxx.azurewebsites.net
API Swagger: https://api-xxx.azurewebsites.net/
```

### Step 2: Verify Deployment

```bash
# Check API health
curl https://<your-api-url>/api/health

# Open frontend in browser
open https://<your-frontend-url>
```

### Step 3: Configure Azure SRE Agent

1. Open **Azure Portal** > Search for **SRE Agent** (Preview)
2. Click **Create new agent**
3. Grant the agent **Reader** access to `rg-sre-demo` resource group
4. Upload organizational standards:
   - Navigate to **Standards** > **Upload**
   - Select `sre-agent/org-standards.md`
5. Configure scheduled tasks using `sre-agent/SCHEDULED-TASKS-GUIDE.md`
6. Configure incident plans using `sre-agent/INCIDENT-PLANS-GUIDE.md`

---

## Demo Guide

### Recommended Demo Flow (45 min)

| Phase | Duration | What to Show |
|-------|----------|--------------|
| **1. Opening** | 5 min | Architecture diagram, frontend dashboard, healthy state |
| **2. Proactive Demo** | 15 min | Security audit, cost review, findings exploration |
| **3. Reactive Demo** | 15 min | Trigger incidents, watch alerts, RCA timeline |
| **4. Q&A** | 10 min | Customer exploration, use case discussion |

### Phase 1: Opening (5 min)

1. Show the architecture diagram above
2. Open the frontend dashboard URL
3. Verify all systems show healthy status
4. Explain the multi-tier application setup

### Phase 2: Proactive Demo (15 min)

**What SRE Agent will find:**

| Scenario | Findings | Where to Look |
|----------|----------|---------------|
| **Security Audit** | Open SQL firewall, HTTP allowed, public storage | NSGs, SQL Server, Storage |
| **Cost Review** | Oversized App Service, orphaned disk | App Service Plan, Managed Disk |
| **Availability Audit** | Missing geo-redundancy | SQL, Storage, App Service |

**Steps:**
1. Open SRE Agent in Azure Portal
2. Show scheduled task configuration
3. Run security audit manually
4. Review findings (security gaps planted in demo)
5. Run cost review and show savings recommendations

### Phase 3: Reactive Demo (15 min)

1. Open Azure Monitor in a separate browser tab
2. Trigger CPU spike from dashboard or CLI
3. Watch alert fire → SRE Agent responds
4. Review RCA timeline
5. Trigger error burst
6. Show Application Insights analysis

---

## Triggering Incidents

### Interactive Trigger Menu (Recommended)

```bash
./scripts/trigger-scenarios.sh
```

This shows an interactive menu:
```
Choose a scenario to trigger:

  1) CPU Spike (30 seconds, 85% intensity)
  2) Memory Leak (250MB allocation)
  3) Slow Database Query (10 second delay)
  4) Error Burst (50 errors)
  5) Chaos Mode (CPU + Memory + Errors)

  6) Clear Memory Leaks
  7) Check Health Status
  8) View Current Metrics

  0) Exit
```

### Direct API Calls

| Scenario | Command |
|----------|---------|
| **CPU Spike** | `curl -X POST "https://<api-url>/api/heavy-compute?durationSeconds=30&intensity=85"` |
| **Memory Leak** | `curl -X POST "https://<api-url>/api/memory-leak?allocationMb=50&iterations=5"` |
| **Slow Query** | `curl -X POST "https://<api-url>/api/slow-query?delaySeconds=10"` |
| **Error Burst** | `curl -X POST "https://<api-url>/api/error-burst?count=50"` |
| **Chaos Mode** | `curl -X POST "https://<api-url>/api/chaos"` |
| **Clear Memory** | `curl -X DELETE "https://<api-url>/api/memory-leak"` |

---

## API Reference

| Method | Endpoint | Description |
|--------|----------|-------------|
| `GET` | `/api/health` | Health check |
| `GET` | `/api/health/ready` | Readiness check (includes DB) |
| `GET` | `/api/health/live` | Liveness check |
| `GET` | `/api/metrics` | Current system metrics |
| `GET` | `/api/products` | Sample data (normal operation) |
| `POST` | `/api/heavy-compute` | Trigger CPU spike |
| `POST` | `/api/memory-leak` | Trigger memory leak |
| `DELETE` | `/api/memory-leak` | Clear memory leaks |
| `POST` | `/api/slow-query` | Trigger slow DB query |
| `POST` | `/api/error-burst` | Generate errors |
| `POST` | `/api/chaos` | Trigger multiple issues |

**Swagger UI:** Available at the API root URL (`https://<api-url>/`)

---

## Project Structure

```
azure-sre-demo/
├── README.md                 # This file
│
├── infrastructure/           # Terraform IaC
│   ├── main.tf              # Resource group, locals
│   ├── providers.tf         # Azure provider config
│   ├── variables.tf         # Input variables
│   ├── networking.tf        # VNet, NSG
│   ├── compute.tf           # App Service
│   ├── database.tf          # PostgreSQL Flexible Server
│   ├── storage.tf           # Storage accounts
│   ├── monitoring.tf        # Monitoring stack
│   └── outputs.tf           # Output values
│
├── app/
│   ├── frontend/            # React dashboard
│   │   ├── src/
│   │   ├── package.json
│   │   └── Dockerfile
│   └── backend/             # .NET 8 API
│       ├── src/
│       │   ├── Controllers/
│       │   └── Services/
│       ├── SreDemo.Api.csproj
│       └── Dockerfile
│
├── sre-agent/               # SRE Agent configuration
│   ├── org-standards.md          # Organizational standards
│   ├── SCHEDULED-TASKS-GUIDE.md  # Scheduled task setup
│   └── INCIDENT-PLANS-GUIDE.md   # Incident response setup
│
└── scripts/
    ├── deploy.sh            # Full deployment script
    ├── trigger-scenarios.sh # Interactive demo triggers
    └── cleanup.sh           # Resource cleanup
```

---

## Costs & Cleanup

### Estimated Monthly Costs

| Resource | SKU | Est. Monthly |
|----------|-----|--------------|
| App Service Plan | S1 | ~$70 |
| App Service Plan (oversized) | P2v3 | ~$300 |
| PostgreSQL Flexible | Burstable B1ms | ~$15 |
| Storage Account | Standard | ~$2 |
| Storage Account (idle) | Premium | ~$20 |
| Managed Disk (orphaned) | Premium 256GB | ~$35 |
| Log Analytics | Pay-as-you-go | ~$10 |
| Application Insights | Pay-as-you-go | ~$5 |
| **Total** | | **~$460/month** |

> **Important:** Tear down after demos to minimize costs!

### Cleanup

```bash
# Option 1: Use cleanup script (recommended)
./scripts/cleanup.sh

# Option 2: Manual Terraform destroy
cd infrastructure
terraform destroy
```

---

## Troubleshooting

### Common Issues

<details>
<summary><b>API not responding</b></summary>

1. Check App Service is running:
   ```bash
   az webapp show --name <app-name> --resource-group rg-sre-demo --query state
   ```
2. View App Service logs:
   ```bash
   az webapp log tail --name <app-name> --resource-group rg-sre-demo
   ```
3. Check Application Insights for errors
</details>

<details>
<summary><b>Terraform errors</b></summary>

1. Verify Azure login:
   ```bash
   az account show
   ```
2. Check subscription permissions
3. Ensure resource providers are registered:
   ```bash
   az provider register --namespace Microsoft.Web
   az provider register --namespace Microsoft.DBforPostgreSQL
   az provider register --namespace Microsoft.Insights
   ```
</details>

<details>
<summary><b>Alerts not firing</b></summary>

1. Verify alert rules are enabled in Azure Monitor
2. Check action group is configured with valid email
3. Ensure threshold values are appropriate for the triggered scenario
4. Wait 5-10 minutes for metrics to propagate
</details>

<details>
<summary><b>Frontend can't connect to API</b></summary>

1. Verify CORS is configured on the API
2. Check the API URL in frontend environment variables
3. Ensure both App Services are running
</details>

### Getting Help

- Check `terraform output` for deployed resource URLs
- View Application Insights for detailed telemetry
- Use Azure Portal > Activity Log for deployment issues

---

## Intentional Issues (For Demo)

This demo environment includes intentional issues for SRE Agent to detect:

### Security Gaps
- NSG rule allowing traffic on ports 8080-8090
- SQL firewall rule: 0.0.0.0 - 255.255.255.255
- Storage account with public blob access
- HTTP traffic allowed (HTTPS not enforced)

### Cost Issues
- Oversized App Service Plan (P2v3)
- Unattached 256GB Premium managed disk
- Idle Premium storage account

### Availability Issues
- Storage using LRS instead of GRS
- Single App Service instance
- Database without geo-redundancy

---

## Manual Deployment (Alternative)

If you prefer step-by-step manual deployment:

```bash
# 1. Login to Azure
az login

# 2. Deploy infrastructure
cd infrastructure
terraform init
terraform plan
terraform apply

# 3. Get output values
API_APP=$(terraform output -raw api_app_name)
FRONTEND_APP=$(terraform output -raw frontend_app_name)

# 4. Build and deploy backend
cd ../app/backend
dotnet publish -c Release -o ./publish
cd publish && zip -r ../deploy.zip . && cd ..
az webapp deployment source config-zip \
  --resource-group rg-sre-demo \
  --name $API_APP \
  --src deploy.zip

# 5. Build and deploy frontend  
cd ../frontend
npm install && npm run build
cd dist && zip -r ../deploy.zip . && cd ..
az webapp deployment source config-zip \
  --resource-group rg-sre-demo \
  --name $FRONTEND_APP \
  --src deploy.zip
```

---

## License

MIT License - For demonstration purposes

---

**Questions?** Contact your Microsoft account team or refer to [Azure SRE Agent documentation](https://learn.microsoft.com/en-us/azure/sre-agent/).
