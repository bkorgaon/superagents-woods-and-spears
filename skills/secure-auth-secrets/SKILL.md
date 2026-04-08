---
name: secure-auth-secrets
description: Implement bulletproof authentication, authorization, and secrets management following OWASP, NIST 800-63, and SOC2 requirements. Use this skill whenever building login systems, implementing OAuth, designing RBAC/ABAC, managing API keys, storing passwords, handling JWTs, configuring SSO, setting up MFA, managing secrets, creating service accounts, or implementing any form of identity verification. Also trigger when the user mentions 'auth,' 'login,' 'password,' 'token,' 'session,' 'API key,' 'secret,' 'credential,' 'permission,' 'role,' 'access control,' or asks 'how should I handle authentication.' This skill prevents the authentication and authorization vulnerabilities behind most major breaches.
---

# Secure Authentication, Authorization, and Secrets Management

## Authentication Best Practices

### Password Handling

**The Golden Rule: NEVER store plaintext passwords.** This is non-negotiable. Every major breach involving password theft either stored plaintext passwords or used inadequate hashing.

#### Why Plaintext Storage Fails

- **RockYou (2009)**: 32 million plaintext passwords stolen. Users reused passwords across sites. Attackers used credential stuffing to compromise millions of accounts.
- **Adobe (2013)**: 150 million password hashes used weak encryption (ECB mode), making them cryptographically reversible. Attackers cracked 1.9 million passwords.
- **LinkedIn (2012)**: 6.5 million password hashes using unsalted SHA-1. Attackers cracked most within hours using precomputed rainbow tables.

**Do not repeat this history.**

#### Correct Algorithm Choice: Use Argon2id

Use **Argon2id** for password hashing. It's purpose-built for passwords and resists GPU/ASIC attacks through memory hardness and time cost.

**Why NOT other algorithms:**
- MD5: Cryptographically broken, instant cracking with commodity hardware.
- SHA-256 (unsalted): Fast algorithms enable brute force. A modern GPU cracks 10 billion SHA-256 hashes per second.
- bcrypt: Good, but slower than Argon2id for same security. Use if Argon2 libraries unavailable.
- scrypt: Memory-hard but harder to tune safely than Argon2id.

#### Argon2id Parameters

Use these parameters to resist current GPU attacks while completing in <1 second per hash:

```
memory_cost=65536 (64 MB per hash)
time_cost=3 (3 iterations)
parallelism=4 (4 parallel threads)
```

This configuration:
- Takes ~500ms per hash on modern hardware (acceptable for login)
- Requires 64 MB RAM per concurrent hash (prevents GPU parallelization)
- Forces attackers to use expensive ASIC hardware, raising attack cost to millions of dollars

#### Implementation Examples

**Python (GOOD):**
```python
from argon2 import PasswordHasher
from argon2.exceptions import VerifyMismatchError

# During registration
ph = PasswordHasher(
    time_cost=3,
    memory_cost=65536,
    parallelism=4,
    hash_len=32,
    salt_len=16
)
password_hash = ph.hash(user_password)
# Store password_hash in database

# During login
try:
    ph.verify(stored_hash, provided_password)
    # Authentication succeeded
except VerifyMismatchError:
    # Authentication failed
    return {"error": "Invalid credentials"}
```

**JavaScript/TypeScript (GOOD):**
```typescript
import argon2 from 'argon2';

// During registration
const passwordHash = await argon2.hash(userPassword, {
  type: argon2.argon2id,
  memoryCost: 65536,
  timeCost: 3,
  parallelism: 4,
  saltLength: 16
});
// Store passwordHash in database

// During login
try {
  const passwordMatch = await argon2.verify(storedHash, providedPassword);
  if (passwordMatch) {
    // Authentication succeeded
  } else {
    // Authentication failed
  }
} catch (err) {
  // Handle hashing error
}
```

**Go (GOOD):**
```go
package main

import "golang.org/x/crypto/argon2"

// During registration
password := []byte(userPassword)
salt := make([]byte, 16) // Use cryptographically secure random salt
hash := argon2.IDKey(password, salt, 3, 65536, 4, 32)
// Store base64(salt + hash) in database

// During login
storedSalt := extractSaltFromDatabase() // First 16 bytes
provided := argon2.IDKey(providedPassword, storedSalt, 3, 65536, 4, 32)
if subtle.ConstantTimeCompare(stored, provided) == 1 {
    // Authentication succeeded
} else {
    // Authentication failed
}
```

#### What NOT to Do

**Python (BAD):**
```python
import hashlib

# ANTI-PATTERN: MD5 - cryptographically broken
hash = hashlib.md5(password.encode()).hexdigest()

# ANTI-PATTERN: SHA-256 unsalted - fast, crackable in seconds
hash = hashlib.sha256(password.encode()).hexdigest()

# ANTI-PATTERN: SHA-256 with same salt everywhere - fails if salt exposed
salt = "mysalt"
hash = hashlib.sha256((salt + password).encode()).hexdigest()
```

**Why these fail:**
- MD5: Precomputed rainbow tables contain every MD5 hash of common passwords.
- SHA-256 unsalted: GPU can test 20 billion combinations per second.
- Shared salt: If database leaks, attacker can precompute hashes for all common passwords once, then look them up.

### Multi-Factor Authentication (MFA)

Require MFA for all privileged accounts. Graduated strength based on risk:

#### TOTP (Time-Based One-Time Password)

**Baseline MFA. Use for general user accounts.**

- User enrolls with Google Authenticator or Authy
- Server generates 30-second rotating 6-digit codes
- User enters code from authenticator app during login
- Phishing-resistant if implemented correctly (code tied to domain)

**Implementation (Python):**
```python
import pyotp
import qrcode

# Generate secret during enrollment
secret = pyotp.random_base32()  # Cryptographically random
totp = pyotp.TOTP(secret)

# Generate QR code for user to scan into authenticator
qr = qrcode.QRCode()
qr.add_data(totp.provisioning_uri(name=user_email, issuer_name='MyApp'))
qr.make()
# Display QR code to user

# User scans, authenticator app stores secret
# Save secret to database encrypted

# During login, verify code
totp = pyotp.TOTP(user_secret)
if totp.verify(user_provided_code):
    # MFA passed
else:
    # MFA failed - too old, wrong code, or replay
```

#### WebAuthn / FIDO2 (Hardware Keys)

**Gold standard. Phishing-resistant, no SIM swap attacks.**

- User enrolls hardware key (YubiKey, Windows Hello, Face ID)
- Public key stored on server
- User proves possession of private key during authentication
- Cryptographically impossible to phish

**When to use:**
- Any high-privilege account (admin, service account, CI/CD)
- Sensitive operations (password resets, API key generation)
- Financial systems, healthcare, government

