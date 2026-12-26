# Domain 3: Access control and tenant isolation

**Applies** always. Broken access control is the first item of the OWASP Top 10:2025 and the first of the API Security Top 10, and it is the class scanners find least. This domain gets the most time. For a single-tenant application the tenant checks are "not applicable"; the ownership checks remain.

## Map first

- The authorization matrix from step 1 (role x operation, expected against actual), with the tenant dimension.
- **How authorization is enforced:** the mechanism (middleware, decorator, policy object, database row-level policy, per-handler code) and the list of handlers that use it. Then the list of handlers that do not. Count both: "a permission check in 12 of 50 handlers" is the kind of fact this step produces.
- **How the tenant is resolved** for a request, and how it reaches the data layer: from the session or token, from the URL or a header, passed as a function argument, or ambient context.
- Every data access that takes an identifier from the request. For each: does the query filter by tenant and by owner, or fetch by id alone?
- Everything that touches data outside a user request: jobs, schedulers, exports, reports, search, caches, notifications, files, realtime channels, analytics.
- Hierarchies: parent and child organizations, teams, projects, shared resources, external parties who see part of a tenant's data.

## Checks

**Function level: may this role call this operation**

- AC-1 Every operation has a server-side permission check. The check is enforced by default (a route without a declared rule is denied or fails a test), not opt-in per handler.
- AC-2 The UI is not the control. For every button the UI hides from a role, call the API as that role.
- AC-3 Administrative and internal operations are on separate, protected paths; they are not reachable by guessing a URL, switching HTTP method, or using an older API version.
- AC-4 Role and permission changes are themselves guarded: a user cannot grant themselves a role, edit their own permissions, create a role above their own, or invite a user at a higher level. Check who can demote or delete whom.
- AC-5 Super-admin or platform roles are bound to the platform tenant. A role identifier that means "admin" is not honoured when it appears on a user of an ordinary tenant.
- AC-6 Least privilege inside the system: service accounts, database users and job workers have only the rights they need.

**Object level: may this user touch this object (IDOR, BOLA)**

- AC-7 Every read, update and delete of an object checks that the object belongs to the caller's tenant, and to the caller or their permitted scope. Fetch-by-id followed by use, with no ownership check, is the pattern to hunt.
- AC-8 The check covers every route to the object: nested routes where the parent is checked and the child id is not; bulk endpoints; "duplicate", "move", "merge", "attach" and "reassign" operations that take a second id (the source is checked, the target is not, or the reverse).
- AC-9 References inside a payload are checked too: a body that names another object's id (a document, a user, a parent record, an approver) must be validated as belonging to the same tenant and visible to the caller before it is stored or used.
- AC-10 Unguessable identifiers are not authorization. UUIDs leak through logs, exports, emails, referrers and other endpoints.
- AC-11 Lists, searches, counts, autocomplete and exports are filtered server-side; the filter is not a query parameter the client can drop.

**Property level: which fields (mass assignment, excessive data exposure)**

- AC-12 Writes accept an explicit allowlist of fields. A user cannot set `role`, `tenantId`, `ownerId`, `isAdmin`, `verified`, `price`, `status`, `createdBy`, approval or audit fields by adding them to a request (mass assignment).
- AC-13 Responses return an explicit set of fields per role. Raw database rows are not serialized. Look for internal notes, other users' emails, scores, tokens, password hashes, secrets of integrations and internal flags in responses, especially to external parties and lower roles.
- AC-14 The actor of an action comes from the session, never from the request body (`changedBy`, `userId`, `approvedBy`).

**Tenant isolation, layer by layer**

- AC-15 The tenant identifier used for data access comes from the authenticated session. Where it also appears in the URL, body or a header, it is verified against the session before use. Trace one request end to end to confirm.
- AC-16 The data layer scopes by tenant by default (a scoped repository, a mandatory filter, row-level policies). A missing tenant context returns nothing and raises an error; it never returns everything.
- AC-29 Tenant context cannot leak between requests: ambient or async-local context is set per request and cleared; session variables on pooled database connections are reset before reuse; row-level policies are not bypassed because the application connects as the table owner or a superuser.
- AC-30 Where clients talk to the data store directly (backend-as-a-service, row-level policies, storage security rules), the policies are the access control: review every table, bucket and rule, and look for tables with no policy or a policy that allows all.
- AC-17 Background jobs, scheduled tasks and queue consumers carry the tenant explicitly and re-check authorization where the job acts for a user. Scheduled sweeps that loop over all tenants do not mix one tenant's data into another's output, and their admin or "dry run" endpoints do not list other tenants.
- AC-18 Caches include the tenant (and the user or role where output differs) in every key. Check HTTP caches and CDN rules for authenticated responses too.
- AC-19 Search indexes, analytics and vector stores filter by tenant on the server on every query.
- AC-20 Files and object storage: paths or keys are namespaced by tenant, downloads check authorization on every request, pre-signed URLs are short-lived and issued only after the check.
- AC-21 Realtime: a client can subscribe only to channels or rooms of its own tenant and permitted objects; the server authorizes each subscription, not just the connection.
- AC-22 Exports, reports, notifications and emails are built from tenant-scoped queries and sent only to recipients in that tenant or explicitly permitted external parties.
- AC-23 Uniqueness checks and error messages do not confirm that something exists in another tenant.
- AC-24 Parent and child tenants: inheritance is deliberate and narrow. A child-tenant user does not get their roles applied in the parent; a parent admin's reach into children is defined.
- AC-25 Deleting a tenant, user or parent object removes or reassigns what it owned, and cascades never cross a tenant boundary.
- AC-26 Tenant-specific configuration (single sign-on, webhooks, custom domains, mail settings) cannot be pointed at or read by another tenant.

**External parties and link access**

- AC-27 A holder of a link token can reach only the object the link was made for, only the fields meant for them, and only the actions meant for them. Ids they submit (attachments, references) are checked against that scope.
- AC-28 Staff-side responses do not return external parties' link tokens to ordinary staff users, which would let staff act as the external party.

## Negative tests

Local or disposable environments only, after the pre-flight in the ground rules. Without one, record the test as not run.

Set up two tenants, A and B, each with an admin and a lowest-role user, each with recognizable seeded data, plus an anonymous client and any external-link identity.

- For every write, delete, export and admin operation: call as the lowest role in the same tenant; expect refusal.
- For every operation that takes an id: as B, use A's ids for read, update, delete, list filters, nested routes, bulk routes and second-id parameters. Search B's results for A's marker data.
- Add privileged fields to create and update bodies; read the object back.
- Send B's token with A's tenant in the path, body and headers.
- Trigger an export, report, notification and background job in B after seeding A; inspect the output.
- Subscribe to A's realtime channel as B. Request A's file path or a stale pre-signed URL as B.
- Call with no tenant context at all (a token with the claim removed in a test build, or a job with no tenant).

Hit the API directly, not only the UI. Keep these as permanent tests: an isolation suite that runs every operation as the wrong tenant is the highest-value regression test in a multi-tenant product.

## Fix patterns

- One enforcement point: a default-deny permission middleware driven by a declared rule per route, plus a test that fails when a route has no rule.
- A tenant-scoped data access layer that takes the tenant from request context and cannot be called without it; database row-level policies as a second layer where the store supports them.
- Load objects through `findForTenant(tenant, id)` style helpers, never bare `findById`.
- Input schemas with explicit writable fields per role; response serializers with explicit readable fields per role.
- Propagate tenant and actor in job payloads and validate them at job start.

## Leave to a human

Deciding the intended matrix where the product's intent is unclear, and defining parent-child and support-access rules.
