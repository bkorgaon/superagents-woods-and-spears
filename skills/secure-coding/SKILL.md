---
name: secure-coding
description: Write secure code that prevents OWASP Top 10 vulnerabilities, injection attacks, and common security flaws. Use this skill whenever writing application code, building APIs, handling user input, working with databases, processing files, rendering HTML, making HTTP requests, or implementing any business logic. Also trigger when the user mentions 'security,' 'vulnerability,' 'injection,' 'XSS,' 'CSRF,' 'SQL injection,' 'input validation,' 'sanitization,' 'OWASP,' 'pen test,' 'security audit,' or asks 'is this code secure.' This skill should be consulted for ALL code generation to ensure security is built in from the start, not bolted on later.
---

# Secure Coding Practices and Vulnerability Prevention

Security must be built into code from the start, not retrofitted later. This skill provides defense strategies for the OWASP Top 10 (2021) and common attack patterns across all programming languages.

## Core Principle: Defense in Depth

Never rely on a single security control. Layer multiple defenses:
1. Input validation (deny by default)
2. Authentication and authorization
3. Output encoding
4. Error handling
5. Logging and monitoring
6. Dependency management

Write code assuming attackers will try to misuse every input and feature.

---

## A01: Broken Access Control

Access control failures occur when users can access resources they shouldn't. This is the most common vulnerability in OWASP Top 10.

**Why it's critical:** A single broken access check can expose all user data, bypassing all other security controls.

### Principle: Deny by Default

Every data access must verify the requester has legitimate ownership or permissions.

### Broken Access Control Patterns (IDOR)

**Pattern: Insecure Direct Object References (IDOR)**

An attacker guesses or enumerates object IDs to access other users' data.

BAD example (No ownership verification):
```javascript
// BAD: Any authenticated user can read any invoice
app.get('/api/invoices/:id', async (req, res) => {
  const invoice = await Invoice.findById(req.params.id);
  res.json(invoice);
});

// Attack: Attacker requests GET /api/invoices/2 to read someone else's invoice
```

GOOD example (Ownership enforcement):
```javascript
// GOOD: Verify the user owns this invoice
app.get('/api/invoices/:id', async (req, res) => {
  const invoice = await Invoice.findOne({
    _id: req.params.id,
    userId: req.user.id  // Scoped to the authenticated user
  });
  if (!invoice) return res.status(404).json({ error: 'Not found' });
  res.json(invoice);
});
```

### Apply Ownership Checks to Every Query

Enforce data ownership at the database layer, not the application layer.

```python
# BAD: Ownership check only in application logic
def get_user_profile(user_id):
    profile = User.query.get(user_id)
    if profile.owner_id == current_user.id:  # Too late — query already executed
        return profile
    return None

# GOOD: Ownership baked into the query
def get_user_profile(user_id):
    profile = User.query.filter_by(
        id=user_id,
        owner_id=current_user.id  # Enforced at query time
    ).first()
    if not profile:
        return None
    return profile
```

### Directory Listing and Enumeration

Disable directory listing on web servers and validate that path traversal attacks fail.

```
# BAD: Server lists directory contents
GET /uploads/
→ 200 OK
  invoice-12345.pdf
  invoice-67890.pdf
  (attacker learns valid IDs)

# GOOD: Deny directory listing, require full path + authorization
GET /uploads/
→ 403 Forbidden

GET /uploads/invoice-12345.pdf
→ Must verify user owns invoice-12345
```

### Rate Limiting for APIs

Prevent brute-force enumeration by rate-limiting API endpoints, especially authentication and data access endpoints.

```javascript
const rateLimit = require('express-rate-limit');

const limiter = rateLimit({
  windowMs: 15 * 60 * 1000,  // 15 minutes
  max: 100,                    // 100 requests per window
  message: 'Too many requests, please try again later',
  standardHeaders: true,
  legacyHeaders: false,
});

app.get('/api/invoices/:id', limiter, async (req, res) => {
  // ... ownership check ...
});
```

---

## A02: Cryptographic Failures

Cryptographic failures expose sensitive data through weak encryption, insecure storage, or unencrypted transmission.

**Why it matters:** Even perfect application code fails if data in transit or at rest is unencrypted or poorly encrypted.

### TLS/HTTPS for All Data in Transit

Never transmit sensitive data over unencrypted HTTP. Use TLS 1.2 or higher.

```
# BAD: HTTP exposes all traffic
GET http://api.example.com/user/password-reset
→ Attacker on shared WiFi captures token

# GOOD: HTTPS encrypts in transit
GET https://api.example.com/user/password-reset
→ Attackers see only encrypted handshake, not token
```

Enforce HTTPS at the server level:

