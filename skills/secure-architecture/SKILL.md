---
name: secure-architecture
description: Design and review secure system architectures following SOC2, NIST 800-53, and zero-trust principles. Use this skill whenever designing system architecture, reviewing infrastructure diagrams, planning microservices, setting up cloud environments, designing data flows, planning network topology, or making any architectural decision. Also trigger when the user mentions 'architecture review,' 'threat model,' 'security review,' 'system design,' 'infrastructure planning,' 'zero trust,' 'defense in depth,' or any variation of 'is this secure.' This skill ensures every architectural decision considers security from the foundation up.
---

# Secure Architecture Skill

Design resilient, auditable, and defensible system architectures that survive real attacks and satisfy SOC2/NIST compliance. This skill guides you through modern security architecture patterns, threat modeling, and architecture reviews.

## Core Principles

Security architecture rests on six immutable principles. Master these first — they determine everything else.

### Defense in Depth: Layered Security

Never rely on a single control. Stack independent security layers so that breach of one does not expose your system. Each layer should operate independently and assume compromise of the layers below it.

**Concrete example: Protecting a web application**

```
┌─────────────────────────────────────────────────────────────────┐
│ Layer 1: WAF (Web Application Firewall)                        │
│          • Block known malicious IPs and patterns               │
│          • Rate limiting on auth endpoints                      │
│          • SQL injection detection                              │
├─────────────────────────────────────────────────────────────────┤
│ Layer 2: API Gateway                                           │
│          • Enforce authentication (bearer token)                │
│          • Rate limiting per user/API key                       │
│          • Request validation (schema)                          │
│          • Audit logging of all requests                        │
├─────────────────────────────────────────────────────────────────┤
│ Layer 3: Service Mesh (mTLS)                                   │
│          • Mutual TLS encryption between services               │
│          • Service identity verification                        │
│          • Network policy enforcement                           │
├─────────────────────────────────────────────────────────────────┤
│ Layer 4: Application Layer                                     │
│          • Application-specific authorization logic             │
│          • Input validation and sanitization                    │
│          • Business logic auditing                              │
├─────────────────────────────────────────────────────────────────┤
│ Layer 5: Database Access Control                               │
│          • Row-level security (RLS) policies                    │
│          • Database ACLs by user role                           │
│          • Encryption at rest                                   │
│          • Audit logging of data access                         │
└─────────────────────────────────────────────────────────────────┘
```

If an attacker bypasses the WAF, the API Gateway still requires valid authentication. If they compromise the API Gateway, mTLS prevents lateral movement. If they breach the application, database RLS limits data exposure. Each layer is an independent checkpoint.

### Zero Trust Architecture: Never Trust, Always Verify

The perimeter is dead. In the age of cloud, microservices, and remote work, you cannot define a "trusted inside" and "untrusted outside." Adopt the BeyondCorp model: verify every request, every time, regardless of source.

**BeyondCorp principles:**
1. All traffic is untrusted by default (internal = untrusted)
2. Access decisions based on device health + user identity + context (not network location)
3. All access requires strong authentication (MFA mandatory)
4. All access is encrypted and logged
5. Access is granted per-request, not per-session
6. Implicit trust in the network is replaced with cryptographic identity

**Practical implementation:**
- Remove all flat network access (no SSH to internal servers, no direct database access)
- Use a zero trust network access (ZTNA) platform (Cloudflare Teams, Zscaler, Palo Alto Prisma)
- Every service must authenticate every request (OAuth2 + mTLS)
- Verify device posture (patched OS, disk encryption, MDM enrollment) before granting access
- Log every access decision: grant, deny, and why

### Principle of Least Privilege: Minimum Required Access

Grant every user and service the minimum permissions needed to do their job. Review and revoke permissions quarterly. Remove permissions immediately upon role change.

**IAM examples:**

Bad:
```json
{
  "Effect": "Allow",
  "Action": ["s3:*"],
  "Resource": "*"
}
```

Good:
```json
{
  "Effect": "Allow",
  "Action": ["s3:GetObject", "s3:PutObject"],
  "Resource": "arn:aws:s3:::my-app-bucket/uploads/*",
  "Condition": {
    "StringEquals": {"aws:userid": "AIDAI23HZ27SI6FQMGNHQ"}
  }
}
```

Use IAM permission boundaries to cap max privileges. Never grant wildcard permissions. Require explicit allow for every action.

### Fail-Safe Defaults: Deny by Default, Explicit Allow

When in doubt, deny. Make denial the default behavior, and require explicit configuration to grant access.

- Network security groups: default deny all traffic, whitelist what you need
- Database: default deny all queries, grant only the tables/columns needed
- API endpoints: require authentication on all routes, whitelist which routes are public
- File permissions: 640 or 750, not 777
- Cloud resources: Block Public Access by default, require explicit public-access policy

### Complete Mediation: Check Every Access

Do not cache access decisions. Do not skip auth checks on "internal" calls. Verify every request, every time. Design systems that make the auth check the fastest path.

