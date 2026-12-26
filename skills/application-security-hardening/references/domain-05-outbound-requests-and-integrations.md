# Domain 5: Outbound requests and integrations

**Applies when** the server opens connections that a user or a third party can influence, receives webhooks, or exchanges data with other systems. **Not applicable** only if the server never makes an outbound call and never receives one from a third party, which is rare: check mail, storage, payment, single sign-on, link previews and PDF rendering before deciding.

## Map first

- **Every outbound call site:** HTTP clients, SDKs, mail, storage, message queues, DNS lookups, headless browsers, document converters, media processors, package or git fetches.
- For each: where the destination comes from. Fixed in code or configuration; stored per tenant (integration base URL, webhook target, single sign-on metadata URL, custom mail server); supplied in the request (import from URL, link preview, avatar URL, callback URL); taken from a third-party response (a `next` link, a redirect, a URL inside a webhook).
- **Inbound webhooks and callbacks:** who calls, how the call is authenticated, what it triggers.
- **Stored third-party credentials:** tokens, API keys and passwords for systems the application connects to, per tenant.
- The network position of the server: what internal services, admin interfaces, databases and cloud metadata endpoints it can reach.

## Checks

**Server-side request forgery (SSRF)**

- OUT-1 Every destination that is not fixed in code is validated before the connection. Prefer an allowlist of hosts where the feature allows it. Where arbitrary destinations are the feature (webhooks, imports), block by resolved address.
- OUT-2 Validation is done on the resolved IP addresses, not on the hostname string: resolve, reject if any resolved address is loopback, private, link-local, carrier-grade NAT, multicast, unspecified, or a cloud metadata address (169.254.169.254, the container credentials address 169.254.170.2, and IPv6 equivalents such as fd00:ec2::254), for IPv4 and IPv6, including IPv4-mapped IPv6, NAT64 (64:ff9b::/96) and 6to4 forms. Then connect to the validated address, so a second DNS answer cannot differ (DNS rebinding).
- OUT-3 Addresses are parsed by one strict parser. Decimal, octal, hexadecimal and shortened IP forms, embedded credentials (`user@host`), and parser disagreements between the validator and the HTTP client are rejected.
- OUT-4 Redirects are disabled for these requests, or each hop is validated the same way with a small hop limit.
- OUT-5 Only `http` and `https` are allowed, on expected ports. No `file:`, `gopher:`, `ftp:`, `dict:` or custom schemes.
- OUT-6 The response is handled defensively: size cap, timeout, content-type check, and the raw body or detailed connection errors are not returned to the user (which would make the feature a port scanner and a reader of internal pages).
- OUT-7 Indirect fetchers are covered: HTML-to-PDF and screenshot services, image and media processors that follow URLs, XML with external entities, link unfurlers, single sign-on metadata and key-set URLs, "test connection" buttons, package or repository imports.
- OUT-8 Defence in depth at the network: the application's egress is restricted so it cannot reach the metadata service and internal admin interfaces; cloud instances require the session-token form of the metadata service (IMDSv2 on AWS) with a hop limit of 1, or the minimum the workload needs when containers must reach it. This is mitigation, not a replacement for OUT-1 to OUT-4.
- OUT-9 Requests to user-controlled destinations never carry the application's own credentials, internal headers or cookies.

**Outbound webhooks the application sends**

- OUT-10 Target URLs pass the SSRF checks at registration and at every send.
- OUT-11 Payloads are signed with a per-subscriber secret and carry a timestamp; the secret is shown once and can be rotated.
- OUT-12 Delivery has timeouts, bounded retries with backoff and a circuit breaker, runs off the request thread, and a slow or failing subscriber cannot stall others.
- OUT-13 Payloads contain only what the subscriber is entitled to see.

**Inbound webhooks and callbacks**