```javascript
// Redirect HTTP to HTTPS
app.use((req, res, next) => {
  if (req.header('x-forwarded-proto') !== 'https') {
    return res.redirect(301, `https://${req.header('host')}${req.url}`);
  }
  next();
});
```

### Encryption at Rest: AES-256-GCM

Encrypt sensitive data stored in databases or files.

**Never use ECB mode.** ECB encrypts identical plaintext blocks to identical ciphertext blocks, revealing patterns. (Conceptually: encrypting an image with ECB preserves the image outline — the "ECB penguin" problem.)

```python
# BAD: ECB mode leaks patterns, DES is obsolete
from Crypto.Cipher import DES
key = b'12345678'
cipher = DES.new(key, DES.MODE_ECB)
encrypted = cipher.encrypt(plaintext)

# GOOD: AES-256-GCM with random nonce
from cryptography.hazmat.primitives.ciphers.aead import AESGCM
import os

key = AESGCM.generate_key(bit_length=256)
aesgcm = AESGCM(key)
nonce = os.urandom(12)  # 96-bit nonce, generated fresh each time
associated_data = b'user_id=12345'    # Optional: encrypt metadata

ciphertext = aesgcm.encrypt(nonce, plaintext, associated_data)
# Store: nonce || ciphertext (prepend nonce to ciphertext so you can retrieve it during decryption)

# Decryption
plaintext = aesgcm.decrypt(nonce, ciphertext, associated_data)
```

### Never Implement Your Own Cryptography

Use well-maintained cryptographic libraries:
- **Python:** `cryptography` library
- **Node.js:** `crypto` (built-in), `libsodium.js`
- **Go:** `crypto/aes`, `crypto/rand`
- **Java:** `javax.crypto`, Bouncy Castle
- **PHP:** `libsodium` (built-in since PHP 7.2)

Libraries are regularly audited and patched. Your implementation will have bugs.

---

## A03: Injection

Injection vulnerabilities occur when untrusted input is interpreted as code. The attacker changes the structure or meaning of a command.

### SQL Injection

SQL injection happens when user input is concatenated into SQL queries.

**Python:**
```python
# BAD: String concatenation — SQL injection
name = request.form.get('name')
cursor.execute(f"SELECT * FROM users WHERE name = '{name}'")
# Attack: name = "'; DROP TABLE users; --"
# Results in: SELECT * FROM users WHERE name = ''; DROP TABLE users; --'

# GOOD: Parameterized query (prepared statement)
name = request.form.get('name')
cursor.execute("SELECT * FROM users WHERE name = %s", (name,))
```

**Node.js:**
```javascript
// BAD: Template literals with user input
const email = req.body.email;
db.query(`SELECT * FROM users WHERE email = '${email}'`);

// GOOD: Parameterized query with placeholders
const email = req.body.email;
db.query('SELECT * FROM users WHERE email = $1', [email]);
```

**Go:**
```go
// BAD: String concatenation
id := r.URL.Query().Get("id")
rows, err := db.Query("SELECT * FROM users WHERE id = " + id)

// GOOD: Parameterized query
id := r.URL.Query().Get("id")
rows, err := db.Query("SELECT * FROM users WHERE id = $1", id)
```

**Why parameterized queries work:** The SQL structure (the query template) is sent to the database first. User data is sent separately, so it's never interpreted as SQL code.

### Command Injection

Never use `shell=True` or pass unvalidated strings to shell commands.

```python
# BAD: shell=True allows command injection
filename = request.files.get('filename')
os.system(f"convert {filename} output.pdf")
# Attack: filename = "input.jpg; rm -rf /"

# GOOD: Use subprocess with argument list, no shell
import subprocess
filename = request.files.get('filename')
subprocess.run(["convert", filename, "output.pdf"], check=True)
# Even if filename = "input.jpg; rm -rf /", it's treated as a single filename argument
```

### NoSQL Injection

NoSQL databases are vulnerable if user input becomes part of query objects.

```javascript
// BAD: User input becomes part of MongoDB query
const username = req.body.username;
const password = req.body.password;
db.users.find({ username: username, password: password });
// Attack: Send JSON {"username": "admin", "password": {"$ne": ""}}
// Query becomes: {username: "admin", password: {$ne: ""}}
// This matches any user with username "admin" and any password != ""

// GOOD: Validate and convert to strings
const username = String(req.body.username);
const password = String(req.body.password);
db.users.find({ username: username, password: password });
// Now "$ne" is treated as a literal string, not an operator
```

### Template Injection (SSTI)

Server-Side Template Injection occurs when user input is embedded directly into template engines without escaping.

```python
# BAD: User input in Jinja2 template
from flask import Flask, render_template_string

user_input = request.args.get('name')
template = f"Hello {user_input}"
return render_template_string(template)
# Attack: name = "{{ 7 * 7 }}" returns "Hello 49"
# Attack: name = "{{ config }}" returns application configuration
# Attack: name = "{{ ''.__class__.__mro__[1].__subclasses__()[396]('id') }}" executes system commands

