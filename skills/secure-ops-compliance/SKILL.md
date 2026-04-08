---
name: secure-ops-compliance
description: Implement security operations, compliance controls, and incident response procedures aligned with SOC2, NIST 800-53, ISO 27001, and CIS benchmarks. Use this skill whenever setting up CI/CD pipelines, configuring monitoring and alerting, implementing logging, preparing for audits, writing security policies, designing incident response plans, hardening servers, configuring cloud security posture, or building DevSecOps workflows. Also trigger when the user mentions 'SOC2,' 'NIST,' 'compliance,' 'audit,' 'incident response,' 'SIEM,' 'monitoring,' 'logging,' 'hardening,' 'DevSecOps,' 'security pipeline,' 'vulnerability management,' 'penetration test,' or asks 'how do I prepare for a security audit.' This skill bridges the gap between writing secure code and operating secure systems in production.
---

# Security Operations & Compliance Framework

## SOC2 Compliance — Practical Implementation

SOC2 (Service Organization Control 2) is the audit framework that matters most to enterprise customers. A SOC2 Type II report costs $15K–$50K, takes 6 months to earn, but unlocks enterprise deals. Compliance is not a one-time checkbox—it requires operational discipline and evidence collection.

### The Five Trust Service Criteria

**1. Security (CC — Common Criteria)**
The foundation. Required for all SOC2 reports. Covers the architecture and policies that support the other four criteria.

- **CC1: Control Environment** — Do policies exist? Is leadership committed? Document your org structure, define roles, assign ownership. Auditors want to see a signed information security policy and code of conduct.
- **CC2: Communication and Information** — Are security responsibilities communicated? Everyone should know they must report security issues. Document a vulnerability disclosure policy.
- **CC3: Risk Assessment** — Do you identify threats? Conduct an annual risk assessment. List your critical assets, threat vectors, and likelihood/impact scores. Update when major changes occur.
- **CC4: Monitoring Activities** — Do you track what's happening? Collect logs centrally. Monitor for anomalies. Review access monthly. Document findings and remediation.
- **CC5: Control Activities** — Are your controls actually implemented? Run vulnerability scans. Enforce password policies. Require MFA for admin access. Document each control's design and operating procedures.
- **CC6: Logical and Physical Access Controls** — Who can access what? Implement RBAC/ABAC. Deprovisioning within 24 hours of termination. MFA everywhere. For physical: badge access, visitor logs, camera footage retention (90 days minimum).
- **CC7: System Operations** — Are systems stable and monitored? SLAs for incident response, change management procedures, backup testing, disaster recovery drills.
- **CC8: Change Management** — Do code changes follow a controlled process? Every production change requires approval (via PR review), documented reason, and audit trail. Test in staging. Document rollback procedures.
- **CC9: Risk Mitigation** — What's your insurance and contractual protection? E.g., cyber liability insurance, sub-processor agreements, data processing agreements.

**2. Availability**
How do you keep the lights on?

- Uptime SLAs (e.g., 99.9% = 43 minutes downtime per month allowed)
- Redundancy across availability zones / regions
- Automated failover and health checks
- Documented disaster recovery procedures, tested quarterly
- Backup strategy: RPO (Recovery Point Objective) and RTO (Recovery Time Objective) defined in writing

**3. Processing Integrity**
Is data accurate, complete, and timely?

- All data changes are recorded (audit trail)
- Invalid transactions are rejected
- Reconciliation processes detect discrepancies
- Data quality checks in ETL pipelines
- Completeness checks: no partial records leak through

**4. Confidentiality**
Sensitive data stays confidential.

- Encryption in transit (TLS 1.2+) and at rest (AES-256 or better)
- Key management (separate account for keys, no hardcoding)
- Access controls: principle of least privilege
- Data classification: label data (public / internal / confidential / restricted)
- Purge old data per retention policy

**5. Privacy**
PII handling aligned with GDPR, CCPA, and local laws.

- Consent: document how you collect, use, and share PII
- Retention: keep PII only as long as needed, then purge
- Data subject rights: provide export/deletion on request
- Breach notification: report breaches to regulators within legal timeframes
- Contracts: DPAs with all sub-processors

### SOC2 Evidence Collection — What Auditors Actually Want

For each control, auditors don't just read policies—they inspect evidence.

**Access Reviews & Provisioning/Deprovisioning**
- Monthly screenshot of user access lists (GitHub, AWS, databases)
- Evidence of access removal for terminated employees (within 24 hours)
- Quarterly attestation from each team lead: "I reviewed my team's access and confirm it's correct"
- Automation: Okta/Azure AD lifecycle hooks to auto-deprovisioning
- Keep a termination checklist (GitHub, Slack, AWS, VPN, laptop collected, etc.)

**Change Management**
- Every production change is a PR with description, risk assessment, reviewer names
- Deployment logs showing: who deployed, what, when, approvals
- Rollback evidence: "If something breaks, how do we revert in under 5 minutes?"
- Quarterly: sample 20 changes, verify each one has supporting evidence

**Vulnerability Management & Remediation**
- Weekly vulnerability scans (Nessus, Qualys, or cloud-native scanners)
- Spreadsheet with: CVE ID, asset affected, severity, discovery date, remediation date, justification (if not fixed)
- SLA: Critical = patched within 24 hours, High = 7 days, Medium = 30 days, Low = 90 days
- Exception documentation: if you can't patch a Critical, explain why and sign off

