# Domain 7: Web client and transport

**Applies when** a browser, mobile or desktop client talks to the application. For a pure machine-to-machine API, the transport, CORS and interface checks still apply; the browser checks are "not applicable".

## Map first

- Where TLS ends (load balancer, reverse proxy, the application) and what speaks plain HTTP behind it.
- **Where response headers are set:** application middleware, reverse proxy, CDN. Then check what actually arrives on each response type: HTML pages, API responses, static files, error pages, redirects. Headers set in one layer are often dropped by another.
- How the client holds its credentials: cookie (flags), or a token in `localStorage`, `sessionStorage` or memory.
- The CORS configuration on every service, and which services are reachable from a browser at all.
- Third-party scripts, styles, fonts, frames and tags the pages load, and from where.
- Other interfaces: GraphQL endpoint, WebSocket or server-sent events, mobile API, embedded widgets, browser extensions, `postMessage` listeners.
- Redirect and URL-handling code: login return URLs, "next" parameters, link shorteners, deep links.

## Checks

**Transport**

- WEB-1 HTTPS everywhere; HTTP redirects to HTTPS; no page, API or asset is served only over HTTP. Internal hops that cross a network boundary are encrypted too.
- WEB-2 TLS 1.2 or later (1.3 preferred) with modern ciphers; old protocol versions off. Certificates are valid, cover every hostname, and renew automatically with monitoring for expiry.
- WEB-3 `Strict-Transport-Security` with a long `max-age` (a year once confident) and `includeSubDomains` where every subdomain supports HTTPS. Start with a short value on a first deployment.
- WEB-4 The application knows the real scheme and client address only from proxies it trusts: the trusted-proxy setting matches the deployment, and client-supplied `X-Forwarded-*` headers are not believed (this feeds rate limiting, logging and link building).

**Security headers**

- WEB-5 A Content Security Policy is delivered on every HTML response. A good policy is strict: `script-src` with nonces or hashes and `'strict-dynamic'`, no `'unsafe-inline'` or `'unsafe-eval'` for scripts, `object-src 'none'`, `base-uri 'none'` or `'self'`, `frame-ancestors` set, `form-action` restricted. Roll out with `Content-Security-Policy-Report-Only` first on an existing application and fix violations before enforcing. A policy with wildcard sources and `'unsafe-inline'` is recorded as present but weak.
- WEB-6 Clickjacking: `frame-ancestors` in the policy (and `X-Frame-Options: DENY` or `SAMEORIGIN` for older browsers) on every page, including error and login pages.
- WEB-7 `X-Content-Type-Options: nosniff`; a `Referrer-Policy` such as `strict-origin-when-cross-origin` or stricter; a `Permissions-Policy` that turns off unused browser features; `Cross-Origin-Opener-Policy: same-origin` where the application does not rely on cross-origin popups.
- WEB-8 Headers that describe the stack are removed (`X-Powered-By`, detailed `Server`).
- WEB-9 Verify on the real responses. A classic failure: a proxy that adds headers at the top level and silently drops them in every location block that adds its own.

**Cookies and client storage**

- WEB-10 Session cookies: `HttpOnly`, `Secure`, `SameSite=Lax` or `Strict` (`None` only with a real cross-site need), no broad `Domain`, a `__Host-` prefix where possible.
- WEB-11 Tokens in `localStorage` or `sessionStorage` are readable by any script on the page, so one cross-site scripting flaw becomes full account takeover. Record it as a design weakness; the fix is an `HttpOnly` cookie or keeping the token in memory with a refresh cookie. If it stays, the content security policy and third-party script control matter more.
- WEB-12 Nothing sensitive is kept in client storage, URLs or the page source: secrets, other users' data, feature flags that gate security, API keys with more than public rights. Build output and source maps do not expose secrets or internal endpoints (search the built bundle).
- WEB-13 The client attaches credentials only to the application's own API origins (an interceptor that adds the token to every outgoing URL leaks it to third parties).

**Cross-site request forgery (CSRF) and CORS**