# GOOD: Use template variables, not string formatting
template = "Hello {{ name }}"
return render_template_string(template, name=user_input)
# Jinja2 auto-escapes variables; {{ name }} is treated as data, not template code
```

---

## A04: Insecure Design

Insecure design flaws cannot be fixed by secure code alone. They're architectural weaknesses.

**Examples:**
- Account recovery asks "What's your mother's maiden name?" — predictable, publicly discoverable
- Forgot password emails contain reset token in body — anyone who intercepts email has reset access
- No rate limiting on login — allows unlimited brute-force attempts
- Users can change email without confirming new email — account takeover via email change

**Defense:**
Perform threat modeling before writing code. Document:
- What data needs protection?
- Who are the attackers?
- What are the attack vectors?
- What is the acceptable risk level?

Reference the secure-architecture skill for threat modeling guidance.

---

## A05: Security Misconfiguration

Misconfiguration exposes systems through unnecessary features, default credentials, or verbose error messages.

### Remove Default Credentials

Change all default passwords on deployment:
- Database root password
- Admin panel passwords
- SSH keys
- API keys

### Disable Unnecessary Services and Ports

```bash
# BAD: Unnecessary services running
netstat -tulpn
tcp  0  0 0.0.0.0:3306  0.0.0.0:*  LISTEN  (MySQL exposed)
tcp  0  0 0.0.0.0:6379  0.0.0.0:*  LISTEN  (Redis exposed)

# GOOD: Firewall blocks non-essential ports
ufw default deny incoming
ufw allow 22/tcp   # SSH
ufw allow 80/tcp   # HTTP
ufw allow 443/tcp  # HTTPS
```

### Generic Error Messages in Production

Detailed error messages leak internal structure to attackers.

```javascript
// BAD: Detailed stack trace visible to users
app.use((err, req, res, next) => {
  res.status(500).json({
    error: err.message,
    stack: err.stack,          // Reveals code structure
    sql: err.sql,              // Leaks SQL queries
    database: err.database     // Leaks database name
  });
});

// GOOD: Generic message for users, detailed logs for operators
app.use((err, req, res, next) => {
  logger.error('unhandled_error', {
    error: err.message,
    stack: err.stack,
    requestId: req.id
  });
  res.status(500).json({
    error: 'Internal server error',
    requestId: req.id  // Users reference this in support tickets
  });
});
```

### Security Headers

Mandatory HTTP headers for all responses:

```
Content-Security-Policy: default-src 'self'; script-src 'self'; style-src 'self' https://fonts.googleapis.com
X-Content-Type-Options: nosniff
X-Frame-Options: DENY
Strict-Transport-Security: max-age=31536000; includeSubDomains; preload
Referrer-Policy: strict-origin-when-cross-origin
Permissions-Policy: camera=(), microphone=(), geolocation=()
```

**What each header does:**

- **Content-Security-Policy:** Only execute scripts from your own domain, not inline or CDNs (unless explicitly whitelisted). Prevents XSS.
- **X-Content-Type-Options: nosniff:** Force browsers to respect Content-Type header; prevents MIME-sniffing attacks.
- **X-Frame-Options: DENY:** Prevent clickjacking by disallowing embedding in iframes.
- **Strict-Transport-Security:** Force HTTPS for 1 year (31536000 seconds) on all subdomains. Prevents downgrade attacks.
- **Referrer-Policy:** Only send referrer to same-origin URLs; prevents leaking sensitive URLs.
- **Permissions-Policy:** Disable unnecessary browser features (camera, microphone, geolocation).

Add these in your web framework or reverse proxy:

```javascript
// Express.js
const helmet = require('helmet');
app.use(helmet());
```

```nginx
# Nginx
add_header Strict-Transport-Security "max-age=31536000; includeSubDomains; preload" always;
add_header X-Content-Type-Options "nosniff" always;
add_header X-Frame-Options "DENY" always;
add_header Content-Security-Policy "default-src 'self'" always;
```

---

## A06: Vulnerable and Outdated Components

Using known-vulnerable dependencies is a common entry point for attackers.

### Pin Dependency Versions

Never use floating version ranges in production.

```json
// BAD: Floating version — unpredictable
{
  "dependencies": {
    "express": "^4.17.0"  // Can install any 4.x version
  }
}

// GOOD: Pinned version — reproducible
{
  "dependencies": {
    "express": "4.18.2"  // Exact version
  }
}
```

### Use Lock Files

Lock files ensure the same versions are installed everywhere (dev, CI, production).

- **Node.js:** `package-lock.json` (npm), `yarn.lock` (yarn)
- **Python:** `Pipfile.lock` (pipenv), `requirements.txt` with pinned versions
- **Go:** `go.sum`
- **Ruby:** `Gemfile.lock`

Commit lock files to version control.

### Automated Vulnerability Scanning

Tools find known vulnerabilities in dependencies:

```bash
# npm
npm audit