- Remove session tokens from critical paths; use short-lived credentials
- Avoid client-side caching of authorization decisions
- Service-to-service calls require mutual TLS + request signing (not implicit trust)
- All database queries must pass through authorization logic (no direct SQL)

### Separation of Duties: No Single Point of Critical Control

No one person or service should be able to unilaterally complete a critical operation. Design workflows so that sensitive actions require approval from independent actors.

**Examples:**
- Deploy to production: developer creates PR, senior engineer reviews code, CI/CD system approves based on tests, deployment tool executes
- Modify firewall rules: security engineer proposes change, network engineer reviews, change management approves, infrastructure system applies
- Rotate credentials: developer requests, manager approves, credential manager executes rotation, audit log recorded
- Database backups: application exports data, security scans for PII, network team copies offsite, compliance officer verifies

---

## NIST & SOC2 Architectural Requirements

Compliance is not a bolt-on; it must flow from architecture. Map your architecture decisions to specific controls.

### NIST 800-53 Access Control (AC-1 through AC-7)

- **AC-1 Access Control Policy**: Establish written access control policy. Architectural implication: all access decisions must be logged and auditable.
- **AC-2 Account Management**: Manage user/service accounts. Architecture: Centralized identity provider (Okta, Azure AD). Automated account provisioning/deprovisioning. Account naming conventions traceable to owner.
- **AC-3 Access Enforcement**: Enforce authorization. Architecture: API gateway validates authorization on every request. Use OAuth2/OIDC + fine-grained authorization (e.g., OPA/Rego for policy decisions).
- **AC-4 Information Flow Enforcement**: Control data flow between systems. Architecture: Service mesh with Envoy proxies enforces egress policies. Explicit allow rules for data movement.
- **AC-5 Separation of Duties**: Enforce in architecture. Architecture: Split admin functions across services. Require multi-person approval for sensitive changes.
- **AC-6 Least Privilege**: Granted in architecture. Architecture: IAM policies scoped to resource and action. Regular access reviews (quarterly).
- **AC-7 Unsuccessful Login Attempts**: Limit brute force. Architecture: WAF rate limiting, login throttling, account lockout after N failures.

### NIST 800-53 Boundary Protection & Cryptography

- **SC-7 Boundary Protection**: Design network boundaries. Architecture: VPC with public/private/isolated subnets. Network segmentation via security groups. WAF at the edge.
- **SC-8 Transmission Confidentiality**: Encrypt in transit. Architecture: TLS 1.3 for all external communication. mTLS for service-to-service. Cipher suites: AES-256-GCM preferred. Avoid TLS 1.0, 1.1, RC4, DES.
- **SC-13 Cryptographic Protection**: Use approved algorithms. Architecture: AES-256 for data at rest, SHA-256 for hashing, elliptic curve (P-256, P-384) for key exchange.
- **SC-28 Protection of Data at Rest**: Encrypt stored data. Architecture: Encryption keys in separate key management service (KMS). Rotate keys yearly. Database encryption enabled. S3 encryption by default.

### SOC2 Trust Service Criteria

- **CC6.1 Logical Access**: Enforce authentication and authorization. Architecture: MFA required for all access. OAuth2/OIDC for app auth. mTLS for service auth.
- **CC6.2 Credentials**: Manage passwords and tokens. Architecture: Secrets manager (HashiCorp Vault, AWS Secrets Manager). No hardcoded credentials. Rotate credentials every 90 days.
- **CC6.3 Access Removal**: Promptly remove access. Architecture: Automated deprovisioning on role termination. Service account credentials revoked immediately.
- **CC6.6 External Threats**: Defend against external attacks. Architecture: WAF blocks known attack patterns. DDoS protection enabled. VPC Flow Logs track anomalies.
- **CC6.7 Data Movement**: Control data in transit. Architecture: Encryption in transit. Data classification labels. Egress filtering based on data sensitivity.
- **CC6.8 Malicious Software**: Detect/prevent malware. Architecture: Container scanning in CI/CD. Host intrusion detection. Antivirus on workstations.
- **CC7.1 Monitoring**: Detect security events. Architecture: Centralized logging. SIEM (Splunk, ELK). Real-time alerting on anomalies.
- **CC7.2 Anomaly Detection**: Identify unusual behavior. Architecture: Baseline normal traffic. Alert on deviation (failed logins, lateral movement, data exfiltration).

---

## Best-in-Class Architecture Patterns

### Network Architecture

**VPC Design: Public, Private, and Isolated Subnets**