**Implementation Pattern (JavaScript):**
```javascript
// Enrollment: Create credential
const attestation = await navigator.credentials.create({
  publicKey: {
    challenge: crypto.getRandomValues(new Uint8Array(32)),
    rp: { name: 'MyApp', id: 'myapp.com' },
    user: {
      id: userIdBytes,
      name: userEmail,
      displayName: userName
    },
    pubKeyCredParams: [
      { alg: -7, type: 'public-key' }, // ES256
      { alg: -257, type: 'public-key' } // RS256
    ],
    timeout: 60000,
    attestation: 'direct'
  }
});
// Send attestation to server, validate, store public key

// Authentication: Assert credential
const assertion = await navigator.credentials.get({
  publicKey: {
    challenge: crypto.getRandomValues(new Uint8Array(32)),
    timeout: 60000,
    userVerification: 'preferred'
  }
});
// Send assertion to server, verify signature with stored public key
```

#### SMS OTP (Weakest Option)

**Vulnerable to SIM swapping. Avoid if possible. If required, defend actively.**

- Server sends one-time code via SMS
- User enters code
- Code valid for 10 minutes, single use

**Why it fails:**
- **Twitter CEO Jack Dorsey (2019)**: Attackers SIM-swapped his phone number, gained SMS access, hacked account.
- **Verizon employees (2021)**: Attackers impersonated employees, convinced carrier to port phone numbers.
- Carriers prioritize convenience over security; social engineering works.

**If you must use SMS OTP:**
- Pair with IP geolocation checks (alert if code entered from different country)
- Implement aggressive rate limiting (3 attempts per 24 hours)
- Fall back to recovery codes
- Encourage users to add phone number to carrier account security settings

#### Push Notifications

**Good but vulnerable to MFA fatigue attacks.**

- User gets push notification to approve login
- User taps approve/deny
- Lower friction than entering codes

**Real attack: Uber (2022)**
- Attacker compromised employee password
- Sent dozens of push notifications in rapid succession
- Employee, fatigued, eventually approved attacker's login
- Attacker gained access, stole Uber's code repository

**If you use push notifications:**
- Limit: 3 failed attempts in 5 minutes -> account lockout
- Show context: "Approve login from Chrome on Windows?"
- Require explicit deny, not just ignore notification
- Monitor approval patterns; alert on unusual locations/devices
- Always offer TOTP as alternative

#### Recovery Codes

**Essential backup when MFA device is lost.**

- Generate 10-16 single-use codes during enrollment
- User prints/stores securely
- Can be used instead of MFA device
- Store hashed, like passwords
- Can only be used once

**Implementation (Python):**
```python
import secrets
import hashlib

# During MFA enrollment
recovery_codes_plaintext = [
    secrets.token_urlsafe(8) for _ in range(16)
]
recovery_codes_hashed = [
    hashlib.pbkdf2_hmac('sha256', code.encode(), salt=user_id.encode(), iterations=100000)
    for code in recovery_codes_plaintext
]

# Store recovery_codes_hashed in database with used=False flag

# User displays: "Save these codes: " + recovery_codes_plaintext

# During login with recovery code
provided_code = request.get('recovery_code')
for stored_hash in user_recovery_codes:
    if stored_hash.used == False:
        test_hash = hashlib.pbkdf2_hmac('sha256', provided_code.encode(), salt=user_id.encode(), iterations=100000)
        if test_hash == stored_hash.hash:
            stored_hash.used = True  # Mark as used
            return True
return False
```

### Session Management

Sessions are server-side state representing "this user is authenticated." Implement correctly to prevent session hijacking, fixation, and replay attacks.

#### Session ID Generation

Generate with cryptographically secure random number generator. Minimum 128 bits of entropy (matches password entropy targets).

**Python (GOOD):**
```python
import secrets

# Generate 128-bit session ID (16 bytes)
session_id = secrets.token_urlsafe(32)  # 32 bytes base64-encoded = 256 bits entropy, safe
```

**JavaScript (GOOD):**
```javascript
const sessionId = Array.from(crypto.getRandomValues(new Uint8Array(32)))
  .map(b => b.toString(16).padStart(2, '0'))
  .join('');
```

**Go (GOOD):**
```go
import "crypto/rand"

sessionID := make([]byte, 32)
rand.Read(sessionID)
sessionIDHex := hex.EncodeToString(sessionID)
```

**What NOT to do:**
```python
# BAD: Using time-based IDs
import time
session_id = str(int(time.time() * 1000))  # Predictable

# BAD: Sequential IDs
session_counter = 0
session_id = str(session_counter)  # Attacker can guess all session IDs
```

#### Cookie Security Attributes

Set these attributes on EVERY session cookie:

```
Set-Cookie: session=<128-bit-random-token>; HttpOnly; Secure; SameSite=Strict; Path=/; Max-Age=3600
```

**What each attribute does:**

| Attribute | Purpose | Value |
|-----------|---------|-------|
| HttpOnly | Block JavaScript access (prevent XSS theft) | Must be set |
| Secure | Send only over HTTPS (prevent MITM theft) | Must be set |
| SameSite=Strict | Don't send on cross-site requests (prevent CSRF) | Strict or Lax required |
| Path=/ | Available to entire site | Must be correct |
| Max-Age=3600 | Expires in 1 hour (session timeout) | Set appropriate TTL |
| Domain | Restrict to specific domain (optional) | Use if subdomain isolation needed |

**BAD (vulnerable to multiple attacks):**
```
Set-Cookie: session=<token>
# Missing HttpOnly -> XSS attacker can steal with JavaScript
# Missing Secure -> MITM attacker can capture on HTTP
# Missing SameSite -> CSRF attacker can trick user into cross-site requests
```

#### Session Expiration

Implement two timeouts:

1. **Idle timeout (15-30 minutes)**: Invalidate session if inactive longer than threshold
2. **Absolute timeout (8-12 hours)**: Invalidate session regardless of activity

Why both?
- Idle prevents unattended computers from being hijacked
- Absolute prevents long-lived compromised sessions

**Implementation:**
```python
@app.route('/api/user')
def get_user():
    session = load_session(request.cookies['session'])

    # Check idle timeout
    if time.time() - session['last_activity'] > 1800:  # 30 min
        invalidate_session(session['id'])
        return {'error': 'Session expired'}, 401

    # Check absolute timeout
    if time.time() - session['created_at'] > 43200:  # 12 hours
        invalidate_session(session['id'])
        return {'error': 'Session expired'}, 401

    # Update last activity
    session['last_activity'] = time.time()
    save_session(session)

    return {'user': session['user_id']}
```

#### Server-Side Session Invalidation

**Session logout must invalidate on server, not just delete cookie.**

Reason: If attacker steals session ID before logout, deleted cookie doesn't help. Server-side state prevents reuse.

**BAD (session replayable after logout):**
```javascript
// Frontend only
localStorage.removeItem('session');
// But attacker already has the token
fetch('/api/user', {headers: {'Authorization': 'Bearer ' + stolenToken}})
// Request succeeds if backend doesn't check server-side revocation
```

**GOOD (server revokes session):**
```python
@app.route('/logout', methods=['POST'])
def logout():
    session_id = request.cookies['session']

    # Mark session as revoked in Redis or database
    revoked_sessions.add(session_id)

    # Delete cookie
    response = make_response({'status': 'logged out'})
    response.delete_cookie('session')
    return response

# On every request, check revocation
def verify_session(session_id):
    if session_id in revoked_sessions:
        raise Unauthorized('Session revoked')
    # ... check expiration, etc
```

#### Session Binding (Advanced)