# Python
pip-audit

# pip
pip install safety && safety check

# General (SBOM-based)
syft . | grype
```

Integrate scanning into CI/CD:

```yaml
# GitHub Actions
- uses: actions/dependency-review-action@v3
```

### Review Dependency Updates

Don't blindly merge security update PRs. Review:
- Changelog for breaking changes
- Severity of the vulnerability (CVE details)
- Whether the vulnerability affects your code path

```bash
# Check vulnerability details
npm view package-name@version | grep -A 5 "vulnerabilities"

# Or consult CVE databases
# https://nvd.nist.gov/
# https://cve.mitre.org/
```

---

## A07: Identification and Authentication Failures

Authentication failures allow attackers to impersonate users.

**Reference the secure-auth-secrets skill for detailed guidance.**

Quick wins:
- Enforce multi-factor authentication (MFA)
- Use strong, unique passwords (require 12+ characters, no reuse)
- Lock accounts after N failed login attempts (but implement account unlock to prevent DoS)
- Log all authentication events (success, failure, location)
- Never store plaintext passwords — use bcrypt, Argon2, or scrypt

```python
# BAD: Plaintext password in database
password = request.form.get('password')
user = User(email=email, password=password)  # NO!
db.session.add(user)

# GOOD: Hash password with bcrypt
import bcrypt
password = request.form.get('password')
hashed = bcrypt.hashpw(password.encode(), bcrypt.gensalt())
user = User(email=email, password=hashed)
db.session.add(user)

# During login, verify
if bcrypt.checkpw(input_password.encode(), user.password):
    # Login successful
```

---

## A08: Software and Data Integrity Failures

Integrity failures allow attackers to modify code, dependencies, or configurations.

### Verify Checksums and Signatures

When downloading tools or libraries, verify their integrity:

```bash
# BAD: Download and use immediately
wget https://example.com/tool.zip
unzip tool.zip

# GOOD: Verify checksum
wget https://example.com/tool.zip
wget https://example.com/tool.zip.sha256
sha256sum -c tool.zip.sha256
# Output: tool.zip: OK
unzip tool.zip

# GOOD: Verify GPG signature
wget https://example.com/tool.zip
wget https://example.com/tool.zip.asc
gpg --verify tool.zip.asc tool.zip
# Good signature from vendor@example.com
```

### CI/CD Pipeline Security

Protect your build pipeline from tampering:

- Require pull request reviews before merging to main
- Never allow CI configuration to be modified in pull requests without additional review
- Pin CI action versions (`uses: action/checkout@v3`, not `@main`)
- Scan container images for vulnerabilities before pushing to registry
- Sign container images and verify signatures on deployment

```yaml
# BAD: CI allows PR to modify workflow
# (Attacker submits PR that modifies .github/workflows/deploy.yml)

# GOOD: Restrict who can modify workflows
# Use GitHub branch protection rules:
# - Require approval from code owners for .github/workflows/
```

### Subresource Integrity (SRI) for CDN Scripts

When loading libraries from CDNs, verify their content with SRI:

```html
<!-- BAD: No integrity check — CDN could be compromised -->
<script src="https://cdn.example.com/lib.js"></script>

<!-- GOOD: Verify content matches hash -->
<script src="https://cdn.example.com/lib.js"
  integrity="sha384-oqVuAfXRKap7fdgcCY5uykM6+R9GqQ8K/uxSkjRiKarS"
  crossorigin="anonymous"></script>

<!-- If CDN content doesn't match hash, browser rejects it -->
```

---

## A09: Security Logging and Monitoring Failures

Without logs, you can't detect or respond to attacks. Logging also fails if it leaks sensitive data.

### What to Log

Log these authentication and authorization events:

```
Login attempt (success/failure)
Authorization decision (granted/denied)
Input validation failure
Privilege escalation attempts
Configuration changes
Sensitive data access
```

### What NOT to Log

Never log:
- Passwords
- Tokens (API keys, session IDs, JWT)
- Credit card numbers
- Social security numbers
- Private keys
- PII (Personally Identifiable Information)

### Structured Logging

Use structured (JSON) logs for SIEM (Security Information and Event Management) ingestion:

```python
# BAD: Logs reveal secrets
logger.info(f"Login attempt: user={username}, password={password}, ip={ip}")
# Output: Login attempt: user=alice@example.com, password=SecurePass123!, ip=192.168.1.1

# BAD: Logs PII (credit card)
logger.info(f"Payment processed: card={card_number}, amount={amount}")
# Output: Payment processed: card=4111-1111-1111-1111, amount=99.99