```
┌───────────────────────────────────────────────────────────────┐
│ AWS Region: us-east-1                                        │
├───────────────────────────────────────────────────────────────┤
│ ┌─────────────────────────────────────────────────────────┐  │
│ │ Public Subnet (AZ-1)                                   │  │
│ │  ┌──────────────────┐                                  │  │
│ │  │ NAT Gateway      │ ← Routes outbound traffic         │  │
│ │  └──────────────────┘                                  │  │
│ │  ┌──────────────────┐                                  │  │
│ │  │ ALB/NLB          │ ← Ingress point (no SSH)        │  │
│ │  └──────────────────┘                                  │  │
│ │  Route: 0.0.0.0/0 → Internet Gateway                  │  │
│ └─────────────────────────────────────────────────────────┘  │
│ ┌─────────────────────────────────────────────────────────┐  │
│ │ Private Subnet (AZ-1)                                  │  │
│ │  ┌──────────────────┐                                  │  │
│ │  │ Web Tier         │ ← EC2 instances                 │  │
│ │  │ (no public IPs)  │ ← Outbound via NAT Gateway     │  │
│ │  └──────────────────┘                                  │  │
│ │  Route: 0.0.0.0/0 → NAT Gateway (in public subnet)    │  │
│ └─────────────────────────────────────────────────────────┘  │
│ ┌─────────────────────────────────────────────────────────┐  │
│ │ Isolated Subnet (AZ-1)                                 │  │
│ │  ┌──────────────────┐                                  │  │
│ │  │ Database         │ ← RDS (no outbound)             │  │
│ │  │ (private IPs)    │ ← Only inbound from app tier   │  │
│ │  └──────────────────┘                                  │  │
│ │  Routes: None (default deny all)                       │  │
│ └─────────────────────────────────────────────────────────┘  │
│ Repeat AZ-2 and AZ-3 for high availability               │
└───────────────────────────────────────────────────────────────┘
```

**Security group rules (stateful firewall):**
- Public subnet ALB: Ingress 80/443 from 0.0.0.0/0 (HTTP/HTTPS). Egress to private subnet.
- Private subnet instances: Ingress 8080 from ALB SG only. Egress via NAT Gateway only.
- Database: Ingress 5432 from app tier SG only. No egress.

**Service Mesh with mTLS**

Deploy Istio or Linkerd to enforce mutual TLS and network policies:
- Every request between services is automatically encrypted (mTLS)
- Service identity verified via certificates (SPIFFE)
- Network policies enforce which services can talk to which (default deny all, explicit allow)
- Observability built-in: request tracing, latency metrics, error rates

**WAF + CDN + Origin Isolation**

```
User Request → Cloudflare WAF → CDN Edge → WAF Rules → ALB → Origin
```

- Cloudflare/AWS WAF rules: Block SQL injection, XSS, rate limit on auth endpoints
- CDN caches static content, reducing load on origin
- Origin tied to specific IP addresses; CDN cannot redirect to arbitrary targets
- Origin only accepts traffic from CDN IPs

**Network Segmentation: Security Groups vs. NACLs**

- Security Groups (stateful): Allow rules only. Default deny. Applied per instance. Use for most cases.
- NACLs (stateless): Allow + Deny rules. Applied per subnet. Use for explicit DDoS mitigation (e.g., deny known attack sources).

**Bastion/Jump Box vs. VPN vs. Zero Trust Network Access**

Old approach: Bastion host + SSH key
- Pro: Simple, familiar
- Con: Single point of failure, SSH key management nightmare, logs hidden on bastion, risky if bastion is compromised

VPN approach: IPsec/WireGuard tunnel to VPC
- Pro: All traffic encrypted
- Con: VPN gateway bottleneck, difficult to revoke access immediately, does not verify device health

Zero Trust Network Access (ZTNA): Cloudflare Teams, Zscaler, Palo Alto Prisma
- Pro: Per-request authentication, device posture checking, MFA required, cryptographic identity, audit trail, revoke immediately
- Con: More expensive, requires client software
- **Recommended**: Use ZTNA. No Bastion. No VPN. Every SSH session requires fresh MFA + device health check.

### Data Architecture

**Encryption at Rest and In Transit**

At rest:
- AES-256 with GCM mode (authenticated encryption)
- Key stored in separate KMS, not in application code
- Rotate keys yearly
- Enable encryption by default on all storage (S3, EBS, RDS)

In transit:
- TLS 1.3 minimum (never TLS 1.0, 1.1)
- Cipher suites: TLS_AES_256_GCM_SHA384, TLS_CHACHA20_POLY1305_SHA256
- Perfect forward secrecy (ephemeral keys)
- Certificate pinning for critical services (prevents MITM with stolen CA certs)
- mTLS for service-to-service (mutual certificate verification)

**Data Classification Tiers**

Define four tiers and apply handling rules:

| Tier | Examples | At Rest | In Transit | Access | Retention |
|------|----------|---------|-----------|--------|-----------|
| Public | Blog posts, docs | No encryption needed | HTTPS | Anyone | 7 years |
| Internal | Source code, logs | AES-256 | TLS 1.3 | Employees | 3 years |
| Confidential | Customer data, API keys | AES-256 + KMS | TLS 1.3 + mTLS | Auth required | 1 year |
| Restricted | Passwords, PII, secrets | AES-256 + KMS + HSM | TLS 1.3 + mTLS | MFA + approval | 90 days |