Bind sessions to client fingerprint to prevent session hijacking across different clients:

**What to bind:**
- IP address (user's public IP)
- User-Agent (browser + OS)
- Accept-Language
- Accept-Encoding

**Implementation:**
```python
import hashlib

def compute_fingerprint(request):
    components = [
        request.remote_addr,  # IP
        request.headers.get('User-Agent', ''),
        request.headers.get('Accept-Language', ''),
    ]
    fingerprint_str = '|'.join(components)
    return hashlib.sha256(fingerprint_str.encode()).hexdigest()

def create_session(user_id, request):
    session = {
        'user_id': user_id,
        'fingerprint': compute_fingerprint(request),
        'created_at': time.time(),
        'last_activity': time.time()
    }
    save_session(session)
    return session['id']

def verify_session(session_id, request):
    session = load_session(session_id)
    current_fingerprint = compute_fingerprint(request)
    if session['fingerprint'] != current_fingerprint:
        # Possible hijacking or legitimate IP change
        # For sensitive ops (password reset), require re-authentication
        raise FingerprintMismatch()
```

**Note:** Don't use fingerprinting alone for sensitive ops (VPN users, mobile users on moving networks have changing IP). Combine with MFA.

### JWT (JSON Web Token) Best Practices

JWTs are stateless tokens signed with a secret. Commonly used for stateless APIs and mobile apps.

#### What to ALWAYS Validate

Every JWT validation must check:
1. **Signature**: Verify signature matches token content
2. **Expiration**: Check exp claim is in the future
3. **Issuer**: Verify iss claim matches expected issuer
4. **Audience**: Verify aud claim matches expected audience
5. **Algorithm**: Ensure alg is one of expected algorithms (RS256, ES256, NOT "none")

**Python (GOOD):**
```python
import jwt
from datetime import datetime

def verify_jwt(token, public_key):
    try:
        payload = jwt.decode(
            token,
            public_key,
            algorithms=['RS256', 'ES256'],  # CRITICAL: whitelist algorithms
            audience='myapp',  # Ensure token intended for our app
            issuer='https://auth.myapp.com',  # Verify issuer
            options={'verify_exp': True}  # Verify expiration
        )
        return payload
    except jwt.ExpiredSignatureError:
        raise AuthError('Token expired')
    except jwt.InvalidSignatureError:
        raise AuthError('Invalid signature')
    except jwt.InvalidTokenError as e:
        raise AuthError(f'Invalid token: {e}')
```

**JavaScript (GOOD):**
```typescript
import jwt from 'jsonwebtoken';

function verifyJWT(token: string, publicKey: string): object {
    try {
        return jwt.verify(token, publicKey, {
            algorithms: ['RS256', 'ES256'],  // Whitelist algorithms
            audience: 'myapp',
            issuer: 'https://auth.myapp.com',
            ignoreExpiration: false  // Validate expiration
        });
    } catch (error) {
        throw new AuthError(`JWT verification failed: ${error.message}`);
    }
}
```

#### Algorithm Selection: Signing

Use **RS256 (RSA-SHA256)** or **ES256 (ECDSA-SHA256)** for asymmetric signing (server signs with private key, clients verify with public key).

**NEVER accept "none" algorithm.** This is the most common JWT vulnerability:

**The "alg: none" Attack:**

```
// Attacker receives valid JWT
{
  "alg": "RS256",
  "typ": "JWT",
  "sub": "user123"
}

// Attacker modifies to
{
  "alg": "none",
  "typ": "JWT",
  "sub": "admin"
}

// No signature required with alg=none
// Server that doesn't whitelist algorithms accepts it as valid
```

**Real Example: Auth0 CVE (2016)**
- Multiple applications accepted alg=none
- Attackers could claim any user ID
- Full account takeover possible

**Prevention (required whitelist):**
```python
# GOOD: Whitelist algorithms
jwt.decode(token, key, algorithms=['RS256'])  # Only RS256

# BAD: Accept any algorithm
jwt.decode(token, key)  # VULNERABLE - accepts "none"
```

#### Token Lifetime

Use short-lived access tokens with refresh tokens:

- **Access token**: 15 minutes (JWT, sent in Authorization header)
- **Refresh token**: 7-30 days (opaque token, stored securely server-side)

Why?
- Short access token limits damage if stolen
- If access token compromised, attacker has ~15 minutes
- Refresh token allows seamless re-auth without user knowing

**Implementation:**
```python
@app.route('/login', methods=['POST'])
def login():
    if verify_credentials(email, password):
        # Create short-lived access token
        access_token = jwt.encode({
            'sub': user_id,
            'iss': 'https://auth.myapp.com',
            'aud': 'myapp',
            'exp': datetime.utcnow() + timedelta(minutes=15),
            'type': 'access'
        }, private_key, algorithm='RS256')

        # Create refresh token (server-side, opaque)
        refresh_token = secrets.token_urlsafe(32)
        store_refresh_token(user_id, refresh_token, expires_in=30*24*3600)

        return {
            'access_token': access_token,
            'refresh_token': refresh_token,
            'token_type': 'Bearer',
            'expires_in': 900
        }

@app.route('/refresh', methods=['POST'])
def refresh():
    refresh_token = request.json['refresh_token']
    user_id = verify_refresh_token(refresh_token)  # Server-side check

    if not user_id:
        return {'error': 'Invalid refresh token'}, 401

    # Rotate refresh token (optional but recommended)
    revoke_refresh_token(refresh_token)

    new_refresh_token = secrets.token_urlsafe(32)
    store_refresh_token(user_id, new_refresh_token, expires_in=30*24*3600)

    # Issue new access token
    new_access_token = jwt.encode({
        'sub': user_id,
        'exp': datetime.utcnow() + timedelta(minutes=15),
        'type': 'access'
    }, private_key, algorithm='RS256')

    return {
        'access_token': new_access_token,
        'refresh_token': new_refresh_token
    }
```

#### NEVER Store Sensitive Data in JWT Payload

JWT payload is Base64-encoded, not encrypted. Anyone can decode it.

**BAD (password visible to anyone with token):**
```python
jwt.encode({
    'sub': user_id,
    'password_hash': user_password_hash,  # EXPOSED
    'credit_card': '1234-5678-9012-3456'  # EXPOSED
}, secret, algorithm='HS256')
```

**GOOD (only public data in token):**
```python
jwt.encode({
    'sub': user_id,
    'email': user_email,
    'roles': ['viewer'],
    'exp': datetime.utcnow() + timedelta(minutes=15)
}, secret, algorithm='HS256')
```

#### Avoid JWT as Session Token

**Anti-pattern: Using long-lived JWTs as session tokens with no server-side revocation**

This breaks logout and creates long-lived attack windows:

```python
# BAD: JWT session with no revocation
@app.route('/logout', methods=['POST'])
def logout():
    # Just delete client-side token
    response = make_response({'status': 'logged out'})
    response.delete_cookie('jwt')
    return response

# But attacker with stolen JWT can still use it for hours
# No server-side revocation possible with stateless JWT
```

If you need server-side revocation (logout, permission changes), use **sessions**, not JWTs.

### OAuth2 / OIDC (Single Sign-On)

OAuth2 is the standard for delegated authorization. OIDC adds authentication on top.

#### Use Authorization Code Flow + PKCE

**For ALL clients:** web apps, SPAs, native apps, backends.

Why PKCE? Prevents authorization code interception attacks.

**Flow:**
1. Client creates code_verifier (43-128 chars, random)
2. Client creates code_challenge = BASE64URL(SHA256(code_verifier))
3. Client redirects user to auth server: `GET /authorize?client_id=...&code_challenge=...`
4. User authenticates, authorizes scopes
5. Auth server redirects: `GET /callback?code=...`
6. Client exchanges code + code_verifier for tokens: `POST /token`
7. Auth server verifies: SHA256(code_verifier) == code_challenge
8. Client receives access_token, id_token (OIDC), refresh_token

**JavaScript Implementation:**
```javascript
import { sha256 } from 'js-sha256';

async function startOAuthFlow() {
    // Step 1: Generate PKCE code verifier
    const codeVerifier = generateRandomString(128);
    localStorage.setItem('code_verifier', codeVerifier);

    // Step 2: Create code challenge
    const codeChallenge = btoa(sha256(codeVerifier))
        .replace(/\+/g, '-')
        .replace(/\//g, '_')
        .replace(/=/g, '');

    // Step 3: Redirect to auth server
    const authUrl = new URL('https://auth.myapp.com/authorize');
    authUrl.searchParams.set('client_id', 'my-app-client-id');
    authUrl.searchParams.set('redirect_uri', 'https://myapp.com/callback');
    authUrl.searchParams.set('response_type', 'code');
    authUrl.searchParams.set('scope', 'openid profile email');
    authUrl.searchParams.set('code_challenge', codeChallenge);
    authUrl.searchParams.set('code_challenge_method', 'S256');
    authUrl.searchParams.set('state', generateRandomString(32));  // CSRF protection

    window.location.href = authUrl.toString();
}

// In callback handler (after redirect back)
async function handleCallback() {
    const params = new URLSearchParams(window.location.search);
    const code = params.get('code');
    const codeVerifier = localStorage.getItem('code_verifier');

    // Step 6: Exchange code for tokens
    const response = await fetch('https://auth.myapp.com/token', {
        method: 'POST',
        headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
        body: new URLSearchParams({
            grant_type: 'authorization_code',
            client_id: 'my-app-client-id',
            client_secret: 'my-secret',  // Backend only
            code: code,
            code_verifier: codeVerifier,  // PKCE verification
            redirect_uri: 'https://myapp.com/callback'
        })
    });

    const tokens = await response.json();
    // Store tokens securely
    storeTokens(tokens);
}
```

#### NEVER Use Implicit Flow

**Deprecated. Tokens appear in URL fragment, exposed to:**
- Browser history
- Referrer headers
- Proxy logs
- XSS attacks

**BAD (Implicit Flow):**
```
GET /authorize?response_type=token&client_id=...
# Redirects to: https://myapp.com/callback#access_token=abc123&token_type=Bearer
# Token visible in browser history, logs, XSS-accessible in location.hash
```

**GOOD (Code Flow with PKCE):**
```
GET /authorize?response_type=code&code_challenge=...&client_id=...
# Redirects to: https://myapp.com/callback?code=xyz789
# Code is useless without code_verifier, cannot be replayed across apps
```

#### Validate state Parameter

Prevents CSRF attacks on OAuth callback:

```javascript
// When starting flow, generate random state
const state = generateRandomString(32);
sessionStorage.setItem('oauth_state', state);
// Include in authorize redirect

// In callback handler
const returnedState = params.get('state');
const storedState = sessionStorage.getItem('oauth_state');
if (returnedState !== storedState) {
    throw new Error('Invalid state parameter - CSRF attack prevented');
}
```

#### Validate redirect_uri Strictly

Prevent open redirects that leak authorization codes:

**BAD (allows arbitrary redirects):**
```javascript
// Auth server accepts any redirect_uri with registered domain
registered_domains = ['myapp.com']
if (redirect_uri.includes('myapp.com')) {
    // VULNERABLE: attacker uses redirect_uri=https://myapp.com.attacker.com
}
```

**GOOD (exact match):**
```javascript
registered_redirect_uris = [
    'https://myapp.com/callback',
    'https://myapp.com/auth/google'
]
if (redirect_uri not in registered_redirect_uris) {
    reject('Invalid redirect_uri')
}
```

#### Store Tokens Server-Side When Possible

If you have a backend, store tokens on server, not client:

**Why?**
- Tokens never exposed to XSS
- Can be refreshed server-side without user knowledge
- Revocation is instant
- Easier to rotate secrets

**Pattern:**
```python
# Backend exchanges code for tokens, stores them
@app.route('/callback')
def oauth_callback():
    code = request.args.get('code')

    # Backend exchanges code for tokens
    tokens = exchange_code_for_tokens(code)

    # Store tokens on server
    store_user_tokens(user_id, tokens)

    # Send only session cookie to client
    session = create_session(user_id, request)
    response = make_response({'status': 'authenticated'})
    response.set_cookie('session', session['id'], httponly=True, secure=True)
    return response

# Client only has session cookie, never sees OAuth tokens
```

## Authorization Patterns

Authorization is "what can this authenticated user do?"

### RBAC (Role-Based Access Control)

**Use when:** Clear role hierarchy, well-defined permissions per role.

**Example: Blog platform**
- Admin: Can edit/delete any post, manage users
- Editor: Can edit/delete own posts, publish
- Viewer: Can only read posts

**Implementation:**
```python
@app.route('/api/posts/<post_id>', methods=['DELETE'])
def delete_post(post_id):
    post = get_post(post_id)
    user = get_current_user()

    # Check permission through role
    if user.role == 'admin':
        delete_post(post_id)
        return {'status': 'deleted'}
    elif user.role == 'editor' and post.author_id == user.id:
        delete_post(post_id)
        return {'status': 'deleted'}
    else:
        return {'error': 'Unauthorized'}, 403
```

**Anti-pattern: Checking roles instead of permissions**
```python
# BAD: Role name is permission
if user.role == 'admin':
    delete_database()  # Assumes all admins can do this

# GOOD: Explicit permission check
if user.has_permission('database:delete'):
    delete_database()  # Can be denied even for admins
```

### ABAC (Attribute-Based Access Control)

**Use when:** Complex, context-dependent rules. Decisions based on attributes of user, resource, environment.

**Example: Document sharing**
- User can edit document IF
  - user.role == 'editor' AND
  - user.department == document.department AND
  - document.classification <= user.clearance AND
  - current_time < document.expiration AND
  - user.ip in corporate_network

**Implementation:**
```python
def can_edit_document(user, document, request):
    checks = [
        user.role in ['editor', 'admin'],
        user.department == document.department,
        user.clearance_level >= document.classification,
        datetime.now() < document.expiration_date,
        is_corporate_ip(request.remote_addr)
    ]
    return all(checks)

@app.route('/api/documents/<doc_id>', methods=['PUT'])
def edit_document(doc_id):
    user = get_current_user()
    document = get_document(doc_id)

    if not can_edit_document(user, document, request):
        return {'error': 'Forbidden'}, 403

    # Perform edit
    return {'status': 'updated'}
```

**Tools:** Zanzibar (Google), Open Policy Agent (OPA), Casbin

### ReBAC (Relationship-Based Access Control)

**Use when:** Social graphs, shared resources, flexible delegation.

**Example: Google Docs sharing**
- User can view document IF
  - user == document.owner OR
  - user in document.shared_with OR
  - user.organization == document.organization (shared with org)

**Implementation (Zanzibar-inspired):**
```python
def has_permission(user_id, action, resource_type, resource_id):
    """
    Check if user has permission using relationship tuples
    Examples:
    - user:alice has parent organization:acme
    - organization:acme has member alice
    - document:123 has owner alice
    - document:123 has reader bob (directly shared)
    """

    if action == 'read':
        # Owner can always read
        if relationship_exists(f"document:{resource_id}#owner@user:{user_id}"):
            return True

        # Direct share
        if relationship_exists(f"document:{resource_id}#reader@user:{user_id}"):
            return True

        # Org-level access
        user_orgs = get_relationships(f"user:{user_id}#parent")
        for org in user_orgs:
            if relationship_exists(f"document:{resource_id}#org_reader@{org}"):
                return True

    return False
```

**Tools:** Zanzibar, SpiceDB, Ory/Keto

### Common Authorization Vulnerabilities

#### IDOR (Insecure Direct Object Reference)

**Vulnerability:** User can access resources by guessing/modifying IDs without ownership checks.

**Example:**
```python
# BAD: No ownership check
@app.route('/api/users/<user_id>/orders')
def get_user_orders(user_id):
    # Attacker can set user_id=123 to view another user's orders
    return Order.query.filter_by(user_id=user_id).all()

# GOOD: Verify requesting user owns resource
@app.route('/api/users/<user_id>/orders')
def get_user_orders(user_id):
    requesting_user = get_current_user()
    if int(user_id) != requesting_user.id:
        return {'error': 'Forbidden'}, 403
    return Order.query.filter_by(user_id=user_id).all()
```

**Real case: Facebook (2013)**
- Researchers found users could access other users' private photos by guessing photo IDs
- /photo?id=123 showed any photo, no ownership check
- Patch: Verify user owns photo

#### Broken Function-Level Authorization

**Vulnerability:** Admin endpoints protected on UI but not enforced at API layer.

**Example:**
```python
# BAD: No authorization check on API
@app.route('/api/admin/users', methods=['DELETE'])
def delete_user():
    user_id = request.json['user_id']
    User.query.filter_by(id=user_id).delete()
    return {'status': 'deleted'}

# Attacker finds this endpoint via browser DevTools, calls it directly
# curl -X DELETE /api/admin/users -d '{"user_id": 1}'

# GOOD: Enforce authorization at API layer
@app.route('/api/admin/users', methods=['DELETE'])
def delete_user():
    requesting_user = get_current_user()
    if not requesting_user.has_permission('user:delete'):
        return {'error': 'Forbidden'}, 403

    user_id = request.json['user_id']
    User.query.filter_by(id=user_id).delete()
    return {'status': 'deleted'}
```

#### Mass Assignment / Over-Posting

**Vulnerability:** User modifies request body to set fields they shouldn't be able to change (e.g., role).

**Example:**
```python
# BAD: Blindly update all fields from request
@app.route('/api/profile', methods=['PUT'])
def update_profile():
    user = get_current_user()
    for key, value in request.json.items():
        setattr(user, key, value)  # User can set role='admin'
    db.session.commit()
    return user

# Attacker: PUT /api/profile with {"role": "admin", "name": "Hacker"}
# Now attacker is an admin

# GOOD: Whitelist allowed fields
@app.route('/api/profile', methods=['PUT'])
def update_profile():
    user = get_current_user()
    allowed_fields = {'name', 'bio', 'email'}
    for key in allowed_fields:
        if key in request.json:
            setattr(user, key, request.json[key])
    db.session.commit()
    return user
```

## Secrets Management

Secrets are any credentials needed by application: API keys, database passwords, encryption keys, OAuth tokens, private keys.

### The Immutable Rules

**1. NEVER commit secrets to version control**

- Repositories are often leaked or archived
- GitHub scans commits forever, even after deletion
- Commit history is permanent in cloned repos
- Cost: Uber (2016) — AWS keys committed, attacker accessed massive data

**2. NEVER hardcode secrets in source code**

Same risks as committed secrets plus:
- Compiled binaries contain plaintext strings
- Decompilers extract secrets
- Developers on public WiFi compromise code

**3. NEVER pass secrets via environment variables in production**

Environment variables leak via:
- `/proc/[pid]/environ` — readable by same user
- Core dumps — contain full process memory
- Child process inspection
- Cloud platform logging
- Monitoring/APM agents capture all env vars

**4. NEVER log secrets**

Even accidentally logged tokens are exploitable:
- Log aggregation systems are often less-secured than main app
- Junior devs and contractors have log access
- Breach of log system exposes all secrets ever logged

**Real case: GitLab (2017)**
- Tokens accidentally logged when users entered credentials
- Log files exposed in public S3 bucket
- Attacker gained access to customer databases

**5. NEVER send secrets in URL parameters**

Exposed via:
- Browser history
- Server logs
- Referrer headers (when user clicks link)
- Proxy logs
- Monitoring screenshots

### Where to Store Secrets

Use a dedicated secrets management service:

**AWS (most common)**
- **Secrets Manager**: Database credentials, API keys, JSON secrets
  - Automatic rotation support
  - Fine-grained IAM access control
  - Pricing: $0.40/secret/month + $0.05/request
- **Parameter Store (SSM)**: Configuration, non-critical secrets
  - Free tier: 10,000 parameters
  - Simpler than Secrets Manager

**HashiCorp Vault (self-hosted or cloud)**
- Most flexible
- Dynamic secrets (auto-generated, rotated)
- Multi-cloud support
- Audit logging

**GCP (Google Cloud)**
- Secret Manager
- IAM-native integration
- Auto-encryption at rest

**Azure**
- Key Vault
- Hardware security module (HSM) option

**Smaller teams / Open-source**
- 1Password Connect
- Doppler
- Decipher

### Implementation: Fetching Secrets at Runtime

**Python (AWS Secrets Manager):**
```python
import json
import boto3
from functools import lru_cache

@lru_cache(maxsize=1)
def get_database_credentials():
    """Fetch DB credentials from AWS Secrets Manager"""
    client = boto3.client('secretsmanager', region_name='us-east-1')

    try:
        response = client.get_secret_value(SecretId='prod/database')
        secret = json.loads(response['SecretString'])
        return secret
    except client.exceptions.ResourceNotFoundException:
        raise Exception('Secret not found')

# During app startup
db_config = get_database_credentials()
db = Database(
    host=db_config['host'],
    user=db_config['username'],
    password=db_config['password'],
    database=db_config['dbname']
)
```

**JavaScript/Node.js (AWS Secrets Manager):**
```typescript
import * as AWS from '@aws-sdk/client-secrets-manager';

const client = new AWS.SecretsManager({ region: 'us-east-1' });

async function getDatabaseCredentials() {
    try {
        const response = await client.getSecretValue({
            SecretId: 'prod/database'
        });

        const secret = JSON.parse(response.SecretString);
        return secret;
    } catch (error) {
        throw new Error(`Failed to fetch secret: ${error.message}`);
    }
}

// In async app startup
const dbConfig = await getDatabaseCredentials();
const pool = new Pool(dbConfig);
```

**Go (AWS Secrets Manager):**
```go
package main

import (
	"context"
	"encoding/json"
	"github.com/aws/aws-sdk-go-v2/aws"
	"github.com/aws/aws-sdk-go-v2/config"
	"github.com/aws/aws-sdk-go-v2/service/secretsmanager"
)

func getDatabaseCredentials(ctx context.Context) (map[string]interface{}, error) {
	cfg, _ := config.LoadDefaultConfig(ctx)
	client := secretsmanager.NewFromConfig(cfg)

	result, err := client.GetSecretValue(ctx, &secretsmanager.GetSecretValueInput{
		SecretId: aws.String("prod/database"),
	})
	if err != nil {
		return nil, err
	}

	var secret map[string]interface{}
	json.Unmarshal([]byte(*result.SecretString), &secret)
	return secret, nil
}
```

### Secret Rotation

Automate rotation to limit blast radius if a secret is compromised. Attacker can only use key for time between rotations.

**Pattern 1: Automatic Rotation (AWS Secrets Manager)**
```python
# AWS handles rotation automatically
# Set in Secrets Manager console:
# - Rotation enabled
# - Lambda function to update actual resource
# - Rotation every 30 days

# Lambda function example
def rotate_secret_handler(event, context):
    service_client = boto3.client('secretsmanager')

    secret_id = event['SecretId']
    rotation_token = event['ClientRequestToken']

    # Step 1: Get current secret
    current_secret = service_client.get_secret_value(
        SecretId=secret_id, VersionId=rotation_token, VersionStage='AWSCURRENT'
    )

    # Step 2: Generate new secret
    new_password = generate_random_password()

    # Step 3: Update resource (e.g., database user)
    update_database_password(
        user=current_secret['username'],
        new_password=new_password
    )

    # Step 4: Store new secret in AWS
    service_client.update_secret_version_stage(
        SecretId=secret_id,
        VersionStage='AWSCURRENT',
        MoveToVersionId=rotation_token
    )
```

**Pattern 2: Dual-Key Rotation (databases)**

Rotate credentials without downtime:

```python
# Initial state: one database user
# 1. Create second database user with new password
db.create_user('app_v2', new_password)
db.grant_permissions('app_v2', same_permissions)

# 2. Update app to use new credentials
update_secret('prod/database', {
    'username': 'app_v2',
    'password': new_password
})

# 3. App connects with app_v2, old app_v1 credentials become unused
# 4. After grace period (1 week), delete app_v1
db.drop_user('app_v1')
```

**Pattern 3: Short-Lived Credentials (recommended)**

Use credentials that auto-expire, no manual rotation needed:

```python
# AWS STS: Generate temporary credentials valid 15 minutes
import boto3

sts = boto3.client('sts')
assumed_role = sts.assume_role(
    RoleArn='arn:aws:iam::123456789:role/app-role',
    RoleSessionName='app-session',
    DurationSeconds=900  # 15 minutes
)

credentials = {
    'access_key': assumed_role['Credentials']['AccessKeyId'],
    'secret_key': assumed_role['Credentials']['SecretAccessKey'],
    'session_token': assumed_role['Credentials']['SessionToken'],
    'expires': assumed_role['Credentials']['Expiration']
}

# Credentials automatically invalid after 15 minutes
# No rotation needed
```

### Git Scanning (Prevent Secrets in Commits)

**Pre-commit hook (local developer machine):**

Install `gitleaks` or `trufflehog`:

```bash
# Install gitleaks
brew install gitleaks

# Scan repository before commit
gitleaks detect --source . --verbose
```

**`.pre-commit-config.yaml` (team-wide):**

```yaml
repos:
  - repo: https://github.com/gitleaks/gitleaks
    rev: v8.18.0
    hooks:
      - id: gitleaks
        name: Detect secrets
        entry: gitleaks detect --source . --verbose
        language: system
        stages: [commit]

  - repo: https://github.com/Yelp/detect-secrets
    rev: v1.4.0
    hooks:
      - id: detect-secrets
        args: ['--baseline', '.secrets.baseline']
```

**CI/CD scanning (GitHub Actions):**

```yaml
name: Secrets Scan
on: [pull_request, push]

jobs:
  gitleaks:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
        with:
          fetch-depth: 0

      - name: Run gitleaks
        uses: gitleaks/gitleaks-action@v2
        env:
          GITHUB_TOKEN: ${{ secrets.GITHUB_TOKEN }}
```

**GitHub Secret Scanning (built-in):**

Enable in Settings -> Security -> Secret scanning:
- GitHub scans commits for AWS keys, private keys, tokens
- Notifies repo owner immediately
- Can integrate with custom patterns

**What to do if you accidentally commit a secret:**

1. **Immediately revoke** the credential (don't just delete the commit)
   ```bash
   # Rotate the exposed secret
   aws secretsmanager rotate-secret --secret-id prod/api-key
   ```

2. **Remove from history** (for hygiene):
   ```bash
   # Remove sensitive file from all history
   git filter-branch --tree-filter 'rm -f .env' HEAD
   force-push (careful: breaks other clones)
   ```

3. **Understand scope**: Check logs to see if credential was used maliciously
   - AWS CloudTrail: Who accessed what
   - Database logs: What queries ran
   - Application logs: What operations executed

### .env File Security

Never commit `.env` files with real secrets.

**`.gitignore` (GOOD):**
```
# Don't commit secrets
.env
.env.local
.env.*.local
.env.production
*.pem
*.key
*.pfx

# Compiled secrets
.DS_Store
node_modules/
```

**Example `.env` file structure (GOOD):**
```bash
# DATABASE CREDENTIALS - loaded from AWS Secrets Manager at runtime
# See README for how to fetch: aws secretsmanager get-secret-value --secret-id prod/database

# APP SETTINGS
PORT=3000
LOG_LEVEL=info

# OAuth (safe to be in code, not secret)
OAUTH_ISSUER=https://auth.myapp.com
OAUTH_CLIENT_ID=public-client-id
```

**What NOT to do (BAD - commit .env with real credentials):**
```bash
# .env (committed to GitHub)
DATABASE_PASSWORD=MyP@ssw0rd123
API_KEY=sk-1234567890abcdefghij
AWS_SECRET_KEY=wJalrXUtnFEMI/K7MDENG+bPxRfiCYEXAMPLEKEY
```

Then all GitHub users, CI/CD systems, contractors have access to production secrets.

## Anti-Pattern Hall of Shame

For each, the vulnerability, real breach, and fix.

### 1. Plaintext Password Storage

**Vulnerability:** Passwords stored in database as plaintext or with weak hashing.

**Real case: RockYou (2009)**
- 32 million user records breached
- Passwords stored in plaintext: users' plaintext passwords exposed
- Attackers used credentials for account takeover, credential stuffing

**Fix:** Use Argon2id (as shown earlier in this skill)

### 2. JWT "alg: none"

**Vulnerability:** Server accepts JWT with `"alg": "none"`, treating unsigned tokens as valid.

**Real case: Auth0 and others (2015-2016)**
- Multiple applications accepted unsigned JWTs
- Attacker modifies JWT payload to set role=admin
- Full account takeover without knowing password

**Code:**
```python
# BAD: Doesn't whitelist algorithms
payload = jwt.decode(token, secret)  # Accepts alg=none

# GOOD: Whitelist algorithms
payload = jwt.decode(token, secret, algorithms=['RS256', 'ES256'])  # Rejects alg=none
```

### 3. Broken OAuth Redirect Validation

**Vulnerability:** OAuth server accepts arbitrary redirect_uri, leading to authorization code theft.

**Attack:**
```
Attacker sends user to:
/authorize?client_id=legitimate_app&redirect_uri=attacker.com/callback

User logs in, auth server redirects to attacker.com with authorization code
Attacker now has code, can exchange for tokens, impersonate user
```

**Fix:** Whitelist exact redirect URIs, no regex or partial matching

```python
# GOOD
if redirect_uri in ['https://myapp.com/callback', 'https://api.myapp.com/auth']:
    proceed()
else:
    reject('Invalid redirect_uri')
```

### 4. API Keys Exposed in Frontend Code

**Vulnerability:** API keys hardcoded in JavaScript, exposed via browser DevTools.

**What can attacker do?**
- If key is Google Maps API key: run up massive billing
- If key is authentication token: impersonate user
- If key is OpenAI API key: use your credits

**Fix:** Never send secrets to frontend. Use backend proxy:

```javascript
// BAD: Key in frontend
const response = await fetch('https://api.external.com/data?key=sk-abc123')

// GOOD: Backend proxy
const response = await fetch('/api/external-data')
// Backend fetches from external service using secret
```

### 5. No Rate Limiting on Login

**Vulnerability:** Attacker can brute force password, guess OTP codes.

**Attack cost:** 1 million login attempts against weak passwords takes minutes

**Fix: Implement tiered rate limiting**

```python
def login(email, password):
    user = User.query.filter_by(email=email).first()

    # Rate limit by username
    login_attempts = redis.incr(f'login_attempts:{email}')
    if login_attempts > 10:
        return {'error': 'Too many attempts'}, 429
    redis.expire(f'login_attempts:{email}', 3600)  # Reset hourly

    # Rate limit by IP
    ip_attempts = redis.incr(f'login_attempts_ip:{request.remote_addr}')
    if ip_attempts > 50:
        return {'error': 'Too many attempts from this IP'}, 429
    redis.expire(f'login_attempts_ip:{request.remote_addr}', 3600)

    # Rate limit 2FA verification
    otp_attempts = redis.incr(f'otp_attempts:{email}')
    if otp_attempts > 5:
        return {'error': 'Too many OTP attempts'}, 429
    redis.expire(f'otp_attempts:{email}', 1800)

    if verify_credentials(email, password):
        return login_success(user)
    else:
        return {'error': 'Invalid credentials'}, 401
```

### 6. Session Fixation

**Vulnerability:** Attacker sets session ID before user logs in, then hijacks user's session.

**Attack:**
```
Attacker generates session ID: abc123
Attacker sends user: https://myapp.com/?session=abc123
User clicks link, server sets session=abc123
User logs in
Now both attacker and user have session=abc123
Attacker is logged in as user
```

**Fix: Regenerate session ID after login**

```python
@app.route('/login', methods=['POST'])
def login():
    if verify_credentials(email, password):
        # Destroy old session (from URL)
        if 'session' in request.cookies:
            revoke_session(request.cookies['session'])

        # Create new session
        new_session = create_session(user_id, request)

        response = make_response({'status': 'authenticated'})
        response.set_cookie('session', new_session['id'], httponly=True, secure=True)
        return response
```

### 7. Overprivileged API Tokens

**Vulnerability:** Single token can do everything (read, write, delete, admin operations).

**Attack:** If token compromised, attacker has full access to account.

**Real case:** Many API breaches where one token was exposed

**Fix: Use fine-grained tokens per operation**

```python
# BAD: Single token with all permissions
class APIToken:
    permissions = ['read', 'write', 'delete', 'admin']

# GOOD: Fine-grained tokens (like GitHub)
user_tokens = [
    {'name': 'CI/CD', 'permissions': ['read:repo', 'write:actions'], 'created': '2024-01-01'},
    {'name': 'Web UI', 'permissions': ['read', 'write:own'], 'created': '2024-02-01'},
    {'name': 'Delete script', 'permissions': ['read', 'delete:logs'], 'created': '2024-03-01'},
]
# Each token has minimal required permissions
# If one token leaks, damage is limited
```

### 8. Shared Service Account Passwords

**Vulnerability:** Database password shared between 10 developers, one contractor, and 3 contractors leaves; no revocation, no audit trail.

**Problems:**
- No way to know who made what change
- Can't revoke one person's access without affecting others
- Contractor copies password before leaving
- Attacker impersonates any of 10+ people

**Fix: Individual service accounts**

```python
# GOOD: Each service has own account
database_users = {
    'app_api': {
        'password': <rotated regularly>,
        'permissions': ['SELECT', 'INSERT', 'UPDATE'],  # Limited to needed operations
        'created_by': 'devops-team',
        'created_at': '2024-01-01'
    },
    'app_reports': {
        'password': <rotated regularly>,
        'permissions': ['SELECT'],  # Read-only for reporting
        'created_by': 'analytics-team',
        'created_at': '2024-02-01'
    },
    'app_ci_cd': {
        'password': <rotated regularly>,
        'permissions': ['SELECT', 'INSERT', 'UPDATE', 'DELETE'],
        'created_by': 'platform-team',
        'created_at': '2024-03-01'
    }
}

# Audit log
audit_log = [
    {'user': 'alice', 'action': 'login', 'service': 'app_api', 'time': '2024-04-03 10:15:23'},
    {'user': 'bob', 'action': 'login', 'service': 'app_reports', 'time': '2024-04-03 10:16:45'},
]

# To remove alice: revoke app_api password, rotate it
revoke_password('app_api')
new_password = generate_random_password()
update_database_user('app_api', new_password)
notify_app('new_db_password', new_password)
# Only app_api affected, not app_reports or app_ci_cd
```

### 9. MFA Fatigue Attacks

**Vulnerability:** Attacker spams MFA approval requests, user eventually approves attacker's login out of fatigue.

**Real case: Uber (2022)**
- Attacker compromised employee password
- Sent dozens of push notifications to employee's phone
- Employee, fatigued by notifications, approved attacker's login
- Attacker gained access to Uber's internal systems
- Attackers stole sensitive data

**Real case: Cisco (2022)**
- Similar attack: attacker spammed MFA push notifications
- Employee approved thinking they were legitimate
- Attacker breached Cisco network

**Fix: Implement smart detection**

```python
def send_mfa_push(user_id, device_info):
    """Send MFA push but reject if fatigue attack suspected"""

    # Check recent failed attempts
    failed_attempts = redis.get(f'mfa_failed:{user_id}')
    if failed_attempts and int(failed_attempts) > 3:
        # Too many failures in short time
        # Lock account, require password reset + recovery codes
        user.mfa_locked = True
        notify_user('Your account has been locked due to suspicious MFA activity. Please reset your password.')
        return False

    # Check request origin
    recent_requests = redis.lrange(f'mfa_requests:{user_id}', 0, 10)
    recent_ips = [r['ip'] for r in recent_requests]

    if device_info['ip'] != user.last_login_ip and len(set(recent_ips)) > 3:
        # Multiple IPs attempting MFA in short time = attack pattern
        user.mfa_locked = True
        send_security_alert(user, 'Unusual MFA activity detected')
        return False

    # Safe to send push
    send_push_notification(user_id, device_info)
    redis.lpush(f'mfa_requests:{user_id}', {'ip': device_info['ip'], 'time': now()})
    return True

def approve_mfa(user_id, approval_status):
    """Process MFA approval/denial"""

    if approval_status == 'approved':
        redis.delete(f'mfa_failed:{user_id}')  # Reset failures on success
        create_session(user_id)
    else:
        redis.incr(f'mfa_failed:{user_id}')
        redis.expire(f'mfa_failed:{user_id}', 3600)
```

## NIST 800-63 Authentication Assurance Levels

NIST SP 800-63 defines three Authentication Assurance Levels (AAL) based on risk:

### AAL1: Single-Factor Authentication

**When to use:** Low-risk operations (public content, basic account access)

Requirements:
- Single authentication factor (password only)
- Password must meet complexity requirements
- Rate limiting on failed attempts

Example use case: Public blog reader account

### AAL2: Multi-Factor Authentication

**When to use:** Medium-risk (business operations, financial transactions, user-facing APIs)

Requirements:
- Two different authentication factors (password + TOTP/SMS/hardware key)
- OR single strong factor (hardened hardware key with biometric)
- Rate limiting
- Session management

Example use case: Bank account login, admin dashboard

### AAL3: Multi-Factor + Cryptographic Hardening

**When to use:** High-risk (government, military, critical infrastructure, research data)

Requirements:
- Multi-factor authentication with at least one hardened device
- Cryptographic key-based authentication
- Single-use device bindings (hardware key must match device used to enroll)
- Activation through additional out-of-band channel
- Strongest session management

Example use case: National security, top-secret research, nuclear power plant control

### Decision Matrix

| Use Case | AAL | Example Implementation |
|----------|-----|------------------------|
| Public content, anonymous | AAL1 | No auth required |
| User account (non-financial) | AAL1-AAL2 | Password + TOTP optional |
| Financial transaction | AAL2 | Password + SMS OTP or hardware key |
| Admin access to sensitive systems | AAL2-AAL3 | Password + TOTP + IP binding |
| Government/military systems | AAL3 | Hardware key + biometric + cryptographic binding |

## SOC2 Mapping

SOC2 Trust Service Criteria (TSC) map authentication and authorization practices to audit requirements:

### CC6.1: Logical Access Control - User Rights and Privileges

**Control objective:** Assign logical access based on documented authorization, principle of least privilege.

**Your implementation:**
- Use RBAC/ABAC to define minimum permissions per role
- Enforce authorization at API layer, not just UI
- Regularly audit user permissions

**Evidence for auditor:**
```
- Documentation of user roles and permissions
- Access control matrix mapping roles to resources
- Logs showing authorization checks (who accessed what when)
```

### CC6.2: System Credentials (Passwords, Keys, Certificates)

**Control objective:** Credentials protected from unauthorized access and disclosure.

**Your implementation:**
- Password hashing with Argon2id
- API keys stored in secrets manager
- SSH keys stored in hardware security module (HSM)
- No credentials in code, logs, or configuration files

**Evidence for auditor:**
```
- Screenshot of Secrets Manager showing encrypted secrets
- Passwords hashed with strong algorithm
- No secrets in recent git commits (gitleaks output)
```

### CC6.3: Removal of Access Rights

**Control objective:** Access removed timely when users leave.

**Your implementation:**
- Deprovisioning checklist: disable account, revoke API keys, remove from groups
- Automated offboarding (Okta, AzureAD)
- Audit log showing access removal

**Evidence for auditor:**
```
- Offboarding procedure document
- Audit log of terminated user: "User alice offboarded on 2024-04-01"
- Database showing alice.disabled = True
- API key alice_key marked as revoked
```

### CC6.6: Enforcement of Logical Access Controls

**Control objective:** Logical access controls enforced to prevent unauthorized use.

**Your implementation:**
- Session validation on every request
- Authorization checks at API layer
- Rate limiting on login, API endpoints
- MFA enforcement for sensitive operations

**Evidence for auditor:**
```
- Code showing authorization checks
- Load testing results showing rate limiting working
- Logs of blocked unauthorized requests
- MFA enforcement policy
```

### CC6.8: Preventing Unauthorized Software

**Control objective:** Prevent compromise from unauthorized or malicious software.

**Your implementation:**
- Secrets not exposed to end-user devices
- API keys not in frontend code
- Tokens not logged
- Content Security Policy (CSP) preventing XSS

**Evidence for auditor:**
```
- CSP headers in HTTP responses
- Secrets audit showing no exposed credentials
- Static analysis scan (SonarQube) showing no hardcoded secrets
```

### CC7.2: System Monitoring and Detecting Anomalies

**Control objective:** Detect and alert on suspicious authentication/authorization activity.

**Your implementation:**
- Alert on multiple failed login attempts
- Alert on impossible travel (user in NY, then Tokyo in 5 minutes)
- Alert on unusual permission changes
- Monitor unusual API usage patterns

**Evidence for auditor:**
```
- Alert rules configured in CloudWatch/DataDog
- Example alerts triggered when suspicious activity detected
- Investigation tickets showing response to alerts
```

---

## Quick Reference: Build Checklist

When implementing authentication/authorization:

- [ ] Use Argon2id for password hashing (memory=65536, iterations=3, parallelism=4)
- [ ] Enforce MFA for all privileged accounts (WebAuthn preferred, TOTP acceptable)
- [ ] Implement session management: generation, expiration, invalidation, binding
- [ ] Use Authorization Code Flow + PKCE for OAuth2
- [ ] Validate ALL JWT components: signature, expiration, issuer, audience, algorithm
- [ ] Use short-lived access tokens (15 min) + refresh tokens (7-30 days)
- [ ] Implement RBAC or ABAC consistently across all API endpoints
- [ ] Store secrets in dedicated service (AWS Secrets Manager, Vault, etc.)
- [ ] Never commit secrets to git; use pre-commit hooks (gitleaks)
- [ ] Implement rate limiting on login, OTP verification, API endpoints
- [ ] Set secure cookie attributes: HttpOnly, Secure, SameSite=Strict
- [ ] Audit all authorization decisions; alert on anomalies
- [ ] Implement password reset flow securely (time-limited token, email verification)
- [ ] Disable account after N failed login attempts
- [ ] Rotate credentials regularly (30 days for API keys, 90 days for service accounts)
- [ ] Test authorization: verify users can't access unauthorized resources
- [ ] Document authentication architecture for SOC2 compliance