# GOOD: Structured, safe logging
import json

logger.info(json.dumps({
    "event": "login_attempt",
    "user": username,
    "ip": request.remote_addr,
    "user_agent": request.headers.get("User-Agent"),
    "success": True,
    "timestamp": datetime.utcnow().isoformat()
}))

# GOOD: Mask sensitive data
logger.info(json.dumps({
    "event": "payment_processed",
    "card_last4": card_number[-4:],  # Only last 4 digits
    "amount": amount,
    "success": True
}))
```

### Real-Time Alerting

Set up alerts for suspicious activity:

```yaml
# Example alert (pseudo-YAML)
alerts:
  - name: brute_force_login
    condition: 10 failed logins from same IP in 5 minutes
    action: block IP, notify security team

  - name: unauthorized_data_access
    condition: user accesses data outside their department
    action: log, notify owner, disable account

  - name: privilege_escalation
    condition: non-admin user executes DROP TABLE
    action: kill connection, incident response
```

---

## A10: Server-Side Request Forgery (SSRF)

SSRF occurs when an application makes HTTP requests to URLs controlled by the attacker, potentially accessing internal services.

### SSRF Attack Example

```python
# BAD: Application fetches user-provided URL
def download_file():
    url = request.args.get('url')
    response = requests.get(url)
    return response.content

# Attack 1: Attacker sends http://169.254.169.254/latest/meta-data/iam/security-credentials/
# → Application fetches AWS credential metadata
# → Attacker gains AWS keys

# Attack 2: Attacker sends http://localhost:6379/
# → Application probes internal Redis server
# → Attacker learns internal infrastructure
```

### SSRF Prevention: Allowlist

Validate URLs against an allowlist of safe destinations:

```python
# GOOD: Allowlist validation
from urllib.parse import urlparse

ALLOWED_HOSTS = {"api.example.com", "cdn.example.com", "files.example.com"}

def download_file():
    url = request.args.get('url')
    parsed = urlparse(url)

    if parsed.hostname not in ALLOWED_HOSTS:
        raise ValueError(f"URL {url} not in allowlist")

    response = requests.get(url)
    return response.content
```

### Block Internal IPs

Even allowlisted URLs should not access internal IPs:

```python
import ipaddress
from urllib.parse import urlparse

BLOCKED_RANGES = [
    ipaddress.ip_network('127.0.0.0/8'),        # Localhost
    ipaddress.ip_network('10.0.0.0/8'),         # Private
    ipaddress.ip_network('172.16.0.0/12'),      # Private
    ipaddress.ip_network('192.168.0.0/16'),     # Private
    ipaddress.ip_network('169.254.0.0/16'),     # Link-local
    ipaddress.ip_network('0.0.0.0/8'),          # Current network
    ipaddress.ip_network('255.255.255.255/32'), # Broadcast
]

def is_blocked(hostname):
    try:
        ip = ipaddress.ip_address(hostname)
        for blocked_range in BLOCKED_RANGES:
            if ip in blocked_range:
                return True
    except ValueError:
        # Not an IP; resolve hostname
        try:
            ip = ipaddress.ip_address(socket.gethostbyname(hostname))
            for blocked_range in BLOCKED_RANGES:
                if ip in blocked_range:
                    return True
        except:
            return True  # Fail closed
    return False

def download_file():
    url = request.args.get('url')
    parsed = urlparse(url)

    if is_blocked(parsed.hostname):
        raise ValueError(f"Access to {parsed.hostname} blocked")

    response = requests.get(url, timeout=5)
    return response.content
```

### Disable or Validate Redirects

If an HTTP request follows redirects, validate the final destination:

```python
# BAD: Follows redirects without validation
response = requests.get(user_url, allow_redirects=True)

# GOOD: Validate redirects
response = requests.get(user_url, allow_redirects=False)
if response.status_code in [301, 302, 303, 307, 308]:
    redirect_url = response.headers.get('Location')
    if is_blocked(urlparse(redirect_url).hostname):
        raise ValueError("Redirect to blocked host")
    response = requests.get(redirect_url)
```

---

## Input Validation: Golden Rules

### Rule 1: Validate on the Server, ALWAYS

Client-side validation is for UX only. Attackers bypass client-side checks by:
- Modifying HTML/JavaScript
- Using curl or Postman to send raw requests
- Disabling JavaScript

```javascript
// BAD: Client-side validation only
function validateForm() {
  if (email.length < 5) {
    alert("Email too short");
    return false;
  }
  fetch('/submit', { body: email });
}

// Attack: Attacker opens Developer Tools, modifies the function, or sends raw request
// fetch('/submit', { body: 'x' })