**Database Isolation: Multi-tenant patterns**

Separate databases per tenant:
- Pro: Complete isolation, easy compliance audit, simple backups
- Con: Operational overhead, harder schema migrations, cost
- Use for: High-security customers, regulated industries

Shared database with row-level security (RLS):
- Pro: Operational simplicity, lower cost, schema consistency
- Con: Complex RLS policies, higher blast radius if bug in RLS logic
- Use for: Mid-market SaaS, trust customers somewhat

Example RLS policy (PostgreSQL):
```sql
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;
CREATE POLICY tenant_isolation ON orders
  USING (tenant_id = current_setting('app.tenant_id')::uuid);
```

**S3 Bucket Security: Principle of Least Privilege**

Never trust default settings. Apply layers:

1. Block Public Access at account level (not just bucket)
2. Bucket policy: Explicit allow for specific principals
3. VPC endpoints: Force private traffic (no internet path)
4. Encryption: SSE-S3 or SSE-KMS
5. Versioning: Prevent accidental deletion
6. MFA delete: Require MFA to delete object versions

**Example secure S3 bucket policy:**
```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "EnforceSSLOnly",
      "Effect": "Deny",
      "Principal": "*",
      "Action": "s3:*",
      "Resource": ["arn:aws:s3:::my-bucket/*", "arn:aws:s3:::my-bucket"],
      "Condition": {
        "Bool": {"aws:SecureTransport": "false"}
      }
    },
    {
      "Sid": "AllowAppToRead",
      "Effect": "Allow",
      "Principal": {
        "AWS": "arn:aws:iam::ACCOUNT_ID:role/app-role"
      },
      "Action": ["s3:GetObject"],
      "Resource": "arn:aws:s3:::my-bucket/uploads/*"
    },
    {
      "Sid": "DenyUnencryptedUploads",
      "Effect": "Deny",
      "Principal": "*",
      "Action": "s3:PutObject",
      "Resource": "arn:aws:s3:::my-bucket/*",
      "Condition": {
        "StringNotEquals": {
          "s3:x-amz-server-side-encryption": "AES256"
        }
      }
    }
  ]
}
```

### Application Architecture

**API Gateway Pattern**

The API Gateway is your first line of application defense:

1. Authentication: Validate JWT/bearer token, verify signature
2. Rate limiting: Per-user, per-IP, per-endpoint
3. Input validation: Schema validation, size limits
4. Request transformation: Add correlation IDs, extract user context
5. Audit logging: Log all requests with response codes

Use: AWS API Gateway, Kong, Envoy, Nginx

**Sidecar Proxy Pattern**

Deploy a sidecar proxy (Envoy, Linkerd) alongside each service:
- Handles encryption (TLS, mTLS)
- Enforces network policies
- Retries and circuit breaking (without leaking error details)
- Observability built-in: request tracing, metrics
- Injection point for security policy (no code changes to services)

**Event-Driven Architecture with Message Signing**

When systems communicate via events (Kafka, RabbitMQ, SNS):
- Sign every event with a private key (HMAC-SHA256 or RSA)
- Verifying consumer checks signature before processing
- Prevents event tampering and spoofing of event source
- Include event ID and timestamp to prevent replay attacks

Example:
```python
import hmac
import hashlib
import json

event = {"user_id": 123, "action": "purchase", "ts": 1680000000}
secret = "shared-secret-key"

# Producer signs
message = json.dumps(event)
signature = hmac.new(secret.encode(), message.encode(), hashlib.sha256).hexdigest()

# Consumer verifies
def verify_event(message, signature):
    expected = hmac.new(secret.encode(), message.encode(), hashlib.sha256).hexdigest()
    return hmac.compare_digest(signature, expected)
```

**Circuit Breaker Pattern (Info-Lean Failures)**

When a downstream service fails, fail fast and do not leak error details:

Bad:
```
GET /checkout → calls payment service → times out after 30s
GET /checkout → "Error: POST to https://payment-api.internal:3000/charge failed"
```

Good:
```
GET /checkout → calls payment service → fails after 3 retries → returns 503 Service Unavailable
Logs (internal only): payment-api timeout after 30s, circuit breaker opened
Metrics: payment_service_failures_total++, payment_service_latency
```

The error response tells the client nothing about your infrastructure.

**Immutable Infrastructure**

Never patch a running instance. Instead:
1. Build new AMI with patch
2. Launch new instances from AMI
3. Terminate old instances
4. Update load balancer

Benefits:
- Patch failures are recoverable (old instances still running)
- Audit trail: know exactly what code is running
- Testing: new image tested before prod deployment
- Rollback: simple (terminate new, keep old)

### Identity Architecture

**Centralized Identity Provider**

Do not build auth yourself. Use Okta, Azure AD, Auth0, Google Workspace:
- Single source of truth for user identity
- MFA built-in
- Password policies enforced centrally
- User lifecycle management (provisioning/deprovisioning)
- Audit logs of all authentication events
- Support for federation (SAML, OIDC)