**Incident Response**
- Documented incidents: date/time, what happened, severity, actions taken, root cause, lessons learned
- Post-mortems: held within 48 hours, blameless, action items tracked
- Incident response plan: tested quarterly via tabletop exercise
- Communication logs: internal notification, customer notification (if applicable), regulatory notification

**Encryption Configuration**
- TLS certificates inventory (expiry dates tracked, auto-renewal configured)
- KMS key policies: who can encrypt/decrypt
- Evidence of data-at-rest encryption: EBS encryption enabled, RDS encryption enabled, S3 default encryption on
- Key rotation policy: automated, at least annually

**Monitoring & Alerting**
- Alert definitions: what triggers an alert (failed logins, privilege escalation, unusual data access)
- Dashboard screenshots: showing no unresolved critical alerts at audit time
- On-call schedule: who responds to alerts, SLA for acknowledgment
- Alert review: weekly triage, P1 = 15 min, P2 = 1 hour, P3 = next business day

### Automated Compliance Tools

**SaaS Compliance Platforms**
- **Vanta**: Continuously monitors AWS/GCP/Azure configs, generates SOC2 Type II reports. Cost: ~$10K/year. Best for startups.
- **Drata**: Similar to Vanta, plus workflow automation for evidence collection. Cost: ~$12K/year. Better for scale-ups.
- **Secureframe**: AI-assisted, includes policy templates and sub-processor management. Cost: ~$15K/year. Best comprehensive option.

**Cloud-Native Compliance**
- **AWS Security Hub**: Aggregates findings from GuardDuty, Config, Inspector, AccessAnalyzer. $3/month per account. Use this first before paying for third-party tools.
- **GCP Security Command Center**: Real-time security insights. Free tier available.
- **Azure Defender**: Tracks compliance against CIS, PCI-DSS, HIPAA. Included with Premium tier.

**Open-Source Tools** (free, self-hosted)
- **Prowler**: AWS security scanner. Runs in ~10 minutes, shows CIS compliance percentage.
  ```bash
  prowler aws --compliance cis_level2_aws > report.html
  ```
- **ScoutSuite**: Multi-cloud (AWS, Azure, GCP). Audits IAM, networking, logging.
- **Checkov**: Infrastructure-as-code scanner. Catches misconfigurations in Terraform, CloudFormation, Kubernetes before deployment.
  ```bash
  checkov -d terraform/ --framework terraform
  ```

---

## NIST 800-53 — Key Control Families for Startups

NIST 800-53 is the US government's standard. Even if you're not a gov contractor, adopting NIST thinking makes you more secure. Focus on these families:

### Access Control (AC)

**AC-2: Account Management**
Centralize identity. Don't let each app manage its own user database.

- Use Okta, Azure AD, or Okta+Auth0 for federation
- Auto-provisioning: new hire in HRIS → auto-created in all systems
- Auto-deprovisioning: termination date → auto-disabled across systems
- Lifecycle rules: contractor access expires automatically, no manual cleanup needed
- Document: account creation policy (who gets an account, what access), review process (monthly access audits)

**AC-3: Access Enforcement**
RBAC (Role-Based Access Control) or ABAC (Attribute-Based Access Control) at every layer.

- Code: use RBAC middleware (e.g., Casbin, OPA/Rego)
- Infrastructure: IAM roles with minimal permissions
- Database: separate DB users per role (app user ≠ DBA ≠ analytics)
- Cloud: SCPs (Service Control Policies) prevent entire classes of risky actions org-wide

**AC-6: Least Privilege**
The single most important principle. No one should have more access than they need for their job.

- JIT (Just-In-Time) access: request access only when needed, auto-expires in 8 hours. Tools: Opal, ConductorOne, Britive.
- Demo: Engineer needs to debug prod issue. Rather than permanent prod access: (1) open ticket, (2) manager approves 8-hour access, (3) access logs captured, (4) access revokes automatically.
- Admin access requires approval. Run a separate `app-admin-prod` role for prod access, never use your default user.

**AC-7: Unsuccessful Login Attempts**
Brute-force protection. After N failed attempts, lock out the account.

- Threshold: 5 failed attempts → lock for 30 minutes
- Rate limiting: max 5 login attempts per IP per minute
- Alerting: suspicious pattern (100 failures from same IP) triggers notification
- Implement at identity provider level (Okta, Azure AD do this by default)

### Audit and Accountability (AU)

**AU-2: Auditable Events**
Define what's worth logging. Not everything—too much noise = missed signals.

Log these events:
- Authentication: success and failure
- Authorization: access decisions, especially denials (user requested X, was denied)
- Data access: who accessed sensitive data (PII, financial records)
- Administrative actions: user created, role changed, policy modified, password reset
- System events: app startup, crash, config change
- API calls: method (GET/POST), path, response code, latency, request ID
- Database queries: for sensitive tables (users, payments), log the query type (select/update) and executor

Do NOT log:
- Passwords, API keys, session tokens
- Full credit card numbers (log only last 4 digits)
- SSNs, health records, raw PII
- Full request/response bodies with sensitive data
- Debug output in production (too verbose, too much PII exposure)

**AU-3: Content of Audit Records**
Every log entry must capture: WHO (identity), WHAT (action), WHEN (timestamp), WHERE (system/IP), OUTCOME (success/failure).