// GOOD: Client-side validation for UX + server-side validation for security
function validateForm() {
  if (email.length < 5) {
    alert("Email too short");
    return false;
  }
  fetch('/submit', { body: email });
}

// Server:
app.post('/submit', (req, res) => {
  if (!req.body.email || req.body.email.length < 5) {
    return res.status(400).json({ error: 'Invalid email' });
  }
  // Process email
});
```

### Rule 2: Allowlist > Denylist

Allowlisting (rejecting anything not explicitly allowed) is more secure than denylisting (trying to catch all bad patterns).

```python
# BAD: Denylist — easy to bypass
BLOCKED_WORDS = ["<script>", "javascript:", "onerror="]
def sanitize(text):
    for word in BLOCKED_WORDS:
        text = text.replace(word, "")
    return text

# Attack: sanitize("jav<br>ascript:alert('xss')")
# → After removing <script>: "jav<br>ascript:alert('xss')" (attacker uses <br> to bypass)

# GOOD: Allowlist — only allow known-safe patterns
import re
def sanitize_username(username):
    if not re.match(r'^[a-zA-Z0-9_-]{3,20}$', username):
        raise ValueError("Invalid username")
    return username

# Attack: sanitize_username("admin<script>")
# → Rejected (special characters not allowed)
```

### Rule 3: Validate Type, Length, Format, Range

```python
# Validate age
age = request.form.get('age')

# BAD: No validation
user.age = age  # Could be -1, 999, "abc", SQL injection, etc.

# GOOD: Comprehensive validation
try:
    age = int(request.form.get('age'))
    if age < 0 or age > 150:
        raise ValueError("Age must be 0-150")
except (ValueError, TypeError):
    raise ValueError("Age must be an integer")
user.age = age
```

### Rule 4: Use Validation Libraries

Don't write validation from scratch. Use battle-tested libraries:

- **JavaScript:** Joi, Zod, yup
- **Python:** pydantic, marshmallow, WTForms
- **Go:** go-playground/validator
- **Java:** Bean Validation (javax.validation)

```javascript
// Using Zod (TypeScript/JavaScript)
import { z } from 'zod';

const userSchema = z.object({
  email: z.string().email(),
  age: z.number().int().min(0).max(150),
  username: z.string().regex(/^[a-zA-Z0-9_-]{3,20}$/)
});

function createUser(data) {
  const validated = userSchema.parse(data);  // Throws on invalid data
  // Safe to use validated.email, validated.age, etc.
}
```

---

## Output Encoding

Always encode user data before rendering. The encoding depends on context.

### HTML Context

Encode special characters to HTML entities:

```
Input:  <script>alert('xss')</script>
Output: &lt;script&gt;alert('xss')&lt;/script&gt;
Browser renders: <script>alert('xss')</script> (as literal text, not code)
```

```javascript
// BAD: No encoding
app.get('/profile/:id', (req, res) => {
  const bio = "Welcome <script>steal_cookies()</script>";
  res.send(`<html><body>${bio}</body></html>`);
});

// GOOD: React auto-escapes
import React from 'react';
function Profile({ bio }) {
  return <div>{bio}</div>;  // React escapes by default
}