**OAuth2/OIDC Flow Selection**

Use the right flow for each situation:

1. **Authorization Code Flow** (user-facing web apps)
   - User logs in at identity provider
   - Provider returns authorization code
   - App backend exchanges code for token
   - Most secure for web apps, prevents token exposure in browser

2. **PKCE Flow** (single-page apps / mobile)
   - SPA cannot securely store client secret
   - PKCE adds code challenge to prevent interception
   - Required for SPAs and mobile, optional for confidential clients (use it anyway)

3. **Client Credentials Flow** (service-to-service)
   - Service A authenticates to Service B using client_id + client_secret
   - No user involved
   - Use for scheduled jobs, cron tasks, API-to-API

4. **Implicit Flow** (DEPRECATED)
   - Never use. Tokens exposed in URL fragment.

**Service-to-Service Authentication**

Three options in order of preference:

1. **mTLS + SPIFFE** (best)
   - Each service has a certificate identifying it
   - Certificates automatically rotated
   - Mutual TLS encrypts and verifies both sides
   - Example: Istio service mesh

2. **JWT + Public Key** (good)
   - Service A signs JWT with private key
   - Service B verifies with Service A's public key
   - Example: OAuth2 client credentials flow

3. **API Key** (acceptable, not ideal)
   - Service A sends API key with request
   - Service B validates key
   - Issue: keys are long-lived, rotation is manual
   - Use only if mTLS/JWT not available

**Workload Identity: Avoid Long-Lived Keys**

Old approach: Create service account, generate long-lived key, store in .env
- Problem: Key theft = full account compromise, revocation requires code deploy

New approach: Workload identity (GCP Workload Identity, AWS IRSA, Azure Managed Identity)
- Service runs with short-lived credentials (< 1 hour)
- Credentials automatically refreshed
- No key storage needed
- Binding tied to workload identity (Kubernetes pod, Lambda function)

Example (GCP):
```yaml
apiVersion: v1
kind: ServiceAccount
metadata:
  name: app-sa
  namespace: production
---
apiVersion: iam.cnrm.cloud.google.com/v1beta1
kind: IAMServiceAccount
metadata:
  name: app-gsa
spec:
  displayName: Production App
---
apiVersion: iam.cnrm.cloud.google.com/v1beta1
kind: IAMPolicy
metadata:
  name: app-gsa-workload-binding
spec:
  resourceRef:
    apiVersion: iam.cnrm.cloud.google.com/v1beta1
    kind: IAMServiceAccount
    name: app-gsa
  bindings:
  - role: roles/iam.workloadIdentityUser
    members:
    - serviceAccount:PROJECT_ID.svc.id.goog[production/app-sa]
```

---

## Anti-Patterns & Real-World Breaches

Learn from failures. Each breach taught the industry a painful lesson.

### The Flat Network — Target 2013

**What went wrong:**
- HVAC vendor had the same network access as POS systems
- Vendor's credentials were compromised
- Attacker pivoted from HVAC network to POS systems
- 40 million credit card numbers stolen

**Why it happened:**
- Network was flat: all devices on same VLAN
- No micro-segmentation
- Vendor had more access than needed

**Secure alternative:**
- Isolate vendor network completely (separate VLAN, separate security group)
- Vendors access only the APIs they need (API key with limited scope)
- Network segmentation: POS systems on isolated subnet, cannot reach other subnets
- Micro-segmentation: Use service mesh to enforce which services talk to which
- Least privilege: Vendor account can only read/write to HVAC-related resources

### Public Cloud Storage — Capital One 2019

**What went wrong:**
- Server-side request forgery (SSRF) vulnerability allowed attacker to query metadata service
- EC2 metadata service returned temporary AWS credentials
- IAM role was overprivileged (s3:*)
- Attacker copied 147 million account records from S3 to attacker-controlled bucket

**Why it happened:**
- Developer did not fix SSRF vulnerability
- IAM role was created once and never reviewed
- S3 bucket policy did not block public access
- No MFA delete on sensitive objects

**Secure alternative:**
- Use IMDSv2 (requires token header, not accessible to SSRF from app layer)
- Scoped IAM policy: Allow only s3:GetObject on specific bucket + prefix
- S3 Block Public Access enabled at account level (prevents ANY public-facing bucket)
- Use KMS encryption + separate key access policy (attacker cannot decrypt)
- VPC endpoint for S3 (traffic never leaves AWS network)
- CloudTrail logs track all API calls (would have detected unauthorized copying)

### Supply Chain Compromise — SolarWinds 2020

**What went wrong:**
- Attackers compromised SolarWinds build system
- Injected backdoor into legitimate software (Orion platform)
- Users trusted the software (signed by SolarWinds)
- 18,000 organizations deployed the malware
- Cost: 15B+ in incident response, remediation, lost productivity