Use structured logging (JSON). Example:
```json
{
  "timestamp": "2025-01-15T10:30:00Z",
  "level": "warn",
  "event": "auth.login_failed",
  "actor": {
    "type": "user",
    "id": "user-123",
    "ip": "203.0.113.42",
    "user_agent": "Mozilla/5.0"
  },
  "target": {
    "type": "account",
    "id": "acct-456"
  },
  "context": {
    "request_id": "req-789",
    "session_id": "sess-abc"
  },
  "outcome": "failure",
  "reason": "invalid_password",
  "metadata": {
    "attempt_number": 3,
    "country_detected": "CN"
  }
}
```

**AU-6: Audit Review**
Don't just log—actually look at the logs. Monthly minimum.

- SIEM (Splunk, Datadog, Elastic) aggregates logs and runs rules
- Rules alert on: failed login spikes, new admin user creation, privilege escalation, unusual data access patterns
- Review process: P1 alerts investigated within 24 hours, P2 within 1 week
- Metrics dashboard: auth failure rate, avg log volume per day, top error types

**AU-9: Protection of Audit Information**
Logs are forensic evidence. Don't keep them on the system being audited.

- Centralize logs: send to separate account/project (e.g., separate AWS account, separate GCP project)
- Immutability: logs cannot be modified or deleted, even by root
- Retention: keep for 12 months minimum (some regs require 7 years)
- Access control: only security team and auditors can read logs
- Encryption: logs in transit (TLS) and at rest (KMS)

### Configuration Management (CM)

**CM-2: Baseline Configuration**
Infrastructure should be reproducible. Don't make manual changes to production servers.

- Golden AMIs: a pre-configured base image with security hardened, tools pre-installed, CIS benchmark compliance verified
- Immutable infrastructure: don't patch a running server; rebuild from golden image and redeploy
- Container hardening: start with minimal base (distroless, Alpine), remove unnecessary packages
- CIS Benchmarks: use Prowler or cloud-native scanners to verify baseline compliance

**CM-3: Configuration Change Control**
IaC (Infrastructure as Code). All infrastructure changes go through version control and approval.

- Use Terraform, CloudFormation, or Pulumi
- Store in Git. Every change is a PR.
- PR review required before merge (at least 2 eyes on infrastructure changes)
- CI/CD runs Checkov to catch misconfigurations before deploy
- Changelog: track what changed, who changed it, when, why
- Rollback: always be able to revert to previous config in under 5 minutes

**CM-6: Configuration Settings**
Hardening at the OS and application level.

- SSH: disable password auth (key-only), disable root login, change default port, use fail2ban
- Firewall: default deny, whitelist only necessary ports and IPs
- Services: disable unnecessary services (don't need NFS if you're not using it)
- Patching: monthly automatic patching, or manual with testing (never let a box run > 3 months without patches)
- Compliance checks: weekly run Prowler or Nessus to verify hardening

### Incident Response (IR)

**IR-1: Policy and Procedures**
Write an incident response plan. Keep it in a wiki, not a drawer.

- Severity definitions: SEV1 (total outage), SEV2 (major feature broken), SEV3 (partial outage), SEV4 (minor degradation or info-level)
- Team roles: incident commander (INC), communications lead, technical lead
- On-call rotation: 24/7 coverage, escalation path (primary → backup → manager)
- Communication: templates for Slack, email, and customer notifications

**IR-4: Incident Handling**
The process when something bad happens.

1. **Detection**: Alert fires. Someone looks at it within SLA (P1 = 15 min, P2 = 1 hour, P3 = next business day).
2. **Triage**: Is this a real incident? How severe? Create incident in Incident Management tool (PagerDuty, Opsgenie).
3. **Scope**: What systems affected? How many users? Any data exposure?
4. **Containment**: Stop the bleeding. Isolate compromised systems, revoke credentials if breach, scale up if capacity issue.
5. **Eradication**: Remove root cause. Patch vulnerability, rebuild from clean backup, block attacker IP.
6. **Recovery**: Bring systems back online. Verify integrity. Monitor closely.
7. **Post-Mortem**: Within 48 hours, blameless post-mortem. What went wrong, why, what changes prevent recurrence.

**IR-5: Incident Monitoring**
During incident: real-time dashboards showing system status, alert patterns, metrics.

- Dashboards: CPU/memory, error rates, latency, database replication lag
- Logs: tail relevant logs, search for errors
- Metrics: Prometheus/Grafana for time-series visualization
- Tracing: distributed tracing (Jaeger, DataDog APM) to find bottlenecks

**IR-6: Incident Reporting**
Who needs to know, and when?

- Internal: Slack announcement to company immediately on SEV1, hourly updates
- Customers: email within 30 minutes of customer impact confirmed, with ETA for resolution
- Regulatory: if data breach, report to regulators (often within 30–72 hours per GDPR, CCPA)
- Follow-up: post-incident communication after resolution explaining what happened and what we'll do differently

**IR-8: Incident Response Plan**
Document and test it.

- Tabletop exercise: quarterly, walk through a scenario (ransomware attack, DDoS, data breach) without actually triggering it
- Read-throughs: quarterly, team reads plan out loud to catch gaps
- Update after every incident with lessons learned

