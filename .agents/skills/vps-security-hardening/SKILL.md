---
name: vps-security-hardening
description: Public-VPS production security baseline and OWASP checklist for authentication, RBAC/IDOR, payments, file uploads, APIs, Docker containers, and security audits.
---

# VPS Security Hardening (Zero-Doubt Baseline)

Assume every deployed app is internet-facing and actively probed. Apply automatically without waiting to be asked.

## 1. Secrets & Configuration
- Store secrets exclusively in environment variables or a secrets manager. Maintain `.env.example` with fake placeholder values; ensure `.env` is in `.gitignore`.
- Generate cryptographic secrets via `openssl rand -base64 32` (never invent strings by hand).
- Before finishing, scan modified files/diffs for accidentally hardcoded API keys, tokens, private keys, or PII. If a real secret was exposed, flag immediately for rotation.

## 2. Authentication, Sessions & Access Control
- **Passwords:** Hash with Argon2id or bcrypt; never store plaintext or weak hashes.
- **Sessions/Tokens:** Short-lived JWTs with verified signature/expiry/audience, or `HttpOnly; Secure; SameSite=Lax/Strict` cookies with CSRF protection for cookie-auth flows.
- **Authorization (No IDOR):** Enforce server-side RBAC and resource ownership checks on EVERY protected endpoint and admin action. Deny by default—never trust client-sent role or user IDs.
- **Abuse Prevention:** Apply rate limiting on auth, OTP, payment verification, AI-generation, and public form endpoints.

## 3. Input, Query, Output & File Safety
- **Validation:** Validate and coerce all input server-side using strict schemas (Pydantic/Zod/etc.) with explicit min/max lengths and allowed enum values.
- **Injection Prevention:** Parameterized ORM/SQL queries only. Strictly forbid string-interpolated SQL, `eval`/`exec`, unsafe deserialization (`pickle`/`yaml.load`), and shell commands built from user input.
- **XSS & Headers:** Sanitize any user-supplied HTML/SVG server-side and client-side. Enforce strict CORS (explicit allowed origins, never `*` with credentials) and security headers (`X-Content-Type-Options`, `X-Frame-Options`/`frame-ancestors`, `Referrer-Policy`, `CSP`, `HSTS`).
- **File Uploads & Media:** Enforce strict size limits, verify real MIME/magic bytes (not just filename extension), generate random server-side filenames, store in object storage (S3/MinIO) or outside web root, and serve safely.
- **Error Hygiene:** Return generic error messages to clients; log full diagnostics server-side with secrets/tokens/PII stripped.

## 4. Infrastructure, Dependencies & Audits
- **Containers & Network:** Non-root container users, minimal base images, no secrets baked into Docker layers, no publicly exposed DB/Redis/admin ports (bind to private Docker network or localhost only), HTTPS behind reverse proxy (Traefik/Nginx/Caddy).
- **Dependencies:** Pin versions and run vulnerability audits (`npm audit`, `pip-audit`, etc.) when adding or upgrading packages.
- **Never Weaken Security to Fix a Bug:** Never disable TLS verification, CORS, auth, or firewall rules as a workaround. If a pre-existing vulnerability is discovered out of scope, report it clearly with severity (Critical/High/Medium).