**Why it happened:**
- Build pipeline had no integrity verification
- Code was not signed until final package (not per-commit)
- Developers did not verify code before building
- No supply chain security (vendors trusted implicitly)

**Secure alternative:**
- Sign every commit with developer's GPG key (prevents tampering)
- Verify all commits before build (CI rejects unsigned/unsigned-by-known-developer)
- Reproducible builds: exact same source → exact same binary (detects injected code)
- Code signing: Sign final package with HSM-backed key
- Software Bill of Materials (SBOM): Track all dependencies, detect known vulnerabilities
- Binary attestation: Build system signs attestation that binary came from clean source
- Supply chain security: Require vendors to provide SBOMs, attestations, incident response SLAs

### Logging Blind Spots — Equifax 2017

**What went wrong:**
- Unpatched Apache Struts vulnerability allowed remote code execution (RCE)
- Attackers exfiltrated 147 million records over 76 days
- Incident went undetected for 76 days because logging was not centralized
- Security team did not notice the breach until contacted by external parties

**Why it happened:**
- No centralized logging (logs scattered across systems)
- No SIEM (Security Information and Event Management) to correlate events
- Patch management SLA not enforced (Struts patch was available, not deployed)
- No real-time alerting on anomalies (large data transfers, unusual SQL queries)

**Secure alternative:**
- Centralized logging (ELK, Splunk, CloudWatch)
- SIEM with detection rules: alert on failed patches, suspicious logins, bulk data access
- Patch management SLA: critical patches deployed within 24 hours
- Anomaly detection: baseline normal traffic, alert on deviation
- VPC Flow Logs: track all network traffic, detect exfiltration
- Database activity monitoring: alert on large SELECT queries, data exports
- Regular penetration testing: attempt exploitation before attacker does
- Incident response playbook: steps to take within 1 hour of detection

### Hardcoded Secrets — Uber 2016

**What went wrong:**
- Uber developer committed AWS credentials to a private GitHub repo
- Attacker found repo in GitHub history
- Attacker accessed AWS account and exfiltrated 57 million user records
- Incident publicly disclosed 4 years later (poor disclosure)

**Why it happened:**
- No pre-commit hook to scan for secrets
- Developers were not trained on secret management
- AWS account had overprivileged credentials

**Secure alternative:**
- Pre-commit hook (git-secrets, TruffleHog) scans for common secret patterns
- CI/CD pipeline rejects commits containing secrets
- Developers trained: never commit credentials, even to private repos
- Secrets manager (HashiCorp Vault, AWS Secrets Manager): credentials stored centrally, rotated automatically
- IAM roles for services (no long-lived credentials): Use AssumeRole or workload identity
- AWS API key rotation: Rotate every 90 days
- Access controls: AWS account only accessible via SSO + MFA
- CloudTrail logging: All API calls logged and audited

### Overprivileged Service Accounts

**What went wrong:**
- Lambda function created with AdministratorAccess policy
- Function was compromised via vulnerable dependency
- Attacker had full AWS account access
- Could delete backups, modify other resources, export all data

**Why it happened:**
- Developer took shortcut: grant full access to unblock
- No permission boundary
- IAM policy never reviewed

**Secure alternative:**
- IAM permission boundary: Sets max privileges, policy cannot escalate
- Specific IAM policy: Allow only s3:GetObject, s3:PutObject on specific bucket
- Example policy:
```json
{
  "Version": "2012-10-17",
  "Statement": [{
    "Effect": "Allow",
    "Action": ["s3:GetObject", "s3:PutObject"],
    "Resource": "arn:aws:s3:::my-bucket/uploads/*"
  }]
}
```
- Quarterly access reviews: Check who has what, remove unnecessary permissions
- Temporary credentials: Lambda uses STS AssumeRole, credentials expire after 1 hour
- Workload identity: Credentials tied to Lambda execution role, cannot be used elsewhere

### No Rate Limiting on Login Endpoints

**What went wrong:**
- Login endpoint allowed unlimited attempts
- Attackers used credential stuffing (millions of stolen username/password pairs)
- Thousands of accounts compromised
- Customer trust damaged

**Why it happened:**
- Developer focused on happy path (successful login)
- No consideration for attack scenarios
- No load testing to simulate attack volume

**Secure alternative:**
- API gateway rate limiting: 5 failed attempts per IP → 15-minute lockout
- WAF rule: Block IPs with >10 failed logins/minute
- Account lockout: 5 failed attempts → account locked for 30 minutes
- Progressive delays: Delay each retry exponentially (1s, 2s, 4s, 8s)
- CAPTCHA after 3 failures: Forces human interaction
- Alerting: Alert if single account has >5 failed logins
- Log and monitor: Identify attack sources and block proactively

### Trusting Client-Side Validation

**What went wrong:**
- E-commerce site validated order total only on client (JavaScript)
- Attacker modified JavaScript to set price to 0.01
- Purchased expensive item for penny
- Thousands of fraudulent orders before detected

