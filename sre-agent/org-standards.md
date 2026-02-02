# Demo Organization SRE Standards

This document defines the organizational standards that Azure SRE Agent will use to evaluate resources during scheduled compliance checks.

---

## 1. Security Requirements

### 1.1 Network Security
- **NSG Rules**: No inbound rules should allow unrestricted access (0.0.0.0/0) on sensitive ports
- **Sensitive Ports**: 22 (SSH), 3389 (RDP), 1433 (SQL), 3306 (MySQL), 5432 (PostgreSQL)
- **HTTP Traffic**: All production web applications must enforce HTTPS-only

### 1.2 SQL Database Security
- **Firewall Rules**: SQL Server must not have firewall rules allowing 0.0.0.0/0 - 255.255.255.255
- **TLS Version**: Minimum TLS version must be 1.2
- **AAD Authentication**: Azure Active Directory authentication should be enabled
- **Auditing**: Database auditing must be enabled and logs sent to Log Analytics

### 1.3 Storage Security
- **HTTPS Only**: All storage accounts must have HTTPS-only traffic enabled
- **Public Access**: Blob public access should be disabled unless explicitly required
- **TLS Version**: Minimum TLS version must be 1.2
- **Soft Delete**: Blob soft delete must be enabled with minimum 7-day retention

### 1.4 Identity & Access
- **Managed Identity**: Applications should use Managed Identity instead of connection strings with credentials
- **Key Vault**: Secrets should be stored in Azure Key Vault, not in app settings

---

## 2. Cost Thresholds

### 2.1 Resource Utilization
- **Alert Threshold**: Flag resources with less than 20% average utilization over 7 days
- **Review Threshold**: Flag resources with less than 40% average utilization for manual review

### 2.2 Idle Resources
- **Storage Accounts**: Flag storage accounts with no read/write operations in the last 30 days
- **Unattached Disks**: All unattached managed disks should be flagged for review
- **Stopped VMs**: VMs stopped for more than 7 days should be flagged (still incur disk costs)

### 2.3 Right-Sizing
- **App Service**: Review if current tier significantly exceeds actual resource needs
- **SQL Database**: Review DTU/vCore allocation versus actual usage
- **Premium Storage**: Verify premium storage accounts are justified by IOPS requirements

---

## 3. Performance SLOs

### 3.1 Availability
- **Target**: 99.5% availability
- **Measurement**: Based on health check endpoint responses
- **Alert**: When availability drops below 99% over 5-minute window

### 3.2 Response Time
- **P95 Target**: Less than 500ms
- **P99 Target**: Less than 2000ms
- **Alert**: When P95 exceeds 1000ms over 5-minute window

### 3.3 Error Rate
- **Target**: Less than 0.1% (1 in 1000 requests)
- **Alert**: When error rate exceeds 1% over 5-minute window
- **Critical**: When error rate exceeds 5%

### 3.4 Resource Metrics
- **CPU Alert**: Greater than 80% for 5 minutes
- **Memory Alert**: Greater than 85% for 5 minutes
- **DTU Alert**: Greater than 80% for 5 minutes

---

## 4. Availability Requirements

### 4.1 Redundancy
- **Production Databases**: Must have geo-redundant backup enabled
- **Storage Accounts**: Should use GRS (Geo-Redundant Storage) or higher for critical data
- **App Services**: Production apps should have minimum 2 instances

### 4.2 Single Points of Failure
- **Load Balancing**: Web applications should be behind a load balancer
- **Multiple Zones**: Critical workloads should span availability zones when available
- **Database**: Consider read replicas for high-traffic scenarios

### 4.3 Backup & Recovery
- **Backup Frequency**: Daily backups minimum for databases
- **Retention Period**: Minimum 7 days for short-term, 30 days for long-term
- **Recovery Testing**: Verify backup restoration works quarterly

### 4.4 Monitoring
- **Health Probes**: All services must have health check endpoints configured
- **Availability Tests**: Web apps should have Application Insights availability tests
- **Alerting**: Critical alerts must be configured for all production resources

---

## 5. Compliance Tags

All resources should have the following tags:
- `environment`: dev, staging, production
- `owner`: Team or individual responsible
- `cost-center`: For billing allocation
- `data-classification`: public, internal, confidential, restricted

---

## 6. Incident Response

### 6.1 Severity Definitions
- **Sev 1**: Complete service outage, data loss risk
- **Sev 2**: Major functionality impaired, significant user impact
- **Sev 3**: Minor functionality impaired, limited user impact
- **Sev 4**: Cosmetic issues, no direct user impact

### 6.2 Response Times
- **Sev 1**: Immediate response, 15-minute acknowledgment
- **Sev 2**: 30-minute response
- **Sev 3**: 4-hour response
- **Sev 4**: Next business day

### 6.3 Escalation
- After 15 minutes without resolution: Escalate to senior engineer
- After 30 minutes without resolution: Escalate to engineering manager
- After 1 hour without resolution: Escalate to director level

---

*Document Version: 1.0*
*Last Updated: 2024*
*For use with Azure SRE Agent scheduled compliance checks*
