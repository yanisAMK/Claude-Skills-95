# Domain 6: Business logic and abuse

**Applies** always. These flaws are valid requests used in an order, at a speed or by a person the design did not expect. No scanner finds them; they come from reading the workflows against the threat model's abuse cases.

## Map first

- **Workflows and their states.** For each important object (order, payment, request, approval, review, subscription, invitation, report), the states it can be in, the transitions, who may trigger each, and what each transition assumes about earlier steps.
- **Limits and quotas.** Everything that is meant to happen once, N times, or within a balance: coupons, credits, votes, trials, invitations, seats, withdrawals, plan limits, one-time tokens.
- **Values the server should decide:** prices, totals, discounts, quantities, scores, ratings, statuses, timestamps, expiry dates, approver identities.
- **Separation of duties:** steps that need a second person (maker-checker, four-eyes review, approval of exceptions, publishing).
- **Expensive operations:** exports, reports, searches, file processing, mail sending, model calls, anything that fans out.
- **Error handling:** the global error handler, what happens on an unhandled exception, what a security check does when it throws.

## Checks

**Workflow integrity**

- BL-1 Every transition is validated on the server against the current state: steps cannot be skipped, repeated, reordered or replayed. Calling the "final" endpoint directly without the earlier ones fails.
- BL-2 An object in a terminal or locked state (submitted, approved, paid, published, closed) cannot be edited through another endpoint, an older API version or a bulk operation.
- BL-3 The server computes or re-validates every value that matters: price, total, discount, currency, quantity (no negatives, no overflow, no fractions where integers are meant), score, status, expiry. Bounds exist on values the client is allowed to choose (an expiry date, a page size, a duration).
- BL-4 Answers and inputs are restricted to the choices actually offered: a client cannot submit an option, value or status that the form never showed (an internal enum, a "not applicable" that empties a score, a hidden answer).
- BL-5 Information that gives an unfair advantage is not sent to the client: correct answers, scoring weights, other parties' bids or responses, internal review notes.

**Separation of duties**

- BL-6 The requester cannot approve their own request, and cannot arrange it indirectly: by reassigning the approver to themselves or an account they control, by editing after approval, by approving through a second role they hold, or by acting as the other party through a link or impersonation.
- BL-7 The set of people excluded from approving covers everyone who contributed (all editors, not only the creator), and the check is on the acting user from the session.
- BL-8 Approval binds to the exact content approved: a change after approval voids it or needs re-approval.
- BL-9 Who can disable a control (a review gate, a required approval, an MFA requirement, audit logging) is restricted to the highest role, and the change is logged.

**Race conditions**

- BL-10 Check-then-act sequences on shared state are atomic: balance checks, stock, quota and limit counters, one-time token redemption, "has this already been used" checks, unique-name checks, state transitions. Reading a value, deciding, then writing in a separate step is the pattern; look for it wherever a limit or a single-use rule exists (a race condition, also called time-of-check to time-of-use).
- BL-11 Rate limiters and lockout counters increment atomically before the guarded action.
- BL-12 Concurrent edits do not silently overwrite a submitted or approved version: use optimistic locking (a version field checked on write) or a transaction.
- BL-13 Operations that must happen once use an idempotency key or a unique constraint, so retries and double clicks are safe.

**Resource consumption and automation**

- BL-14 Rate limits exist per user, per tenant and per source on: authentication and recovery (domain 1), expensive reads, exports, uploads, message sending, model calls, and any endpoint with a cost per call. Limits are enforced in a shared store, not per process.
- BL-15 Every list has a maximum page size; every export and report has a bound or runs as a queued job with a quota; GraphQL has depth and complexity limits and batching limits; searches have timeouts.
- BL-16 Tenants have quotas where one tenant's use can starve others (storage, jobs, messages, API calls): the noisy-neighbour problem.
- BL-17 Flows worth automating against have friction that scales with risk: signup, invitation and referral abuse, content posting, gift cards and promotions, scraping of valuable data, enumeration of identifiers. Options: per-identity limits, verification, challenges, anomaly detection.
- BL-18 Third-party services with a cost per use (SMS, mail, payments, model APIs) have spend limits and cannot be triggered in bulk by an unauthenticated or low-privilege user.

**Errors and exceptional conditions**

- BL-19 Security decisions fail closed. An exception inside authentication, authorization, signature or validation code results in refusal. Look for `catch` blocks that log and continue, default values that grant access, and feature flags or configuration that turn a check off when a value is missing.
- BL-20 A terminal error handler exists on every service and returns a generic message with a correlation id. No stack traces, SQL, file paths, internal hostnames, framework versions or raw exception messages reach the client, including for malformed bodies, oversize bodies, unsupported encodings and unknown routes, on unauthenticated endpoints as well.
- BL-21 Debug mode, verbose errors, development endpoints and interactive API documentation are off or protected in production.
- BL-22 Partial failures leave consistent state: multi-step writes are transactional or compensated; a failure midway does not leave an object half-approved, a payment recorded without an order, or permissions granted without the record that justifies them.
- BL-23 Unhandled exceptions and rejected promises do not leave the process running in an unknown state; the process exits and the supervisor restarts it. Missing critical configuration stops startup.
- BL-24 Timeouts exist on every external call and long operation, so failure of a dependency degrades the feature and does not hang the application.

**Integrity of records**

- BL-25 Audit and history records are written by the server from the session's identity, cannot be edited or deleted through the application, and capture who, what, when and the before and after values for sensitive changes.
- BL-26 Calculated results (scores, risk ratings, totals) are recomputed on the server when inputs change, and cannot be set directly.

## Negative tests

Local or disposable environments only, after the pre-flight in the ground rules. Without one, record the test as not run.

- Call each workflow's last step first. Repeat a step. Edit an approved object through every endpoint that writes it.
- Submit a negative quantity, a zero price, a huge number, a status the UI never offers, an expiry ten years out.
- As the requester: approve your own request; reassign the approver to yourself, then approve; edit after approval and check that the approval is void.
- For every single-use or limited action: send 20 to 30 identical requests at the same instant and count successes. Exactly one may succeed, or exactly the limit.
- Exceed each rate limit; then try again with varied case, an added header, or in parallel.
- Request page size 1,000,000; a deeply nested query; an export of everything.
- Send malformed JSON, an oversize body and an unknown route to an unauthenticated endpoint; read the error.
- Make a dependency of a security check fail (in a test, mock the permission store or key fetch to throw) and confirm refusal.

## Fix patterns

- A state machine per workflow object: one function that validates and performs transitions, used by every endpoint.
- Atomic conditional updates (`UPDATE ... WHERE state = expected` and check the affected count), unique constraints and transactions instead of read-then-write.
- Server-side recomputation of every derived value.
- A separation-of-duties helper that takes the acting user from the session and the full contributor set from history.
- A shared rate-limit middleware backed by a central store; default limits on every route, stricter ones declared where needed.
- One terminal error handler per service; a startup configuration check.

## Leave to a human

Setting the business limits and quotas, deciding which controls may be disabled and by whom, and choosing bot-management measures.
