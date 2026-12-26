# Attack surface

**Application:** <name>  **Date:** <YYYY-MM-DD>  **Commit or version:** <id>
**Scope of this inventory:** <whole project | list of services or paths>

> This file describes how the application can be reached and attacked. Keep it private.

## Architecture in brief

| Component | Purpose | Technology | Exposed to | Talks to |
|---|---|---|---|---|
| <web client> | | | internet | <api> |
| <api> | | | internet via <proxy> | <database>, <queue> |

**Trust boundaries:** <internet -> edge; edge -> services; tenant -> tenant; service -> service; application -> third parties; application -> model>

**Middleware order on a request:** <e.g. TLS end -> rate limit -> authentication -> tenant resolution -> authorization -> validation -> handler -> error handler>. Note anything mounted before authentication.

## Counts

| | Count |
|---|---|
| Entry points, total | |
| - unauthenticated | |
| - authenticated by session or token | |
| - authenticated by service token or API key | |
| - reached by signed link or token | |
| - guard present but ineffective (counted as unauthenticated) | |
| Listening ports | |
| State-changing (write, delete, send, pay, trigger) | |
| Background jobs, consumers and scheduled tasks | |
| Outbound call sites | |
| Roles and special identities | |

Source of the list: <route table command, API specification file, router files, job registry>. Differences between sources: <none | list>.

## Entry points

One row per entry point. Group only read operations that share one guard and one handler pattern. Count by what the code enforces, not by what the route appears to require.

**Reviewed** = the handler was read end to end and the guard chain traced to the data access (authentication, authorization, object and tenant scope, where input goes, effect). A row that is only inventoried is "no".

| Id | Interface | Method and path, event or job | Authentication (file:line) | Authorization rule (file:line) | Object scope check | Tenant source | Input validated | Effect | Reviewed |
|---|---|---|---|---|---|---|---|---|---|
| EP-001 | HTTP | `POST /example` | session (`path:line`) | role X (`path:line`) | owner + tenant | session | schema | write | yes / no |

## Roles and identities

| Role or identity | Granted how | Scope | Notes |
|---|---|---|---|
| anonymous | - | public endpoints | |
| <lowest role> | | tenant | |
| <tenant admin> | | tenant | |
| <platform admin> | | all tenants | |
| <service account> | | | |
| <external party with link> | | one object | |

## Authorization matrix

Expected (E) from the product's intent; actual (A) from the code. Y = allowed, N = refused, ? = unknown, ask.
Every row also carries the rule: **the same role in another tenant is always refused.** Record the result in the last column.

| Operation | anonymous E/A | <lowest role> E/A | <tenant admin> E/A | <platform admin> E/A | <external> E/A | Other tenant refused |
|---|---|---|---|---|---|---|
| <delete record> | N/N | N/**Y** | Y/Y | Y/Y | N/N | yes / **no** / not tested |

Mismatches (E differs from A) and every "no" in the last column are findings; add them to `FINDINGS.md` now and reference their ids (`F-AC-nn`) here.

## Sensitive data

| Data | Store | Encrypted at rest | Readable by | Copies (logs, cache, search, exports, backups, third parties) |
|---|---|---|---|---|
| password hashes | | | | |
| session and API tokens | | | | |
| stored third-party credentials | | | | |
| personal data | | | | |
| customer files | | | | |

## Outbound calls

| Id | Call site (file:line) | Destination comes from | Carries credentials | Notes |
|---|---|---|---|---|
| CALL-001 | | fixed config / per-tenant setting / request / third-party response | | |

## Existing controls and tooling

| Control | Present | Where | Works (evidence) |
|---|---|---|---|
| Authentication library | | | |
| Central authorization check | | | |
| Input validation layer | | | |
| Rate limiting | | | |
| Security headers | | | |
| Secret management | | | |
| Dependency, secret and static scanning in CI | | | |
| Security tests in the suite | | | |
| Security logging and alerting | | | |

**Test suite baseline:** <command>, <passed / failed / skipped> on <date>, or "not run" with the reason.

**Pre-flight:** local configuration points at <local / sandbox / shared or live: which keys>. Running the application and tests is <allowed | not allowed, source reading only>.

## Threats and audit order (small applications only)

For an application under about 30 entry points or a `quick` run, put the ranked threats here and skip the separate threat model file: assets, the main abuse cases ("As X, I can Y, which gives me Z"), and the order of domains to audit.

## Not covered by this inventory

<Services, paths or environments that were not mapped, and why.>