Post-mortem template:
```markdown
## Incident Post-Mortem: [Title]

**Date:** 2025-01-15
**Severity:** SEV2
**Duration:** 45 minutes
**Incident Commander:** [Name]

### Summary
Database replication lag caused API timeouts for 5% of users for 45 minutes.

### Impact
- Users affected: ~10,000 out of 200,000 (5%)
- Transactions failed: ~500 (~0.1% of daily volume)
- Revenue impact: ~$2,000 estimated
- Duration: 14:30 UTC to 15:15 UTC

### Timeline
| Time (UTC) | Event |
|------------|-------|
| 14:28 | Database replication lag alert fires |
| 14:30 | Customer complaints in Slack |
| 14:32 | SEV2 incident declared, on-call team paged |
| 14:35 | Root cause identified: nightly backup job locked primary DB |
| 14:40 | Backup job killed, replication catches up |
| 14:42 | API error rates return to baseline |
| 14:45 | All-clear given, incident closed |
| 15:00 | Customer notification sent |
| 15:30 | Internal post-mortem scheduled |

### Root Cause
Backup job runs nightly at 14:20 UTC without coordination with database operations. Job took out an exclusive lock, blocking replication.

### What Went Well
- Alert fired correctly within 2 minutes of issue
- Team responded fast, root cause found in 3 minutes
- Clear communication in Slack reduced customer confusion

### What Could Be Improved
- Backup job should coordinate with replication (wait if replica lag > X seconds)
- No alert for replication lag > 30 seconds (had to rely on API error spike)
- On-call engineer unfamiliar with this workflow (need runbook)

### Action Items
| Action | Owner | Due Date | Status |
|--------|-------|----------|--------|
| Add replication lag check to backup job | [Name] | 2025-01-18 | Open |
| Create replication lag alert (threshold 30s) | [Name] | 2025-01-18 | Open |
| Document DB replication runbook | [Name] | 2025-01-22 | Open |
| On-call training on backup procedures | [Name] | 2025-02-01 | Open |
| Simulate backup hang in staging | [Name] | 2025-02-08 | Open |

### Approval
- **Incident Commander**: [signature]
- **Engineering Lead**: [signature]
- **Security**: [signature] (if security-relevant)
```

### System and Communications Protection (SC)

**SC-7: Boundary Protection**
Network perimeter defense.

- Firewalls: default deny inbound, explicit allow list
- WAF (Web Application Firewall): AWS WAF, Cloudflare, or on-prem. Rules for: SQL injection, XSS, DDoS patterns
- VPC/VNet: private subnets for databases, public subnets only for load balancers
- Network segmentation: separate VPCs for prod/staging/dev (or separate AWS accounts)
- VPN: required for accessing internal tools (Bastion hosts, private databases)

**SC-8: Transmission Confidentiality**
TLS everywhere.

- HTTP → HTTPS: all web traffic encrypted
- API calls: HTTPS only, no unencrypted APIs
- Database connections: TLS between app and database
- MQ/RabbitMQ: encrypted connections
- TLS versions: 1.2 minimum, 1.3 preferred
- Ciphers: no RC4, DES, or NULL ciphers. Use AEAD (AES-GCM).

**SC-13: Cryptographic Protection**
Key management.

- KMS (AWS Key Management Service): separate account for key management
- No hardcoded keys: use Secrets Manager, HashiCorp Vault, or Sealed Secrets (Kubernetes)
- Key rotation: automatic, at least annually
- Algorithm: AES-256 for symmetric, RSA-2048 or EC P-256 for asymmetric

**SC-28: Information at Rest**
Encrypt stored data.

- EBS volumes: default encryption on account level
- RDS: Encryption enabled at creation (cannot enable later)
- S3: default encryption enabled bucket-wide, disable public access at account level
- Backups: encrypted with same keys as production

---

## DevSecOps Pipeline — Security in CI/CD

The goal: catch and fix security issues before production, automatically.

### The Complete Secure CI/CD Pipeline

Here's a real GitHub Actions workflow that implements multiple security gates:

```yaml
name: Security Pipeline
on:
  pull_request:
    branches: [main, develop]
  push:
    branches: [main, develop]

jobs:
  # Static Application Security Testing (SAST)
  sast:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Run Semgrep
        uses: semgrep/semgrep-action@v1
        with:
          config: >-
            p/owasp-top-ten
            p/security-audit
            p/cwe-top-25

  # Software Composition Analysis (SCA) - Dependencies
  dependency-scan:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Dependency Review
        if: github.event_name == 'pull_request'
        uses: actions/dependency-review-action@v3
        with:
          fail-on-severity: high

  # Secret scanning
  secrets:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
        with:
          fetch-depth: 0  # Scan full history
      - name: Gitleaks
        uses: gitleaks/gitleaks-action@v2
        env:
          GITHUB_TOKEN: ${{ secrets.GITHUB_TOKEN }}

  # Container image scanning
  container-scan:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Build image
        run: docker build -t myapp:${{ github.sha }} .
      - name: Trivy scan
        uses: aquasecurity/trivy-action@master
        with:
          image-ref: myapp:${{ github.sha }}
          format: sarif
          output: trivy-results.sarif
          severity: CRITICAL,HIGH
      - name: Upload Trivy results
        uses: github/codeql-action/upload-sarif@v2
        if: always()
        with:
          sarif_file: trivy-results.sarif

  # Infrastructure as Code scanning
  iac-scan:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Checkov IaC scan
        uses: bridgecrewio/checkov-action@master
        with:
          directory: terraform/
          framework: terraform
          quiet: false
          soft_fail: false  # Hard fail on high-severity issues

  # DAST (Dynamic Application Security Testing) in staging
  dast:
    runs-on: ubuntu-latest
    if: github.event_name == 'push' && github.ref == 'refs/heads/main'
    steps:
      - uses: actions/checkout@v4
      - name: Deploy to staging
        run: ./deploy-staging.sh
      - name: OWASP ZAP scan
        uses: zaproxy/action-full-scan@v0.4.0
        with:
          target: https://staging.example.com
          rules_file_name: '.zap/rules.tsv'
          cmd_options: '-a'

  # License compliance
  license-check:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: FOSSA scan
        run: |
          curl https://raw.githubusercontent.com/fossas/fossa-cli/master/install-ubuntu.sh | bash
          fossa analyze

  # Upload all results to dashboard
  results:
    runs-on: ubuntu-latest
    if: always()
    needs: [sast, dependency-scan, secrets, container-scan, iac-scan]
    steps:
      - name: Check failures
        run: |
          if [[ "${{ needs.sast.result }}" == "failure" ]]; then
            echo "SAST found issues"
            exit 1
          fi
          if [[ "${{ needs.dependency-scan.result }}" == "failure" ]]; then
            echo "Dependency scan found issues"
            exit 1
          fi
          if [[ "${{ needs.secrets.result }}" == "failure" ]]; then
            echo "Secrets detected in code!"
            exit 1
          fi
          if [[ "${{ needs.container-scan.result }}" == "failure" ]]; then
            echo "Container scan found critical vulns"
            exit 1
          fi
          if [[ "${{ needs.iac-scan.result }}" == "failure" ]]; then
            echo "IaC misconfigurations detected"
            exit 1
          fi
```