**Why it happened:**
- Developer assumed users would use the web interface
- Did not consider direct API calls
- No server-side validation

**Secure alternative:**
- Client validation: For UX only (immediate feedback)
- Server validation: For all business logic
- Validate every request: Verify request parameters match business rules
- Example (Node.js):
```javascript
app.post('/checkout', (req, res) => {
  const { item_id, quantity } = req.body;

  // Fetch item from database (never trust client)
  const item = db.getItem(item_id);

  // Recalculate total server-side
  const calculated_total = item.price * quantity;

  // Verify matches client submission
  if (calculated_total !== req.body.total) {
    return res.status(400).send('Invalid request');
  }

  // Process payment
});
```

---

## Architecture Review Checklist

Use this checklist whenever reviewing or designing a system. If you cannot check a box, address it before deployment.

### Network (15 items)
- [ ] VPC with public/private/isolated subnets
- [ ] Security groups follow least privilege (deny by default)
- [ ] NACLs block known attack sources
- [ ] WAF deployed and rules tested
- [ ] DDoS protection enabled (AWS Shield, Cloudflare)
- [ ] Network segmentation for sensitive data (isolated subnet)
- [ ] Service mesh deployed (Istio/Linkerd) with mTLS
- [ ] VPC Flow Logs enabled (for forensics)
- [ ] No SSH access directly to instances (bastion/ZTNA only)
- [ ] S3 endpoints use VPC endpoints (traffic stays internal)
- [ ] No hardcoded IP addresses in security groups
- [ ] Egress filtering: restrict outbound traffic to necessary destinations
- [ ] All external communication uses TLS 1.3+
- [ ] Perfect forward secrecy enabled (ephemeral keys)
- [ ] Certificate pinning for critical services

### Data (12 items)
- [ ] Encryption at rest: AES-256 enabled for all storage
- [ ] Encryption keys in separate KMS, not in code
- [ ] Keys rotated yearly
- [ ] Encryption in transit: TLS 1.3+ for all external traffic
- [ ] mTLS for service-to-service communication
- [ ] Database encryption enabled
- [ ] S3 Block Public Access enabled at account level
- [ ] S3 versioning enabled on sensitive buckets
- [ ] S3 MFA delete enabled
- [ ] Data classification tiers defined (Public/Internal/Confidential/Restricted)
- [ ] Database has row-level security (RLS) if multi-tenant
- [ ] Backups encrypted and stored in separate region

### Authentication (10 items)
- [ ] Centralized identity provider (Okta/Azure AD)
- [ ] MFA required for all human access
- [ ] OAuth2/OIDC correctly implemented (auth code flow for web apps, PKCE for SPA)
- [ ] Service-to-service auth: mTLS or JWT (not API keys)
- [ ] Workload identity (short-lived credentials) for services
- [ ] No long-lived API keys (rotate every 90 days)
- [ ] No hardcoded credentials anywhere
- [ ] Session tokens have expiration (<1 hour)
- [ ] Login rate limiting: 5 failed attempts → lockout
- [ ] Login alerting: notify on unusual access patterns

### Authorization (8 items)
- [ ] IAM policies follow least privilege
- [ ] No wildcard actions (s3:*, ec2:*)
- [ ] No wildcard resources (*) unless necessary
- [ ] Permission boundaries set for all roles
- [ ] API authorization checked on every request
- [ ] Database authorization via row-level security
- [ ] Quarterly access reviews and revocation
- [ ] Service-to-service calls verified (no implicit trust)

### Secrets (8 items)
- [ ] Secrets manager deployed (Vault, AWS Secrets Manager)
- [ ] All credentials stored in secrets manager (not .env files)
- [ ] Pre-commit hook scans for secrets (git-secrets, TruffleHog)
- [ ] CI/CD pipeline rejects commits with hardcoded secrets
- [ ] Secrets rotated automatically every 90 days
- [ ] Secrets access logged and audited
- [ ] Dev/staging/prod have separate secrets
- [ ] Old/revoked secrets deleted after rotation

### Logging & Monitoring (12 items)
- [ ] Centralized logging (ELK, Splunk, CloudWatch)
- [ ] All authentication attempts logged (success and failure)
- [ ] All API requests logged with request ID + user context
- [ ] Database access logged (who accessed what, when)
- [ ] Changes logged (config, IAM, firewall rules)
- [ ] Logs retain timestamps in UTC
- [ ] Logs tamper-proofed (write-once, if possible)
- [ ] SIEM deployed with detection rules
- [ ] Alerting on anomalies (failed logins, bulk data access, lateral movement)
- [ ] CloudTrail/audit logging for all API calls
- [ ] VPC Flow Logs captured and analyzed
- [ ] Log retention policy matches compliance requirement

### Incident Response (7 items)
- [ ] Incident response playbook documented
- [ ] On-call rotation defined (who responds when)
- [ ] Communication channels ready (Slack, PagerDuty)
- [ ] Forensics snapshots: can snapshot running system without losing evidence
- [ ] Recovery playbook: steps to restore from backup
- [ ] Disaster recovery tested (quarterly)
- [ ] Post-incident review process defined

