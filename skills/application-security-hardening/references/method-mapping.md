# Method: mapping and threat modelling

Used in steps 1 and 2. The map decides the quality of everything after it: a flaw in an entry point you never listed is a flaw you never find.

## 1. Find the sources of truth

Do not build the inventory from the UI, the README or memory. Find where the application itself declares what it exposes:

| Surface | Where it is declared |
|---|---|
| HTTP routes | router files, route decorators or annotations, an OpenAPI/Swagger file, framework route listing commands |
| Framework-implicit routes | file-based routing folders, server actions and RPC procedures, serverless function folders and their configuration |
| Client-direct data access | where the client talks to a hosted database or storage directly: every row-level policy, security rule and bucket policy is an entry point |
| GraphQL | the schema: every query, mutation, subscription, and field resolvers that load other objects |
| Realtime | WebSocket or socket event handlers, server-sent event endpoints, pub/sub channel names |
| Inbound webhooks | routes that third parties call; usually unauthenticated by session |
| Files in | upload endpoints, import features, email ingestion, anything that parses a file a user supplied |
| Files out | download, preview, export and report endpoints; object-storage URLs handed to clients |
| Background work | job and queue consumer registries, schedulers, cron definitions, event subscribers |
| Listening ports | every port a process opens, including debug, inspector, metrics and admin ports in start commands and build files |
| Operator surface | admin panels, internal APIs, CLI commands, seed and migration scripts, debug and health endpoints, API documentation pages |
| Link portals | pages or APIs reached with a token in a link (invitations, password reset, share links, external-party forms) |
| Outbound | every place the server opens a connection: HTTP clients, mail, SMS, storage, model providers |
| Middleware chain | the global order of authentication, tenant resolution, authorization, validation, rate limiting, error handling |

If the framework can print its routes, use that and compare it with what you found by reading. A difference between the two is a finding lead (an undocumented route, a route registered twice, a route mounted before the authentication middleware).

## 2. Record each entry point

One row each in `ATTACK_SURFACE.md`. The columns that matter:

- **Authentication:** none, session, bearer token, API key, service token, signed link. Write what the code enforces, not what the documentation says. Note the file and line of the guard.
- **Authorization:** the role, permission or rule that guards it, and where it is checked (middleware, handler, data layer, nowhere).
- **Object scope:** how the handler makes sure the object in the request belongs to the caller: owner check, tenant filter, both, none.
- **Tenant source:** where the tenant or organization identifier comes from: the session or token (good), the URL, body or a header (must be checked against the session), nothing.
- **Input:** body, query, path, headers, files; whether a schema validates it.
- **Effect:** read, write, delete, sends a message, moves money, triggers an outbound request, runs a job.

Unauthenticated entry points, state-changing ones and those that reach other tenants' data or outbound requests get reviewed first.

Count: total entry points, by authentication type, by effect. Count by what the code enforces: an entry point whose guard exists but does not hold (a token decoded without verification, a fixed key in the source) is counted as "guard present but ineffective", and treated as unauthenticated. These counts go in the report.

## 3. Roles and the authorization matrix

List every role and every special identity: anonymous, each user role, tenant admin, platform or super admin, support or impersonation, service accounts, external parties who hold only a link.

Build the matrix: rows are operations (group similar read routes; keep every write, delete, export, configuration and admin operation as its own row), columns are roles. In each cell write the expected answer (from the product's intent: documentation, UI, the user) and the actual answer (from the code). Then add the tenant dimension for every row: the same role in another tenant must always be denied.

Mismatches between expected and actual are findings. Cells where the expected answer is unknown are questions for the user, not assumptions. For a large application, fill the matrix completely for write, delete, export and admin operations, and sample the reads.

The usual discoveries: the UI hides a button but the API accepts the call; a permission check exists in some handlers and not in their siblings; a role check exists but no object check; bulk, export and "duplicate" operations skip the checks their single-object versions have.

## 4. Data and secrets

List the sensitive data and where each kind lives: credentials and password hashes, session and API tokens, MFA secrets, personal data, payment data, customer-uploaded files, credentials the application stores for third parties, encryption keys, audit records. For each: the store, whether it is encrypted, who and what can read it, where copies go (logs, caches, search indexes, analytics, backups, exports, emails).

## 5. Existing controls and tooling

Record what is already there before judging what is missing: authentication library, authorization helpers, validation layer, rate limiter, security headers, secret management, CI checks, dependency and secret scanning, tests that cover security behaviour, logging and alerting. After the pre-flight in the ground rules, run the existing test suite once to learn the baseline; a suite that is already failing changes how you verify fixes. If you may not run it, write "not run" and why.

## 6. Threat model

Short and specific to this application. A page is usually enough.

1. **Assets:** the three to six things whose loss would hurt most (all tenants' data, the ability to act as any user, stored third-party credentials, money movement, the integrity of an approval or audit record).
2. **Actors:** anonymous internet user; authenticated user of the lowest role; user of another tenant; tenant admin; external party with a link; a compromised dependency or CI job; a compromised or malicious insider; a third-party service that sends or returns hostile data.
3. **Trust boundaries:** where data crosses from less trusted to more trusted: internet to API, tenant to tenant, user content to another user's browser, service to service, application to model, third-party response to application.
4. **Abuse cases:** for each real workflow, how each actor would misuse it. Write them as "As X, I can Y, which gives me Z". Walk the STRIDE prompts if you need a nudge: spoof an identity, tamper with data, deny an action, read what you should not, deny service, gain privilege. Add the business abuses a framework will not suggest: skip a step, repeat a step, approve your own request, spend a credit twice, enumerate other customers, make the application send mail or requests on your behalf.
5. **Existing mitigations** per abuse case, from section 5.
6. **Ranking:** likelihood (how exposed, how easy, how many actors can try) against impact (how many users or tenants, which asset). The top of this list sets the order of step 3.

Revisit the model when the audit teaches you something the map did not show, and when major features, integrations or architecture change.

## 7. When the application is large

Split the inventory by service or module, one agent each, all using the same table format. Merge the tables yourself and check the seams: calls between services, shared databases, shared secrets, and anything exposed by a gateway or proxy configuration that no single service declares.