### The Security Gates — What Blocks a Deployment

Define clear, objective criteria. No human judgment = consistent policy.

**BLOCK a merge/deployment if:**
- **Critical or High CVEs** in dependencies (CVSS 7.0+)
- **Secrets detected** in code (any credentials, keys, tokens)
- **SAST findings** exceed threshold (e.g., 0 Critical/High, max 5 Medium)
- **Container image CVEs**: Critical = 0 allowed, High = max 1
- **IaC misconfigurations**: public S3 buckets, open security groups (0.0.0.0/0), unencrypted databases blocked
- **Compliance violations**: mandatory IAM policies not present, logging not enabled

**WARN but don't block:**
- Low/Info severity issues
- Dependencies with known vulnerabilities but workaround documented
- Container scan finds Low CVEs (document and track)

**Anti-Patterns That Sabotage CI/CD Security:**

1. **"We'll review findings manually"** — Every. Single. Build. No. Use automated gates. Reviewers bypass security findings 90% of the time.
2. **Giving CI/CD pipelines admin credentials** — Pipeline gets compromised → attacker has admin access. Use least-privilege IAM roles.
3. **Not scanning IaC** — 60% of breaches start with misconfigured infrastructure. Checkov costs nothing, catches 90% of problems.
4. **"Hotfix" deployments skip scans** — This is when breaches happen. No exceptions to the pipeline.
5. **No audit trail** — 2am deploy: who did it, what changed? You'll need this during incident. Log everything.
6. **Security scan in reporting-only mode** — Alerts no one, blocks nothing. Change to enforcement.

---

## Logging & Monitoring — The Foundation of Detection

You can't defend what you don't see. Comprehensive logging + intelligent monitoring = detection capability.

### What to Log (And What NOT to Log)

**LOG these events — Essential for audit and incident response:**

Authentication
- Login attempts (success and failure)
- Failed password attempts (with IP address)
- MFA challenges (success and failure)
- Account lockouts
- Password changes and resets

Authorization
- Access decisions (especially denials)
- Privilege escalation attempts
- Role/permission changes
- Resource access (files, databases, APIs)

Data Access
- Who accessed sensitive data (PII, financial records, secrets)
- When and what was accessed
- Read/write/delete operations on critical resources
- Database queries on sensitive tables

Administrative Actions
- User creation and deletion
- Permission and role changes
- Config changes
- Backup operations
- Patch installations

System & Application
- Application startup, shutdown, restart
- Service failures and crashes
- Resource exhaustion (disk, memory, CPU)
- API calls: method, path, status code, latency, requester, time
- Database connections: open/close, slow queries, errors
- Cache hits/misses, queue depth
- All errors and warnings (categorized by severity)

**NEVER log:**

- Passwords, API keys, session tokens, auth headers
- Credit card numbers (log last 4 digits only if necessary)
- Social Security Numbers, passport numbers
- Healthcare information (PHI), health records
- Full request/response bodies if they contain PII
- Encryption keys (log only key ID, never the key material)
- Database connection strings with passwords

Example of safe vs. unsafe logging:

UNSAFE:
```
Authorization: Bearer eyJhbGc...   (API key exposed in log)
SELECT * FROM users WHERE password='admin123'   (password exposed)
Customer credit card 4532-1234-5678-9999   (full card number)
```

SAFE:
```
Authorization: Bearer ey...***   (redacted)
SELECT * FROM users WHERE password=***   (redacted)
Customer credit card ***-****-****-9999   (last 4 only)
```

### Structured Logging Format

Unstructured logs (free text) are noisy and unsearchable. Use JSON.

