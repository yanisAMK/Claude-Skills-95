# Security review

## When it is mandatory

Run it, with a reviewer that did not write the code, when the change touches any of:

- authentication, sessions, tokens, MFA, SSO, password or recovery flows;
- authorization, roles, permissions, tenant or team isolation;
- personal, customer, financial or otherwise sensitive data;
- secrets, keys, credentials, encryption;
- external integrations, webhooks, OAuth, outbound requests built from user input;
- file upload or download, document generation, deserialization, templates rendered from user input;
- new endpoints or new inputs reachable by a user;
- security controls themselves (rate limits, validation, audit logging, hooks).

For a security feature, involve the security role twice: on the design before implementation, and on the code after.

If the environment has a security-review skill or agent, use it and add the checklist below for what it does not cover. If the project is not a git repository, pass the list of changed files.

## What to check

**Authentication**
- Can the new path be reached without a valid session? Are all new endpoints behind the existing auth mechanism?
- Tokens, codes and secrets: generated with a secure source, stored hashed or encrypted as the project does elsewhere, expiring, single-use where they should be.
- No bypass through alternative routes, older API versions, or default accounts.

**Authorization**
- The server checks permission on every new action; hiding a button is not a control.
- Object-level access: can user A act on user B's record by changing an id?
- Tenant or team scoping is applied in the query, not filtered afterwards.
- Role changes and privileged actions require the right role and are logged if the project has audit logging.

**Input and output**
- Every new input is validated on the server for type, length, format and allowed values.
- No string-built SQL, shell commands, file paths, or queries from user input.
- Output is encoded for its context; no user content rendered as HTML or template code.
- Outbound requests cannot be pointed at internal addresses by user input.
- Uploads: type, size and storage location are controlled.

**Data handling**
- Responses contain only the fields the caller may see; no internal ids, hashes, tokens or other users' data.
- Errors and logs do not leak secrets, tokens, personal data or stack traces to the user.
- Sensitive data is protected at rest and in transit as elsewhere in the project.

**Secrets**
- Nothing hardcoded; nothing sensitive in fixtures, tests, examples, documentation or the workspace files.
- New configuration is read from the project's existing secret mechanism; example files contain names only.

**Defaults and failure**
- New features fail closed: an error in the check denies access.
- Safe defaults: features off, least privilege, strict settings.
- Rate limiting or lockout on anything guessable (codes, logins, tokens).
- Replay, duplicate submission and race conditions on state-changing actions.

**Dependencies and integration**
- New dependencies are necessary, maintained and compatibly licensed.
- Webhooks verify signatures; OAuth uses state and exact redirect matching; scopes are the minimum needed.

## Reporting

For each finding: severity (critical / high / medium / low), `path:line`, what is wrong, how it could be reached, and the fix. Report only what can be pointed to in the code; list uncertain items separately as "to verify".

## Resolution

Critical and high findings are fixed before delivery, and the fix is re-reviewed. Medium findings are fixed or raised with the user with a recommendation. Low findings are fixed when cheap, otherwise listed. Add a test for each fixed finding where a test can express it (for example, "user without the role gets 403").

## Conduct

Review and test only inside the project and its development environment. Do not probe production or third-party systems. Never weaken or bypass an existing control, hook or check to make something pass.
