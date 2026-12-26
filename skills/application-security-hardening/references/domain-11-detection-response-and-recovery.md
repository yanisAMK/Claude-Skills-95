# Domain 11: Detection, response and recovery

**Applies** always. Prevention fails eventually; this domain decides whether anyone notices, whether they can find out what happened, and whether the data comes back. Security Logging and Alerting Failures is a category of the OWASP Top 10:2025.

Much of this domain is process that code cannot prove. Check what the repository and configuration show, record the rest as questions, and be clear about which is which.

## Map first

- What is logged today, by which component, in what format, to where; how long it is kept; who can read and delete it.
- The audit trail, if the product has one: which actions it records and where it is stored.
- Alerting: which conditions notify a person, through what channel.
- Backups: what is backed up, how often, where it goes, who can reach it, when a restore was last tested.
- Documents and runbooks: incident response, disaster recovery, key and credential rotation, vulnerability reporting.

## Checks

**Security event logging**

- DET-1 These events are logged with enough context to investigate: successful and failed logins, MFA events, password and recovery events, session creation and revocation, access-control failures (403 and cross-tenant refusals), input validation failures on sensitive endpoints, rate-limit hits, changes to users, roles, permissions and security settings, API key creation and revocation, data exports and bulk reads, administrative and impersonation actions, integration and webhook configuration changes, signature verification failures, and server errors.
- DET-2 Each entry records who (user id, tenant, service), what, on which object, when (UTC, synchronized clocks), from where (source address as seen by a trusted proxy, user agent), the outcome, and a request or correlation id that follows the request across services.
- DET-3 Logs are structured, and user-supplied values cannot forge entries (line breaks and control characters are escaped; domain 4).
- DET-4 Logs do not contain passwords, tokens, session identifiers, API keys, authorization headers, full payment data, MFA secrets or unnecessary personal data. Check request and response body logging, query strings, HTTP client debug output, and crash reports.
- DET-5 Events can be traced to the responsible account or service without recording secrets. Shared accounts and service tokens that hide the real actor are noted.

**Protection of logs and audit records**

- DET-6 Logs are shipped off the host that produced them, to a store the application cannot rewrite; application credentials can append but not delete.
- DET-7 Access to logs is restricted and itself logged. Logs can contain personal data and are treated accordingly.
- DET-8 Retention is defined (driven by legal, contractual and investigative needs; a year for security logs is a common baseline) and enforced, including deletion at the end.
- DET-34 Someone reviews security logs on a defined schedule, not only when an alert fires, and the review is recorded.
- DET-9 The product's audit trail is append-only through the application: no update or delete API, actor taken from the session, tenant-scoped on read, and readable only by the roles meant to see it (before-and-after snapshots can expose sensitive fields).
- DET-10 Cloud and platform audit logs are enabled and retained.

**Monitoring and alerting**

- DET-11 Someone is notified, in time to act, for at least: spikes in failed logins or MFA failures, a login to an administrative account from a new location, bursts of access-control failures from one identity (the signature of an enumeration attempt), cross-tenant access refusals, mass exports or unusual data volume, creation of privileged users or keys, security settings being turned off, signature failures on webhooks, error-rate spikes, and scanner or secret-detection findings.
- DET-12 Alerts go to a channel that is watched, have an owner, and are tuned enough that they are not ignored. An alert nobody receives is a log line.
- DET-13 Uptime, certificate expiry, backup success and queue backlog are monitored.
- DET-14 Detection is tested: trigger an event on purpose and confirm the alert arrives.

**Incident response**

- DET-15 A written incident response plan exists: who decides, who is contacted, how to reach them out of hours, severity levels, first-hour steps, communication to customers and regulators, and the legal deadlines for breach notification that apply (flag for a human; this depends on jurisdiction and contracts).
- DET-16 Runbooks exist for the likely cases: a leaked credential (revoke, rotate, find its use in logs), a compromised account, a cross-tenant exposure, a malicious dependency, ransomware or data destruction, a compromised deployment pipeline.
- DET-17 The technical levers the runbooks need exist: revoke all sessions for a user, for a tenant and globally; disable a user, a tenant, an API key, an integration; rotate each signing key and secret without an outage; block a source; put the application in read-only or maintenance mode.
- DET-18 Evidence is preserved: logs and snapshots survive long enough and are not overwritten by the response.
- DET-19 There is a way for outsiders to report a vulnerability: a published contact (a `security.txt` file at `/.well-known/security.txt`), a monitored address, and a stated policy.
- DET-20 Incidents and near misses are reviewed afterwards, and the fixes are tracked.

**Backups and recovery**

- DET-21 Backups are automated for every data store that matters, including object storage and configuration, not only the main database.
- DET-22 Backups are stored separately from production (another account, region or provider), so that compromise or loss of production does not take them too. At least one copy cannot be altered or deleted by production credentials (immutable or offline).
- DET-23 Backups are encrypted, access to them is restricted and logged, and the keys are recoverable without the system being restored.
- DET-24 Retention and deletion of backups are defined and match the data retention policy.
- DET-25 **Restores are tested** on a schedule, into an isolated environment, with integrity checks. A backup that has never been restored is a hope, not a control. Record the date of the last successful test.
- DET-26 Recovery objectives are defined: the recovery point objective (how much data loss is acceptable) and the recovery time objective (how long recovery may take), and the backup frequency and restore procedure actually meet them.
- DET-27 A disaster recovery procedure is written and covers total loss of the primary environment: rebuild from code, restore data, restore secrets, switch traffic.
- DET-28 Restored environments keep access controls and tenant separation, and do not send mail, fire webhooks or run scheduled jobs against real users by accident.
- DET-29 Per-tenant recovery is possible or its absence is a known limit: restoring one tenant's data without overwriting the others.

**Ongoing assurance**

- DET-30 Security findings have an owner and a deadline by severity, and are tracked to closure with a retest.
- DET-31 Vulnerability assessments and independent penetration tests are scheduled by risk (commonly once a year and after major changes), against an authorized environment with an agreed scope, and their findings enter the same tracking.
- DET-32 Advisories for the application's dependencies and infrastructure are monitored (domain 9).
- DET-33 Security is reassessed after significant releases, architecture changes and new integrations; the threat model is updated with them.

## Negative tests

Local or disposable environments only, after the pre-flight in the ground rules. Without one, record the test as not run.

- Perform a failed login, a refused cross-tenant request and a role change in a test environment, then find each in the logs with actor, tenant, object and correlation id.
- Log in with a recognizable fake password and token and search all log output for them.
- Put a line break and a fake log entry in a logged field.
- Try to edit or delete an audit record through the API as the highest tenant role.
- Trigger one alert condition and confirm delivery.
- With the user's agreement and in an isolated environment only: restore the latest backup, check row counts and a sample of records, and time it against the recovery time objective.

## Fix patterns

- A single security-event logging helper with a fixed schema and built-in redaction, called from the authentication, authorization and administration code paths.
- A correlation id middleware that sets and propagates the id.
- Append-only audit storage with no mutation endpoints.
- Session and key revocation functions exposed as admin operations.
- A `security.txt` file and a short security policy document.
- Templates for the incident plan and recovery runbook, filled with what the code shows and questions for the rest.

## Leave to a human

Alert routing and on-call, log platform choice and retention periods, the incident plan's people and legal content, backup storage accounts, restore drills on real infrastructure, commissioning penetration tests, and risk acceptance.