```json
{
  "timestamp": "2025-01-15T10:30:45.123Z",
  "level": "WARN",
  "event_type": "authentication.failed_login",
  "service": "auth-api",
  "version": "1.0",
  "actor": {
    "type": "user",
    "id": "user-12345",
    "email": "john@example.com",
    "ip_address": "203.0.113.42",
    "user_agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64)",
    "country": "US",
    "country_code": "US"
  },
  "target": {
    "type": "account",
    "id": "acct-67890",
    "resource": "login_endpoint"
  },
  "request": {
    "id": "req-xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx",
    "path": "/api/v1/auth/login",
    "method": "POST",
    "status_code": 401
  },
  "outcome": {
    "result": "failure",
    "reason": "invalid_password",
    "error_code": "AUTH_001"
  },
  "context": {
    "session_id": "sess-xxxxxxxx",
    "attempt_number": 3,
    "is_brute_force": true,
    "risk_score": 8.5,
    "anomalies": ["new_location", "multiple_failures"]
  }
}
```

Benefits:
- Parse and filter with JSON queries
- Build dashboards (Grafana over Prometheus metrics)
- Create alerts (count login failures in 5 min window → alert if > 10)
- Correlation: track request_id across services

### Centralized Logging Architecture

Local disk logs are lost when the instance terminates or gets hacked. Send logs to a centralized system.

**Option 1: Cloud-native (simplest)**
- AWS: CloudWatch (send logs via CloudWatch agent), then query/alert in CloudWatch
- GCP: Cloud Logging (agent sends to Cloud Logging)
- Azure: Log Analytics (agent sends to Log Analytics)

**Option 2: Open-source stack (self-hosted)**
- Beats (Filebeat, Metricbeat) → Elasticsearch → Kibana
- Or: Prometheus (metrics) + Grafana (dashboards)
- Or: Loki (lightweight, Kubernetes-optimized)

**Option 3: Third-party observability (comprehensive)**
- Datadog: ~$15/month per host, best-in-class APM
- Splunk: enterprise-grade, expensive (~$500/month), used by Fortune 500
- Elastic Cloud: managed Elasticsearch, ~$200/month
- New Relic: APM-focused, ~$100/month

**Logging best practices:**

1. **Log to stdout, let the platform handle it** — Don't manage log files. Kubernetes ingests stdout. ECS sends stdout to CloudWatch. This is simpler and more reliable.

2. **Set appropriate log levels** — DEBUG in dev/staging (verbose), INFO in production (essential only). DEBUG in production = noisy, expensive, PII exposure risk.

3. **Use sampling for high-volume logs** — If logging 1M API calls/minute, sample 1% in production. Keep 100% in staging for debugging.

4. **Retention policy** — Delete old logs per policy. Keep 12 months minimum (some regs require 7 years). Older = bigger expense.

5. **Access control** — Only security team and ops can read logs. Application code should not access raw logs.

6. **Alerting on logs** — Use SIEM rules to alert on patterns, not individual events.

### SIEM & Alerting — Turning Logs Into Detections

Logs are useless without intelligence layered on top.

**Critical alerts (P1 — respond immediately):**
- 10+ failed logins from same IP in 5 minutes (brute force attempt)
- New privileged account created outside change window
- Data exfiltration pattern: user accessing 100x more files than usual
- Privilege escalation: user using role they don't normally use
- Config change to firewall/security group (potential attacker covering tracks)