### Disaster Recovery (6 items)
- [ ] RPO (recovery point objective) defined: max data loss acceptable
- [ ] RTO (recovery time objective) defined: max downtime acceptable
- [ ] Backups automated and tested (monthly restore drills)
- [ ] Backups encrypted and stored in separate region
- [ ] Backup access requires separate approval
- [ ] Restore procedures documented and tested

### Third-Party & Compliance (9 items)
- [ ] Vendor risk assessment (security questionnaire)
- [ ] Vendor contracts include security requirements and SLAs
- [ ] Vendor integrations isolated (separate API key, least privilege)
- [ ] Vendor access logged and monitored
- [ ] Vendor is audited (SOC2, ISO 27001)
- [ ] Data processing agreements (DPAs) signed (if handling PII)
- [ ] Compliance requirements mapped to architecture (HIPAA, SOC2, PCI)
- [ ] Regular compliance audits (quarterly)
- [ ] Penetration testing (annual, with authorized testers only)

---

## Threat Modeling with STRIDE

Use STRIDE to systematically identify threats in your architecture. For each threat, specify mitigating controls.

### STRIDE Categories

| Threat | Definition | Example | Mitigation |
|--------|-----------|---------|-----------|
| **S**poofing | Attacker impersonates someone else | Fake API key, compromised JWT | Authentication controls: MFA, signature verification, mTLS |
| **T**ampering | Attacker modifies data in transit or at rest | Man-in-the-middle, database tampering | Integrity controls: encryption, signatures, checksums, audit logs |
| **R**epudiation | Attacker denies they performed an action | "I didn't delete those records" | Logging/audit controls: immutable logs, digital signatures, audit trail |
| **I**nformation Disclosure | Attacker reads sensitive data | Database breach, API leaks PII | Encryption/access controls: TLS, encryption at rest, row-level security |
| **D**enial of Service | Attacker makes system unavailable | DDoS, resource exhaustion | Availability controls: rate limiting, auto-scaling, DDoS protection |
| **E**levation of Privilege | Attacker gains higher privileges than allowed | Privilege escalation, insecure direct object references | Authorization controls: least privilege, input validation |

### Worked Example: E-Commerce Checkout API

**System: POST /checkout (charge customer's card)**

Architecture: User → API Gateway → Order Service → Payment Service → Stripe API

**STRIDE Analysis:**

**Spoofing: Attacker impersonates legitimate user**
- Threat: Attacker sends checkout request with victim's user ID
- Mitigation: API Gateway requires OAuth2 token + MFA. Order Service logs who made request.

**Tampering: Attacker modifies order data in transit**
- Threat: Attacker intercepts request, changes order amount from 100 to 1
- Mitigation: TLS 1.3 encrypts request. Server recalculates total and verifies. Message signing (HMAC).

**Repudiation: Customer claims they never made the purchase**
- Threat: Attacker buys item, customer denies it
- Mitigation: Immutable audit log of checkout request (user ID, IP, amount, timestamp). Email confirmation. Database transaction log.

**Information Disclosure: Attacker reads payment card number**
- Threat: Log file contains "card_number: 4111111111111111"
- Mitigation: Never log full card number (log last 4 digits only). PCI DSS compliance. Tokenization (Stripe handles card, app never sees full number).

**Denial of Service: Attacker makes checkout unavailable**
- Threat: Attacker sends millions of requests, exhausts capacity
- Mitigation: API Gateway rate limiting (100 requests/minute per user). WAF DDoS protection. Auto-scaling to handle load.

**Elevation of Privilege: Attacker gains admin capabilities**
- Threat: Attacker compromises Order Service, now can access other customers' orders
- Mitigation: Least privilege: Order Service has select/insert/update on orders table only, cannot access admin tables. Row-level security filters orders by user_id.

---

## Cross-References

For implementation details, see related security skills:

- **Secure Auth & Secrets**: Implementation details for OAuth2/OIDC, secret rotation, certificate management
- **Secure Coding**: Input validation, output encoding, secure serialization, dependency management
- **Secure Ops & Compliance**: Patch management, incident response, audit procedures, compliance documentation

---

## Summary

Secure architecture is the foundation of security engineering. Do not bolt on security later. Build it in from the start.

Apply these principles: defense in depth, zero trust, least privilege, fail-safe defaults, complete mediation, separation of duties.

Map your architecture to NIST 800-53 and SOC2 controls. Use battle-tested patterns: VPC segmentation, service mesh with mTLS, API gateway, workload identity, centralized logging.

Learn from breach history. Every attack teaches a lesson; apply those lessons to your systems.

Review your architecture with the 50+ item checklist. Use STRIDE threat modeling. Document your security decisions. Make security every engineer's responsibility.

Security is not a destination; it is a continuous practice.
