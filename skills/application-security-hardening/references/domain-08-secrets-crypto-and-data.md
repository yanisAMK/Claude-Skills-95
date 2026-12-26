# Domain 8: Secrets, cryptography and data protection

**Applies** always.

## Map first

- **Every secret the system uses:** database and cache passwords, signing and encryption keys, API keys for third parties, mail and SMS credentials, cloud credentials, webhook secrets, certificates and private keys, CI and deployment tokens, default admin passwords. For each: where it is defined, how it reaches the running process, who and what can read it.
- **Where secrets could have leaked:** the working tree, git history on every branch and tag, `.env` and example files, container images and their layers, build logs and CI output, test fixtures, documentation, screenshots, client bundles, error messages, application logs, monitoring and tracing data, support exports, and AI-assistant transcripts.
- **Cryptography in use:** every call to a hash, cipher, signature, random generator or key derivation function, and every home-made scheme.
- **Sensitive data** from the inventory: where each kind is stored, copied, cached, logged, exported and backed up, and for how long.

## Checks

**Secrets in the repository and artifacts**

- DATA-1 Scan the working tree and the full git history (all branches, tags) with a secret scanner if one is available, in redacted mode and with live verification against providers turned off (for example `gitleaks --redact`, `trufflehog --no-verification`), and by pattern search otherwise, printing file and line only, never the matched value. Read environment files for key names only. Patterns: key formats, `password`, `secret`, `token`, `api_key`, `BEGIN ... PRIVATE KEY`, connection strings, high-entropy strings. Check each hit by hand: live secret, test value, placeholder, or false positive. Record location and type; never the value.
- DATA-2 A secret that was ever committed is compromised, whether or not it was later deleted: history keeps it, and so do clones, forks, caches and CI logs. The remedy is revoke and rotate first (human action), then decide on a history purge. Purging without rotating fixes nothing.
- DATA-3 No secrets in container images: inspect the build file for copied `.env` files, build arguments carrying secrets, private keys, and a missing ignore file that lets `.git`, local configuration and keys into the build context. If an image exists locally, list its files and history.
- DATA-4 No secrets in client-side code. Anything shipped to a browser or a mobile app is public; "public" keys must be restricted by the provider (origin, scope, quota).
- DATA-5 No hardcoded fallback secrets: `process.env.X || "default"` style defaults for signing keys, passwords and tokens. The application refuses to start when a required secret is missing, empty, a known placeholder, or identical to another secret that must differ.
- DATA-6 Ignore rules cover local secret files; example files contain placeholders only; a secret scan runs before commit or in CI (domain 9).
- DATA-30 Build logs, CI configuration and output, published artifacts, deployment files and infrastructure state are checked for secrets the same way.
- DATA-7 Test code, seeds and fixtures carry no real credentials, and seeded passwords cannot reach a non-local environment.

**Secret handling at runtime**

- DATA-8 Secrets come from the environment or a secrets manager at runtime, are different per environment and per service, and are readable only by the process that needs them. Production secrets are not on developer machines.
- DATA-9 Secrets are not logged, not returned in API responses or error messages, not placed in URLs, and not sent to monitoring, tracing or analytics. Check request logging, HTTP client error logging (which often dumps headers), and crash reporters.
- DATA-10 A rotation procedure exists for each important secret, and the application supports rotation without downtime where that matters (two valid keys during changeover).
- DATA-11 Access to the secrets store is limited and audited; CI secrets are scoped to the jobs and branches that need them.

**Cryptography**

- DATA-12 No home-made cryptography and no outdated primitives: MD5 and SHA-1 for security purposes, DES, 3DES, RC4, ECB mode, RSA with PKCS#1 v1.5 encryption, static or reused initialization vectors and nonces, unauthenticated encryption. Use the platform's maintained library with authenticated encryption (AES-GCM or ChaCha20-Poly1305) and standard signatures.
- DATA-13 Random values used for security (tokens, ids used as capabilities, codes, salts, keys, nonces) come from the cryptographic generator, not `Math.random`, `rand()`, timestamps or auto-increment ids.
- DATA-14 Keys are the right size, generated randomly, stored apart from the data they protect, and never derived from low-entropy values without a proper key derivation function. Different purposes use different keys.
- DATA-15 Comparisons of secrets, signatures and tokens are constant-time.
- DATA-16 TLS certificate verification is never disabled, including for internal calls, test helpers that leaked into production code, and "temporary" flags.
- DATA-17 Passwords: domain 1. Tokens: domain 2.

**Data at rest and in transit**

- DATA-18 Sensitive data is classified, and the classification drives controls: what is encrypted, who can read it, where it may be copied, how long it is kept.
- DATA-19 Storage is encrypted at rest (disk, database, object storage, backups). For the most sensitive fields (stored third-party credentials, MFA secrets, identity numbers, health or payment data) add application-level field encryption with keys held outside the database, so a database dump alone does not reveal them.
- DATA-20 Data in transit is encrypted between all components that cross a network boundary: client to edge, edge to application, application to database, cache, queue and third parties.
- DATA-21 Databases and stores require authentication, are not reachable from the internet, and each service connects with its own least-privilege account (domain 10).
- DATA-22 Payment card data is not stored or processed by the application unless it must be; use the provider's hosted fields or tokens.

**Data minimization, privacy and lifecycle**

- DATA-23 The application collects and returns only the personal data it needs; responses and exports do not include fields the recipient has no reason to see.
- DATA-24 Sensitive data stays out of logs, analytics, error reports, URLs, caches, search indexes and prompts to third-party models unless that is a deliberate, documented choice.
- DATA-25 Retention periods are defined and enforced: expired sessions and tokens, old exports and temporary files, soft-deleted records, closed accounts, logs. Deletion removes the data from primary stores, search indexes, caches and, on schedule, backups.
- DATA-26 Account and tenant deletion and data export work, where law or contracts require them (this depends on jurisdiction; flag it, do not rule on it).
- DATA-27 Non-production environments do not hold production data, or hold it masked. Production data is not on laptops.
- DATA-28 Temporary files, exports and reports are stored privately, under unguessable names, with authorization on access and automatic expiry.
- DATA-29 Backups carry the same protections as the source: encryption, access control, tenant separation on restore (domain 11).

## Negative tests

Local or disposable environments only, after the pre-flight in the ground rules. Without one, record the test as not run.

- Start the application with each required secret unset, and with a known placeholder value; expect a refusal to start.
- Trigger errors (bad credentials to a third party, a failed database call) and search the logs and the response for secret material.
- Fetch the client bundle and search it for keys and internal endpoints.
- Read an object containing a sensitive field through every API that returns it, as each role.
- Dump a test database and check which sensitive fields are readable without the application's key.
- Delete a test account and look for its data in the primary store, the search index and the cache.

## Fix patterns

- A configuration module that loads, validates and exposes secrets in one place and fails fast.
- A logging wrapper with a redaction list for known secret and personal-data field names and headers.
- A small encryption helper for field-level encryption with key identifiers, so keys can be rotated.
- An ignore file for the build context; multi-stage builds that never copy local configuration.
- A scheduled cleanup job for expired data.

## Leave to a human

Revoking and rotating every exposed credential (first, before anything else), purging git history and coordinating the forced re-clone, choosing a secrets manager, key custody decisions, and legal questions about retention and privacy.