**Important alerts (P2 — respond in 1 hour):**
- Unusual API patterns: single user making 10K requests in 1 minute
- Database admin executing unusual queries
- Certificate expiration within 30 days
- Backup failure (check if it's just delayed)
- Vulnerability scan found Critical CVE

**Informational alerts (P3 — check next business day):**
- Patch available for non-critical software
- Access review reminder
- License renewal due in 60 days
- Unused infrastructure (idle instances, unattached volumes)

**Alert implementation examples:**

AWS CloudWatch:
```
Metric: FailedLoginCount
Threshold: > 10 in 5 minutes
Action: SNS notification, PagerDuty page
```

Splunk query:
```
event_type=authentication.failed_login
| stats count as failure_count by actor.ip_address
| where failure_count > 10
```

Datadog query:
```
@event_type:"authentication.failed_login"
| stats count as failures by @actor.ip_address
| alert when failures > 10
```

### Anti-Patterns in Logging & Monitoring

1. **Alert fatigue** — 1000 alerts/day → alerts ignored. Tune thresholds so you get 5–10 P1 alerts/week, 20–30 P2 alerts/week, max P3 alerts.

2. **Logging everything at DEBUG** — Costs money (log storage), includes PII, makes security analysis harder. Only DEBUG in dev.

3. **No log retention policy** — Keep logs forever = expensive. Logs too short = can't investigate week-old incidents. Sweet spot: 3 months hot (queryable), 1 year cold (archived), then purge.

4. **Logs only on local disk** — Instance dies → logs gone. Use centralized logging always.

5. **No alert runbooks** — Alert fires → no one knows what to do. Every P1/P2 alert should have a runbook: "If this alert fires, do X."

6. **Monitoring without context** — CPU at 80%: is that bad? Depends on the application. Document baselines. Alert when CPU > 85% AND request latency > 500ms (that means saturation).

---

## Cloud Security Posture — AWS/GCP/Azure

### AWS Security Essentials — Implement These Today

**Enable CloudTrail everywhere**
- Logs all API calls across all regions
- Multi-region trail (one trail covers all regions)
- Send to S3 (separate account for logs)
- Enable log file validation (detect tampering)
```bash
aws cloudtrail create-trail \
  --name org-trail \
  --s3-bucket-name org-cloudtrail-logs \
  --is-multi-region-trail \
  --enable-log-file-validation \
  --region us-east-1
```

**Enable GuardDuty** (threat detection)
- Analyzes CloudTrail, VPC Flow Logs, DNS logs
- Detects: crypto mining, unusual API calls, brute force attempts, malware
- Cost: ~$3/month (very cheap)
```bash
aws guardduty create-detector --enable --region us-east-1
```

**Enable AWS Config** (compliance tracking)
- Tracks resource configs over time
- Alerts when resources drift from desired state
- Pre-built rules for: encryption enabled, public access disabled, logging enabled
```bash
aws configservice put-config-recorder --config-recorder name=default,roleARN=arn:aws:iam::123456789012:role/config-role --recording-group allSupported=true
```

**Enable SecurityHub** (aggregates all findings)
- Single pane of glass for GuardDuty, Config, Inspector, AccessAnalyzer
- Compliance standards: CIS, PCI-DSS, HIPAA, SOC2
```bash
aws securityhub enable-security-hub --region us-east-1
```

**S3 Block Public Access** (prevent data leaks)
- Org-wide setting: no bucket can ever be public
```bash
aws s3api put-account-public-access-block \
  --account-id 123456789012 \
  --public-access-block-configuration \
  "BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true"
```

**Service Control Policies (SCPs)** in AWS Organizations
- Prevent risky actions across all accounts
- Example: deny all root account usage, deny disabling GuardDuty, deny deleting logs
```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Deny",
      "Action": [
        "guardduty:DeleteDetector",
        "guardduty:UpdateDetector",
        "cloudtrail:StopLogging",
        "kms:ScheduleKeyDeletion"
      ],
      "Resource": "*"
    }
  ]
}
```

**Require IMDSv2** (prevents credential theft via SSRF)
- IMDSv1 = attacker can curl 169.254.169.254 and get credentials
- IMDSv2 = requires token (harder to exploit)
```bash
aws ec2 modify-instance-metadata-options \
  --instance-id i-0123456789abcdef0 \
  --http-tokens required \
  --http-put-response-hop-limit 1
```

**Enable EBS encryption by default**
```bash
aws ec2 enable-ebs-encryption-by-default --region us-east-1
```

**Enable S3 default encryption**
```bash
aws s3api put-bucket-encryption \
  --bucket my-bucket \
  --server-side-encryption-configuration '{
    "Rules": [{
      "ApplyServerSideEncryptionByDefault": {
        "SSEAlgorithm": "AES256"
      }
    }]
  }'
```

**Implement least privilege IAM**
- Use permission boundaries: limit maximum permissions a role can have
- Use resource-based policies: who can access this resource
- Use session policies: narrow permissions during temp access
- Never use inline policies; use managed policies for reuse

Example: Developer role with minimal permissions:
```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "ec2:DescribeInstances",
        "ec2:DescribeSecurityGroups"
      ],
      "Resource": "*"
    },
    {
      "Effect": "Allow",
      "Action": [
        "logs:GetLogEvents",
        "logs:FilterLogEvents"
      ],
      "Resource": "arn:aws:logs:us-east-1:123456789012:log-group:/app/*"
    }
  ]
}
```

### Container Security

**Minimize attack surface: use distroless images**
```dockerfile
# GOOD: 50 MB, only your app + runtime, no shell, no package manager
FROM gcr.io/distroless/java17-debian12:nonroot
COPY --chown=nonroot:nonroot app.jar /app/app.jar
USER nonroot
ENTRYPOINT ["java", "-jar", "/app/app.jar"]
```

```dockerfile
# BAD: 300 MB, includes bash, curl, apt, unnecessary for running app
FROM ubuntu:latest
RUN apt-get update && apt-get install -y curl wget vim
COPY app.jar /app/app.jar
RUN chmod 755 /app/app.jar
ENTRYPOINT ["java", "-jar", "/app/app.jar"]
```

**Run as non-root**
```dockerfile
RUN useradd -m -u 1001 appuser
USER appuser
```

**Scan images in CI and registry**
```bash
# CI: scan before pushing
trivy image myapp:v1.0.0 --severity HIGH,CRITICAL

# Registry: continuous scanning (enable in ECR settings)
aws ecr start-image-scan --repository-name myapp --image-id imageTag=v1.0.0

# Runtime: policy to reject unsigned images
kubectl apply -f - <<EOF
apiVersion: admissionregistration.k8s.io/v1
kind: ValidatingWebhookConfiguration
metadata:
  name: image-policy
webhooks:
  - name: image-policy.k8s.io
    rules:
      - operations: ["CREATE", "UPDATE"]
        apiGroups: [""]
        apiVersions: ["v1"]
        resources: ["pods"]
    admissionReviewVersions: ["v1"]
    clientConfig:
      service:
        name: image-policy-webhook
        namespace: default
        path: "/validate"
EOF
```

**Read-only root filesystem**
```yaml
apiVersion: v1
kind: Pod
metadata:
  name: app
spec:
  containers:
  - name: app
    image: myapp:v1.0.0
    securityContext:
      readOnlyRootFilesystem: true
    volumeMounts:
    - name: tmp
      mountPath: /tmp
    - name: cache
      mountPath: /app/cache
  volumes:
  - name: tmp
    emptyDir: {}
  - name: cache
    emptyDir: {}
```

**No secrets in images**
```dockerfile
# BAD: Secret baked into image layer (visible in history)
FROM node:18
ENV DB_PASSWORD=supersecret123
COPY . /app

# GOOD: Pass secrets at runtime via environment or secrets management
FROM node:18
COPY . /app
# Secret passed by: docker run -e DB_PASSWORD=..., or Kubernetes secret, or HashiCorp Vault
```

---

## Vulnerability Management — The Continuous Process

Vulnerabilities don't exist only on day 1. New CVEs are disclosed daily. You need a process.

**Scanning cadence:**
- Weekly full scans (Nessus, Qualys, Tenable)
- Daily dependency scans (GitHub Dependabot, Snyk)
- On-demand scans (after major code changes or when exploits are public)

**Tracking & remediation:**
- Spreadsheet (or better: Jira integration with automated tickets):
  - CVE ID
  - Affected asset (server, image, library)
  - Severity (CVSS score)
  - Discovery date
  - Remediation date (or justification if not fixed)
  - Exception approver

**SLAs for remediation:**
- Critical (CVSS 9–10): patched within 24 hours
- High (CVSS 7–8.9): patched within 7 days
- Medium (CVSS 4–6.9): patched within 30 days
- Low (CVSS 0.1–3.9): patched within 90 days

**Exception process:**
- Can't patch immediately? Document why (e.g., "no patch available yet", "update breaks backward compatibility, testing in progress")
- Get sign-off from engineering lead + security
- Set expiry date (max 30 days for Critical, 60 for High)
- Re-evaluate regularly

**Post-remediation:**
- Re-scan to confirm vulnerability is actually gone
- Update deployment pipeline to prevent regression

---

## Security Anti-Pattern Hall of Shame

Mistakes you'll see in companies (and should avoid):

**1. "We'll add security later"**
Security debt compounds. A system that was built insecurely requires months of refactoring. Build security in from day one.

**2. Checkbox compliance**
Passing SOC2 audit without actual security improvements. You have all the controls to check the box, but they're not effective. Example: password policy exists but isn't enforced, or logs are collected but not monitored.

**3. Security through obscurity**
Hiding the admin panel at /admin-secret-path. Obfuscating API keys in client code. This fails the moment one person talks. Real security doesn't depend on secrecy.

**4. Alert fatigue**
1000 alerts per day → alerts get ignored. Alerting should be surgical. If something shouldn't trigger an alert, it shouldn't. If an alert fires and no one investigates, remove it and fix the root cause instead.

**5. No incident response plan**
First breach is not the time to figure out who to call. Document your plan. Test quarterly. Publish SLAs for response time.

**6. Shared root credentials**
"Everyone knows the AWS root password." Every-access is unauditable. Use IAM. Track who did what.

**7. No offboarding process**
Employee leaves, no one revokes access. 6 months later, they still have prod access. GitHub/Slack/AWS access should auto-revoke on termination date.

**8. Manual deployments**
No audit trail. Unreproducible. Risky. Everything should go through CI/CD. "I deployed X at 3am" is unacceptable in security context.

**9. Logging without review**
Logs are written but never read. Alerts fire but are ignored. Monitoring without response is security theater.

**10. No testing of disaster recovery**
Your RTO/RPO exists only on paper. Never tested. When disaster strikes, recovery takes 10x longer than promised. Test quarterly.

---

## Quick Implementation Checklist

**Week 1: Foundation**
- [ ] Enable CloudTrail/audit logging
- [ ] Set up centralized logging (CloudWatch, Splunk, or Datadog)
- [ ] Enable GuardDuty / cloud security posture scanner
- [ ] Enable SIEM rules for critical alerts (brute force, privilege escalation, data exfiltration)

**Week 2: Access Control**
- [ ] Inventory all user accounts (GitHub, AWS, databases)
- [ ] Implement MFA for all humans
- [ ] Create quarterly access review process
- [ ] Implement auto-deprovisioning on termination

**Week 3: Vulnerability Management**
- [ ] Run Prowler (AWS) / ScoutSuite (multi-cloud) / Nessus (general)
- [ ] Create remediation tracking (spreadsheet or Jira)
- [ ] Define patching SLAs
- [ ] Integrate scanning into CI/CD (Semgrep, Checkov, Trivy)

**Week 4: Incident Response**
- [ ] Write incident response plan (1 page minimum)
- [ ] Define severity levels (SEV1-4)
- [ ] Create communication templates
- [ ] Conduct one tabletop exercise
- [ ] Create post-mortem template

**Month 2: DevSecOps**
- [ ] Build secure CI/CD pipeline (SAST, SCA, secrets scanning)
- [ ] Implement security gates (fail build if Critical CVE found)
- [ ] Container scanning (Trivy in CI)
- [ ] IaC scanning (Checkov)

**Month 3: Documentation**
- [ ] Policies: acceptable use, password, data classification, incident response
- [ ] Runbooks: how to respond to each alert type
- [ ] Security architecture diagram
- [ ] Data flow diagram (what data goes where, how it's protected)

**Month 4: Compliance Prep**
- [ ] Document all controls (map to SOC2, NIST, CIS)
- [ ] Evidence collection: access reviews, change logs, incident timelines, scan reports
- [ ] Hire external auditor or use automated compliance tool (Vanta, Drata, Secureframe)

---

## Conclusion

Security operations is not a project; it's a continuous practice. Start with logging and alerting (you can't defend what you don't see). Build access controls (least privilege). Implement incident response (expect breaches). Then layer on compliance frameworks and automation.

The goal is not to pass an audit. The goal is to operate systems that are demonstrably secure, that detect attacks quickly, and that recover from incidents without losing customer trust.