- OUT-14 Authenticity is verified on the raw body before parsing: the provider's signature scheme with a constant-time comparison, or mutual TLS, or at minimum a long random secret in a header. An IP allowlist alone is weak.
- OUT-15 Replay is prevented: a timestamp tolerance of a few minutes and an event-id store so that each event is processed once. Handlers are idempotent.
- OUT-16 The handler trusts only what the signature covers. For anything important (a payment status, an account state), fetch the object from the provider's API by id instead of believing the body.
- OUT-17 The webhook maps to the right tenant by a secret or identifier bound to that tenant; one tenant's webhook cannot act on another's data.
- OUT-18 Endpoints are rate-limited, size-limited, and respond quickly by queueing the work.
- OUT-19 Return-URL flows (payment or sign-in redirects back to the app) do not grant anything on the strength of query parameters; the result is confirmed server to server.

**Consuming third-party APIs and data**

- OUT-20 Responses from third parties are untrusted input: validated against a schema, size-limited, encoded on output, never passed to a query, command, template or model prompt without the same care as user input. Imported records (tickets, findings, comments, file names) are a classic stored cross-site scripting source.
- OUT-21 TLS certificate verification is on for every client. Search for disabled verification flags and custom agents that accept any certificate.
- OUT-22 Timeouts, retry limits and concurrency limits exist on every client; a hung third party cannot exhaust workers.
- OUT-23 Pagination and "next" URLs from a response stay on the expected host.
- OUT-24 Service endpoints have no silent fallback to a default or public URL when configuration is missing; the application fails at startup instead.

**Stored integration credentials**

- OUT-25 Third-party credentials are encrypted at rest with a key held outside the database, are write-only in the API (never returned after saving, shown masked), and are scoped to the minimum the integration needs.
- OUT-26 Only the roles that manage an integration can set or use it; one tenant's credentials can never be used for another tenant's request. Changing the integration's base URL requires re-entering the credential, so a stored secret cannot be redirected to an attacker's server.
- OUT-27 Credentials are removed on disconnect and tenant deletion, and kept out of logs, error messages and support exports. HTTP client error logging does not serialize request headers.

**Messages the application sends**

- OUT-28 The application cannot be used to send mail, SMS or notifications to arbitrary recipients with attacker-chosen content: recipients are validated against the tenant's data, free-text recipient fields are restricted, volume is limited per user and tenant, and links in messages are built from configuration.
- OUT-29 Mail headers cannot be injected through user input, and sender domains have SPF, DKIM and DMARC configured (the DNS part is a human action).

## Negative tests

Local or disposable environments only, after the pre-flight in the ground rules. Without one, record the test as not run.

- For every user-influenced URL: `http://127.0.0.1`, `http://localhost`, a private range address, `http://169.254.169.254/`, `http://[::1]`, an IPv4-mapped IPv6 form, decimal and hexadecimal IP forms, a public URL that redirects to an internal one, a hostname that resolves to an internal address, a `file:` URL. Expect refusal with a generic error and no outbound connection. Prefer a local listener you control as the internal target. On a cloud-hosted instance, prove only that the metadata address is refused or reachable; never request credential paths, and never put a returned credential in the evidence.
- Send an inbound webhook with no signature, a wrong signature, a valid signature and an old timestamp, and the same valid event twice.
- Send a webhook for tenant A to tenant B's endpoint.
- Save an integration credential, read the configuration back through the API as each role, then change only the base URL and trigger a call.
- Return a hostile payload from a mocked third party (script in a text field, oversized body, a wrong type) and follow it through the application.

## Fix patterns

- One outbound-request helper for all user-influenced destinations: parse, resolve, validate addresses, pin the connection, no redirects, limits. Ban direct client use for those paths in review or lint.
- One webhook-verification middleware per provider that runs before body parsing.
- A credential vault module: encrypt on write, decrypt only at the moment of use, never serialize.
- Startup validation of required service endpoints.

## Leave to a human

Egress firewall rules, metadata-service settings, DNS records for mail authentication, and rotating integration credentials that were exposed.
