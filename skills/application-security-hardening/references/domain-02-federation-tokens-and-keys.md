# Domain 2: Federation, tokens and API keys

**Applies when** the application uses OAuth, OpenID Connect (OIDC), SAML, signed tokens (JWT or similar), API keys, personal access tokens, service-to-service tokens or signed links. **Not applicable** only for a pure server-session app with none of these.

## Map first

- Every token type the system issues or accepts: who issues it, who verifies it, algorithm, key or secret, lifetime, claims, where it is stored and how it is revoked.
- Every verification call site. Tokens are often verified correctly in the main middleware and carelessly in one side path (a websocket handshake, a download route, an internal service).
- OAuth/OIDC roles the application plays: client (it logs users in through a provider, or connects to third-party APIs), authorization server (it issues tokens to others), resource server. SAML service provider configuration.
- API keys and personal access tokens: creation, scopes, storage, display, expiry, revocation, ownership.
- Signed or tokenized links: invitations, share links, unsubscribe, external-party portals, pre-signed storage URLs.
- Service-to-service authentication: shared secrets, service tokens, mutual TLS, network trust only.

## Checks

**Signed tokens (JWT and similar)**

- TOK-1 Verification pins the accepted algorithms explicitly. `none` is rejected. An asymmetric public key can never be used as an HMAC secret (algorithm confusion). Search every `verify`/`decode` call: any that decodes without verifying, or verifies without an algorithm list, is a lead.
- TOK-2 Issuer, audience and expiry are validated; `nbf` where used. A token minted for one service, tenant or purpose is not accepted by another (distinct audiences or distinct keys per token type: access, refresh, pre-MFA, step-up, reset, invitation, service).
- TOK-3 Key selection cannot be steered by the token: `kid` is looked up in a fixed set (no file paths, SQL or URLs built from it), and `jku`/`x5u`/embedded `jwk` headers are ignored or allowlisted.
- TOK-4 Secrets are long and random (256 bits for HMAC), not defaults or fallbacks in code. The application refuses to start when a signing secret is missing or equal to a known placeholder.
- TOK-5 Lifetimes are short for access tokens. Refresh tokens are rotated on use, reuse of an old one revokes the family, and they are bound to the client.
- TOK-6 Claims are not trusted beyond what the issuer guarantees: role, tenant and permission claims are checked against current server state for sensitive operations, or tokens are short-lived enough that revocation lag is acceptable and documented.
- TOK-7 Tokens carry no secrets or unnecessary personal data; a signed token is readable by anyone who holds it.
- TOK-8 Tokens are not accepted from the query string. Where a link must carry a token, it is single-purpose, short-lived, exchanged for a session on first use, and kept out of logs, analytics and `Referer` (strip it from the URL after load; set a strict referrer policy).

**OAuth 2.0 and OIDC (see RFC 9700, the OAuth security best current practice)**

- TOK-9 Authorization code flow with PKCE for every client type. No implicit flow, no resource-owner password flow.
- TOK-10 Redirect URIs are matched exactly against registered values: no wildcards, no prefix or substring matching, no open redirect on the registered path.
- TOK-11 `state` (or PKCE plus a session binding) is checked to stop login cross-site request forgery; `nonce` is checked for ID tokens.
- TOK-12 ID tokens are fully validated (signature against the provider's keys, issuer, audience, expiry, nonce). The provider's keys and discovery document are fetched from a fixed, configured issuer URL, never from a URL in the token or the request.
- TOK-13 Account linking does not allow takeover: an external identity is linked by the provider's stable subject identifier, not by email alone; an unverified email from a provider never matches an existing account; in multi-tenant enterprise sign-in, the tenant is derived from the verified configuration for that provider, not from an email domain the user typed.
- TOK-14 Client secrets stay on the server. Tokens obtained for third-party APIs are stored encrypted, scoped to the minimum, and deleted on disconnect.
- TOK-15 If the application is an authorization server: codes are single-use and short-lived, bound to client and redirect URI; consent cannot be skipped; client registration is controlled; token endpoints are throttled.

**SAML**

- TOK-16 The signature is validated on the assertion that is actually used, with a maintained library, and the document is not re-parsed differently after validation (signature wrapping). The XML parser has external entities disabled.
- TOK-17 Audience, recipient, destination, `NotBefore`/`NotOnOrAfter` and `InResponseTo` are checked; assertions cannot be replayed.
- TOK-18 Each tenant's identity-provider configuration is isolated: an assertion from tenant A's provider cannot log a user into tenant B.

**API keys and personal access tokens**

- TOK-19 Keys are generated from a cryptographic random source, shown once, stored hashed, and carry a recognizable prefix so secret scanners can find leaked ones.
- TOK-20 Keys have scopes, an owner, an optional expiry and a last-used time; they can be listed and revoked by the owner and by an admin.
- TOK-21 A key dies with its owner: deleting or disabling the user, or removing them from the tenant, disables their keys. A key never has more rights than its creator has now.
- TOK-22 Keys are accepted only in a header, never in a URL, and are rate-limited like sessions.

**Service-to-service**

- TOK-23 Internal services authenticate each other; "it is on the internal network" is not authentication. Internal endpoints are not reachable through the public gateway or proxy.
- TOK-24 A service token identifies the calling service and is limited to what that service needs. One shared super-secret across all services is a finding.
- TOK-25 When a service acts for a user, it passes and re-checks the user's identity and tenant; the callee does not treat a service token as permission to touch any tenant's data on request parameters alone (the confused deputy).
- TOK-26 Service secrets differ per environment and per service and are distributed by the deployment mechanism, not committed.

## Negative tests

Local or disposable environments only, after the pre-flight in the ground rules. Without one, record the test as not run.

- Change `alg` to `none`; re-sign an RS256 token with HS256 using the public key; alter a claim without re-signing; present an expired token; present a token of another type or audience to each verifier.
- Present a user token from tenant A with a tenant B path or header.
- Replay a used refresh token; use a refresh token after logout or password change.
- Tamper with `redirect_uri` (extra path, subdomain, encoded characters); drop `state`; replay an authorization code.
- Create an API key, remove the user from the tenant, call with the key.
- Call an internal endpoint through the public entry point; call it with no service token; call it with a valid service token and another tenant's object id.

## Fix patterns

- One verification helper per token type, with algorithms, issuer and audience fixed in code; delete ad-hoc `decode` calls.
- Separate keys or audiences per token purpose so a token can never be replayed across purposes.
- Startup validation that refuses missing or placeholder secrets.
- Hash API keys and link tokens at rest; look them up by a non-secret prefix or by hash.
- Pass end-user context between services explicitly and enforce object and tenant checks in the service that owns the data.

## Leave to a human

Rotating signing keys and client secrets, changing settings at the identity provider, and registering redirect URIs.