// GOOD: Manual escaping in other frameworks
const escaped = bio
  .replace(/&/g, '&amp;')
  .replace(/</g, '&lt;')
  .replace(/>/g, '&gt;')
  .replace(/"/g, '&quot;')
  .replace(/'/g, '&#x27;');
res.send(`<html><body>${escaped}</body></html>`);
```

### JavaScript Context

Encode for use inside JavaScript strings:

```javascript
// BAD: String interpolation in JavaScript
const userData = request.query.name;
res.send(`<script>var userName = "${userData}";</script>`);
// Attack: name = ""; alert('xss'); var dummy = "
// Results in: var userName = ""; alert('xss'); var dummy = "";

// GOOD: JSON stringify (safe for JavaScript context)
const userData = request.query.name;
res.send(`<script>var userName = ${JSON.stringify(userData)};</script>`);
// JSON.stringify encodes quotes, newlines, etc.
```

### URL Context

Encode for use in URLs:

```javascript
// BAD: No encoding
const redirectUrl = `https://example.com/callback?token=${userToken}`;
// Attack: token = "a&redirect=https://evil.com/"
// Result: https://example.com/callback?token=a&redirect=https://evil.com/

// GOOD: URL encode
const redirectUrl = `https://example.com/callback?token=${encodeURIComponent(userToken)}`;
// Result: https://example.com/callback?token=a%26redirect%3Dhttps%3A%2F%2Fevil.com%2F
```

### CSS Context

Encode for use in CSS:

```javascript
// BAD: No encoding
const color = request.query.color;
res.send(`<style>body { color: ${color}; }</style>`);
// Attack: color = "red; background: url('javascript:alert(1)')"

// GOOD: Use a whitelist of allowed colors
const ALLOWED_COLORS = ['red', 'blue', 'green', 'black', 'white'];
const color = request.query.color;
if (!ALLOWED_COLORS.includes(color)) {
  throw new Error('Invalid color');
}
res.send(`<style>body { color: ${color}; }</style>`);
```

---

## CSRF Prevention (Cross-Site Request Forgery)

CSRF attacks trick users into submitting requests to sites where they're authenticated.

### Synchronizer Token Pattern

Generate a unique, unpredictable token for each user session. Require the token in state-changing requests (POST, PUT, DELETE).

```javascript
// Generate token
app.get('/form', (req, res) => {
  const csrf_token = crypto.randomBytes(32).toString('hex');
  req.session.csrf_token = csrf_token;
  res.send(`
    <form method="POST" action="/transfer">
      <input type="hidden" name="csrf_token" value="${csrf_token}">
      <input type="text" name="amount">
      <button>Transfer</button>
    </form>
  `);
});

// Verify token
app.post('/transfer', (req, res) => {
  if (req.body.csrf_token !== req.session.csrf_token) {
    return res.status(403).json({ error: 'CSRF token invalid' });
  }
  // Process transfer
});
```

### SameSite Cookies

Modern browsers support SameSite cookie attribute, which prevents cookies from being sent in cross-site requests:

```javascript
// Set SameSite on session cookie
app.use(session({
  cookie: {
    httpOnly: true,
    secure: true,      // HTTPS only
    sameSite: 'Strict' // Never sent in cross-site requests
  }
}));

// SameSite values:
// Strict  - Never sent cross-site (most secure)
// Lax     - Sent only in top-level navigation (POST not sent)
// None    - Always sent (requires Secure flag for HTTPS)
```

### Verify Origin and Referer Headers

Check that requests come from expected origins:

```javascript
app.post('/api/transfer', (req, res) => {
  const origin = req.headers.origin;
  const referer = req.headers.referer;

  // Allow only requests from our domain
  if (!origin || !origin.startsWith('https://example.com')) {
    return res.status(403).json({ error: 'CSRF check failed' });
  }

  // Process request
});
```

### Never Use GET for State-Changing Operations

```javascript
// BAD: GET changes state (violates REST, vulnerable to CSRF via image tags)
app.get('/api/transfer', (req, res) => {
  // Transfer money...
});

// Attack: <img src="https://bank.com/api/transfer?to=attacker&amount=1000">

// GOOD: POST/PUT/DELETE for state changes
app.post('/api/transfer', (req, res) => {
  // Transfer money...
});
```

---

## File Upload Security

File uploads introduce multiple risks: malware, storage exhaustion, path traversal, information disclosure.

### Validate File Type by Magic Bytes

Don't trust file extensions — attackers rename executables to .jpg.

```python
import magic

# BAD: Trust extension
if filename.endswith('.jpg'):
    save_file(uploaded_file)

# GOOD: Check magic bytes (file signature)
def validate_image(file_stream):
    mime = magic.from_buffer(file_stream.read(1024), mime=True)
    allowed_types = ['image/jpeg', 'image/png', 'image/gif']
    if mime not in allowed_types:
        raise ValueError(f"Invalid file type: {mime}")
    file_stream.seek(0)
    return True

if validate_image(uploaded_file):
    save_file(uploaded_file)
```

### Set Maximum File Size

```javascript
const maxFileSize = 10 * 1024 * 1024; // 10 MB

app.post('/upload', (req, res) => {
  const fileSize = parseInt(req.headers['content-length']);
  if (fileSize > maxFileSize) {
    return res.status(413).json({ error: 'File too large' });
  }
  // Process upload
});
```

### Store Uploads Outside Webroot

Prevent direct execution of uploaded files:

```
BAD:
  /var/www/html/uploads/shell.php  (web-accessible, executable)

GOOD:
  /var/uploads/shell.php            (outside webroot)
  /var/www/html/files/{random_id}   (web-accessible, no extension)
```

### Generate Random Filenames

Attackers enumerate files using sequential IDs or predictable names.

```python
import uuid

# BAD: Use original filename
original_name = request.files['file'].filename
path = f"/uploads/{original_name}"

# GOOD: Generate random filename, store original name separately
file_id = str(uuid.uuid4())
original_name = request.files['file'].filename
file_path = f"/uploads/{file_id}"
db.store_file(file_id=file_id, original_name=original_name, path=file_path)

# When serving: Send stored file with original filename in Content-Disposition
@app.route('/files/<file_id>')
def download(file_id):
    file_record = db.get_file(file_id)
    return send_file(
        file_record.path,
        as_attachment=True,
        download_name=file_record.original_name
    )
```

### Scan for Malware

```bash
# Use ClamAV for malware scanning
clamscan /uploads/
# Freshclam updates virus signatures daily
```

### Never Execute Uploaded Files

```python
# BAD: Execute uploaded script
os.system(f"python /uploads/{uploaded_file}")

# GOOD: Only serve static content
send_file(f"/uploads/{uploaded_file}", mimetype='application/octet-stream')
```

---

## Dependency Security

### Pre-Commit Hooks for Security Scanning

Catch vulnerabilities before code is committed:

```yaml
# .pre-commit-config.yaml
repos:
  - repo: https://github.com/PyCQA/bandit
    rev: 1.7.4
    hooks:
      - id: bandit
        args: ['-r', 'src/', '-ll']

  - repo: https://github.com/gitleaks/gitleaks
    rev: v8.10.0
    hooks:
      - id: gitleaks

  - repo: https://github.com/hadialqattan/pycln
    rev: v2.1.1
    hooks:
      - id: pycln

  - repo: https://github.com/PyCQA/flake8
    rev: 5.0.4
    hooks:
      - id: flake8
        args: ['--max-line-length=120']
```

### GitHub Actions for Automated Scanning

```yaml
# .github/workflows/security.yml
name: Security Scanning
on: [push, pull_request]

jobs:
  dependency-review:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - uses: actions/dependency-review-action@v3

  sbom:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - uses: anchore/sbom-action@v0
        with:
          format: spdx-json

  container-scan:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - uses: aquasecurity/trivy-action@master
        with:
          image-ref: ${{ env.REGISTRY }}/${{ env.IMAGE_NAME }}
          format: 'sarif'
          output: 'trivy-results.sarif'
```

---

## Error Handling Security

Errors expose internal structure if not handled carefully.

### Never Expose Stack Traces to Users

Stack traces reveal file paths, function names, database queries, and other internal details.

```javascript
// BAD: Stack trace visible to users
app.use((err, req, res, next) => {
  console.error(err);
  res.status(500).json({
    error: err.message,
    stack: err.stack,      // Leaks internal code structure
    file: err.fileName,
    line: err.lineNumber
  });
});

// GOOD: Generic response to users, detailed logs for operators
app.use((err, req, res, next) => {
  const requestId = req.id || crypto.randomUUID();
  logger.error('unhandled_error', {
    requestId,
    error: err.message,
    stack: err.stack,
    url: req.url,
    method: req.method
  });

  res.status(500).json({
    error: 'Internal server error',
    requestId  // Users provide this in support tickets
  });
});
```

### Don't Reveal Whether Usernames Exist

An attacker can enumerate valid usernames by comparing error messages.

```javascript
// BAD: Leaks whether username exists
app.post('/login', async (req, res) => {
  const user = await User.findOne({ email: req.body.email });
  if (!user) {
    return res.status(401).json({ error: 'User not found' });  // Attacker learns email doesn't exist
  }
  if (!bcrypt.compareSync(req.body.password, user.password)) {
    return res.status(401).json({ error: 'Incorrect password' });  // Attacker learns email exists
  }
  res.json({ token: createToken(user) });
});

// GOOD: Generic error message
app.post('/login', async (req, res) => {
  const user = await User.findOne({ email: req.body.email });
  const passwordValid = user && bcrypt.compareSync(req.body.password, user.password);

  if (!passwordValid) {
    return res.status(401).json({ error: 'Invalid email or password' });  // Same for both cases
  }
  res.json({ token: createToken(user) });
});
```

---

## Summary: Security Checklist

Before deploying any code:

- [ ] Input validation on server (allowlist, type/length/format)
- [ ] Output encoding in correct context (HTML/JS/URL/CSS)
- [ ] Ownership verification on all data access
- [ ] No SQL/command/NoSQL injection (parameterized queries)
- [ ] Authentication enforced (MFA enabled, strong password hashing)
- [ ] Authorization checked on every protected resource
- [ ] HTTPS enforced (TLS 1.2+, no downgrade)
- [ ] Security headers set (CSP, HSTS, X-Frame-Options, etc.)
- [ ] CSRF protection enabled (tokens + SameSite cookies)
- [ ] Error messages generic in production (detailed logging)
- [ ] No sensitive data in logs (passwords, tokens, PII)
- [ ] Dependencies pinned and scanned for vulnerabilities
- [ ] File uploads validated (type, size, stored safely)
- [ ] SSRF prevented (URL allowlist, block internal IPs)
- [ ] Rate limiting on brute-forceable endpoints

---

## References

- OWASP Top 10: https://owasp.org/www-project-top-ten/
- OWASP Cheat Sheets: https://cheatsheetseries.owasp.org/
- CWE Top 25: https://cwe.mitre.org/top25/
- NIST Cybersecurity Framework: https://www.nist.gov/cyberframework
- PortSwigger Web Security Academy: https://portswigger.net/web-security