- WEB-14 If authentication is by cookie, every state-changing request is protected: `SameSite` cookies plus an anti-forgery token (synchronizer or signed double-submit), or a required custom header with strict CORS. Checking the browser's Fetch Metadata headers (`Sec-Fetch-Site`) on the server is a useful additional layer. State changes never happen on `GET`. Check login, logout and account-linking endpoints too.
- WEB-15 If authentication is by a header token the browser does not send automatically, forgery protection is not needed; say so and move on.
- WEB-16 CORS allows only an explicit list of origins. No `*` with credentials, no reflection of the request's `Origin`, no acceptance of `null`, no suffix or regular-expression matching that `evil-example.com` or `example.com.evil.net` passes. The default when the configuration value is missing is "no cross-origin access", not `*`.
- WEB-17 Preflight caching, allowed methods and allowed headers are no broader than needed.

**Redirects, URLs and messaging**

- WEB-18 Redirect targets taken from a request (`next`, `returnTo`, `redirect_uri`) are relative paths or matched against an allowlist. Reject `//host`, backslash variants, encoded forms and scheme-relative tricks.
- WEB-19 `postMessage` listeners check `event.origin` against an allowlist and treat the data as untrusted; senders specify the target origin, not `*`.
- WEB-20 Links that open new windows to user-supplied URLs do not hand over `window.opener`; user-supplied URLs are limited to `http` and `https`.
- WEB-21 Authenticated responses are not cached by shared caches: `Cache-Control: no-store` (or `private`) on personal data; the CDN does not cache responses that vary by user; cache keys cannot be poisoned by unkeyed headers; a path trick such as `/account/x.css` cannot make the cache store a personal page as a static file (web cache deception).
- WEB-22 Third-party scripts are kept to a minimum, loaded from pinned versions with Subresource Integrity where they are static, and kept off pages that handle credentials or payment data.

**Other interfaces**

- WEB-23 GraphQL: introspection off in production unless the API is public; depth, complexity, alias and batch limits; authorization in resolvers for every field that loads an object (domain 3); no detailed errors.
- WEB-24 WebSocket and realtime: the handshake authenticates and checks `Origin`; every message is authorized and validated like an HTTP request; subscriptions are authorized per channel; tokens are not passed in the URL; message size and rate are limited.
- WEB-25 Mobile and desktop clients: the API assumes a hostile client (anything in the app can be read and replayed); no secrets in the binary; deep links and custom URL schemes are validated; local storage of tokens uses the platform's secure store.
- WEB-26 Old API versions and undocumented endpoints get the same controls as the current ones, or are removed.
- WEB-27 API documentation pages, schema endpoints, health and metrics endpoints expose nothing sensitive and are not public unless intended.

## Negative tests

Local or disposable environments only, after the pre-flight in the ground rules. Without one, record the test as not run.

- Fetch an HTML page, an API response, a static file, a 404 and a 500 and list the security headers on each.
- Request over plain HTTP; check the redirect and the `Strict-Transport-Security` header.
- From another origin (a test page), make a credentialed request and a preflighted one; check what the browser allows. Send `Origin: https://evil.example` and `Origin: null` and read the response headers.
- Submit a state-changing request without the anti-forgery token, with another session's token, and as a cross-site form post.
- Try `next=//evil.example`, `next=https:evil.example`, `next=/\evil.example`.
- Frame the login page from another origin.
- Open a WebSocket from a foreign origin; subscribe to another user's channel; send a malformed message.
- Search the built client bundle for keys, internal hostnames and source maps.

## Fix patterns

- Set headers in one place and add a test that checks them on every response type.
- A nonce-based policy generated per request by the server or framework; move inline scripts and handlers to files.
- A single redirect helper that accepts only relative paths or allowlisted hosts.
- CORS from an explicit configuration list that fails closed.
- Move tokens out of web storage when the architecture allows; otherwise tighten script sources.

## Leave to a human

TLS and CDN settings in provider consoles, HSTS preload submission (hard to undo), and decisions about third-party tags.
