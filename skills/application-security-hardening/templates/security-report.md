# Security assessment and hardening report

**Application:** <name>
**Date:** <YYYY-MM-DD>  **Commit or version assessed:** <id>
**Mode:** <assess | harden | verify | full>  **Depth:** <quick | standard | deep>
**Scope:** <whole project | services, paths or domains>
**Environment used:** <source code only | local | test | other>  **Dynamic testing:** <done for ... | not done>

> This report describes weaknesses in the application. Share it only with people who need it.

## 1. Position in brief

<Two to four sentences: the overall state, the most serious open issue, what changed in this run. No reassurance that is not backed by evidence. Do not use the word "secure".>

**Production readiness:** <Not ready: open Critical or High findings | Ready with conditions: list them | No blocking findings in the reviewed scope>. This statement covers only what was reviewed (section 2) and rests on the assumptions in section 8.

## 2. Coverage

| | Found | Reviewed | Not reviewed |
|---|---|---|---|
| Entry points | | | |
| - unauthenticated | | | |
| - state-changing | | | |
| - guard present but ineffective | | | |
| Background jobs and consumers | | | |
| Outbound call sites | | | |

| # | Domain | Result | Notes |
|---|---|---|---|
| 1 | Authentication and sessions | reviewed / partly reviewed / not applicable / not reviewed | |
| 2 | Federation, tokens and API keys | | |
| 3 | Access control and tenant isolation | | |
| 4 | Injection and untrusted input | | |
| 5 | Outbound requests and integrations | | |
| 6 | Business logic and abuse | | |
| 7 | Web client and transport | | |
| 8 | Secrets, cryptography and data protection | | |
| 9 | Supply chain and build pipeline | | |
| 10 | Infrastructure and runtime | | |
| 11 | Detection, response and recovery | | |
| 12 | AI and LLM features | | |

The check ledger in `FINDINGS.md` records, per domain, which checks failed, passed, did not apply and were not checked. Give the reason for every "not applicable" and "not reviewed". List the entry points not reviewed, or point to their rows in `ATTACK_SURFACE.md`.

## 3. Architecture and boundaries

<A short description and the trust boundaries, from `ATTACK_SURFACE.md`. Roles. Where sensitive data lives.>

## 4. Findings

| | Critical | High | Medium | Low | Info |
|---|---|---|---|---|---|
| Confirmed | | | | | |
| Likely | | | | | |
| Unverified | | | | | |

### Critical and High

| Id | Sev | Status | Title | State |
|---|---|---|---|---|
| F-AC-01 | | Confirmed / Likely | | Open / Fixed / Retested / Accepted |

Medium, Low and Info findings, unverified observations, full details and evidence are in `FINDINGS.md`; do not repeat them here. Take the counts above from the register.

### Tenant isolation and role boundaries

<Tested across roles and organizations: how (automated suite, manual requests, code reading only), with which test tenants, and the result. Or: not tested, and why.>

## 5. What was fixed

| Id | Fix (files or configuration changed) | Negative test | Failed before / passes after | Retested by | Deployed |
|---|---|---|---|---|---|
| | | `<test name>` | yes / yes | <separate agent, second pass, person> | no, waiting |

Test suite: <command>; before: <result>; after: <result>. New regression tests added: <count and location>.

Fixes that are merged but not deployed do not protect the running application.

## 6. What remains

### Remediation backlog, in order

| # | Id | Sev | Action | Effort | Suggested owner | Urgency |
|---|---|---|---|---|---|---|
| | | | | S / M / L | | now / before release / next quarter |

### Accepted risks

| Id | Risk | Accepted by | Reason | Review date |
|---|---|---|---|---|

### Could not be verified

<Controls that may exist outside what was visible, checks that needed a running environment or access that was not available, and domains not reviewed.>

## 7. Actions for a human

<The top items from `HUMAN_ACTIONS.md`: credential revocation first, then deployment of fixes, then decisions.>

**Independent testing:** <An independent penetration test of an authorized test environment has been done by <who> on <date> | is outstanding>. The assessor of this report is not independent of the fixes it made.

## 8. Method, assumptions and limits

- **Method:** inventory from <sources>; threat model; domain-by-domain review against the skill's references; findings verified by <code path | reproduction>; fixes verified by negative tests.
- **Tools run:** <tool, version, what it covered>.
- **Assumptions:** <e.g. the deployment matches the files in the repository; the identity provider is configured as documented>.
- **Limits:** <time, access, environments, areas out of scope, no dynamic testing>.
- **Test data:** <accounts and data created for testing; removed | still present at ...>.

This is a hardening assessment, not a certification and not a guarantee. Security depends on the architecture, the implementation, the deployment, how the system is operated, and continued verification.

## 9. Next review

<When to run again: after the backlog's top items, before the next major release, after any new integration or architecture change.>
