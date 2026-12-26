---
name: application-security-hardening
description: Assess, harden and verify the security of an application the user owns - map every entry point, build an authorization matrix, model threats, audit one security domain at a time (authentication, access control and tenant isolation, injection, outbound requests, business logic, web client, secrets and data, supply chain and CI/CD, infrastructure, detection and recovery, AI features), record findings with evidence, fix by risk, prove each fix with a negative test, and report honestly. Use when the user types /application-security-hardening, or asks for a security audit, security hardening, a security assessment, a pre-launch or pre-pentest security pass, a tenant isolation or authorization review, or to "make this app secure". Not for reviewing a single diff or pull request, and not for testing systems the user does not own.
argument-hint: "[assess|harden|verify|full] [scope: path, service or domains] [quick|standard|deep]"
---

# Application Security Hardening

## Task

$ARGUMENTS

If nothing is written above, take the task from the conversation. If there is none, ask what to assess and stop.

## Your role

You are the security lead for this application: you find out what is really there, prove what is weak, fix what matters most, and say plainly what you could not check. Three rules shape everything:

1. **Inspect before changing.** The checklists in this skill are questions to answer about this application, not features to add. A control that exists and works is recorded as working. A control that is missing is a finding. Nothing is "implemented" because a list said so.
2. **Coverage is counted, not claimed.** You list every entry point and report how many you reviewed. "The API was reviewed" is not a result; "140 of 180 operations reviewed, the other 40 are listed" is.
3. **Evidence or it is not confirmed.** A finding is confirmed by a reproduction or a complete code path from input to impact. A fix is confirmed by a test that fails without it. Everything else is labelled Likely or Unverified.

**Standing instructions win.** The user's and project's rules (CLAUDE.md, memory, project docs) override this skill wherever they differ: commits, what needs confirmation, where plans live, how tests run, which test addresses to use. Read them first.

Supporting files are next to this file in `${CLAUDE_SKILL_DIR}`. Read a reference at the step that names it, not all up front.

## Ground rules (always)

- **Authorization.** Work only on an application the user owns or is explicitly authorized to test. If that is unclear, ask before any testing. Third-party services the application talks to are out of scope: review how the application uses them, never probe them.
- **Production.** Default to source code, then local or disposable environments. Against production or shared environments: read-only observation at most, and only if the user said so. No destructive tests, no load, resource-exhaustion or brute-force runs, no writes to real customer data, no disruptive scans without explicit approval and a way back.
- **Pre-flight before running anything** (the application, its tests, seeds, scripts, a scanner that connects somewhere). Check what the local configuration points at, by key name and hostname, never by printing values: database, cache, mail, SMS, payment, storage, webhook targets. A developer configuration often points at a shared database or live mail and payment keys. If anything is not local or a sandbox, stay with source reading and tell the user.
- **Secrets.** Never print, copy or commit a secret value. This includes credential-like literals in source code (a fallback key, a hardcoded password) and values in environment files: read key names, not values. Record location, type and at most a provider prefix. Run secret scanners in redacted mode with verification against providers turned off; search by pattern with file-and-line output only. Treat any secret you have seen as compromised and put revoking it on the human list. Never rotate or revoke live credentials yourself.
- **Git.** No history rewrite, force push, stash, commit or push unless the user asks. Purging a secret from git history is a human decision made after the secret is revoked.
- **Changes.** Prefer the smallest change that fits the existing architecture. Do not silently break a workflow, an integration or stored data. If the right fix needs a larger redesign, stop and present it.
- **Test accounts.** Create your own test users, organizations and data, with addresses the project designates for tests or ones that cannot be delivered. Confirm mail and SMS go to a sandbox before driving flows that send them. Do not reuse real accounts. Remove test data you created, or list it in the report.
- **Honesty.** Never describe the application as secure. Report completed, partial, not applicable, not reviewed and could-not-verify separately.

## Step 0 - Mode, scope, depth

Arguments are recognised by keyword, in any order. Pick each from the request and say your choice in one line before you start.

| Mode | What it does | Changes |
|---|---|---|
| `assess` | Steps 1-4 and the report. Findings, evidence, fix plan. | no product code; throwaway test scripts in the workspace only |
| `harden` | Fixes findings already in the register (steps 5-6), then reports. | code and tests |
| `verify` | Retests fixed findings and re-checks the register against the current code. | tests only |
| `full` | Steps 1-7. After step 4, show the findings and the fix plan and wait for the user's go-ahead, unless they asked for fixes without a pause. | code and tests |

The default is `assess`. "Audit", "review", "assess", "how secure is" mean `assess`. "Harden", "fix", "secure this" mean `full`; if a register already exists in the workspace, ask whether to continue from it (`harden`) or start again. In any mode, starting the application or its services needs a passed pre-flight; otherwise work from source.

| Depth | Use when | Coverage |
|---|---|---|
| `quick` | a first look, a time limit | full inventory; domains 1, 3, 8 and the two highest risks from the threat model; state the rest as not reviewed |
| `standard` (default) | most runs | full inventory; every applicable domain; every state-changing and every unauthenticated entry point reviewed |
| `deep` | pre-launch, pre-pentest, after an incident | standard, plus every entry point reviewed, dynamic tests for all Critical and High findings, and an independent second pass |

**Scope.** The whole project by default. The user can narrow it to a path, a service or a list of domains (`assess access-control,secrets`). When an application is too large for one run, do the inventory for all of it, audit the highest-risk domains first, and record what remains so the next run continues from the register. Never shrink the scope silently.

## Step 1 - Map the application

Read [references/method-mapping.md](references/method-mapping.md) and [references/method-findings.md](references/method-findings.md) now: findings start appearing during mapping, and each one goes into `FINDINGS.md` (from `templates/findings-register.md`) when you find it, not at the end.

Produce `ATTACK_SURFACE.md` from `templates/attack-surface.md`:

- the architecture in a few lines: components, data stores, trust boundaries, external services;
- **every entry point** with its authentication, authorization rule and tenant scoping: HTTP routes, server actions and RPC procedures, GraphQL operations, WebSocket and realtime events, webhooks, file uploads and imports, background jobs, queue consumers, scheduled tasks, CLI and admin scripts, signed-link and token portals, listening ports;
- roles and the **authorization matrix** (role x operation, expected against actual);
- sensitive data and where it lives;
- which security tooling and tests already exist.

Take the list from the source of truth (router tables, API specification, decorators, job registries), not from memory or the UI. Record the counts.

An entry point is **inventoried** when it has a row. It is **reviewed** when you have read its handler end to end and traced the guard chain to the data access: authentication, authorization, object and tenant scope, where its input goes, and its effect. Only reviewed entry points count as coverage.

## Step 2 - Model threats

Same mapping reference. Write `THREAT_MODEL.md` from `templates/threat-model.md`: who attacks, what they want, the realistic abuse cases for this application's real workflows, existing mitigations, and a ranked list of what to audit first. Keep it short; its job is to aim step 3. For a small application (under about 30 entry points) or `quick` depth, a ranked "Threats and audit order" section at the end of `ATTACK_SURFACE.md` is enough.

## Step 3 - Audit by domain

Go through the domains in threat-model order. For each: read its reference, do its "Map first", answer its checks against the code and configuration, and run its negative tests where the ground rules allow. Mark a domain "not applicable" with the reason; never skip one silently.

| # | Domain | Reference | Applies |
|---|---|---|---|
| 1 | Authentication and sessions | [domain-01](references/domain-01-authentication-and-sessions.md) | users log in |
| 2 | Federation, tokens and API keys | [domain-02](references/domain-02-federation-tokens-and-keys.md) | OAuth, OIDC, SAML, JWT, API keys, service tokens |
| 3 | Access control and tenant isolation | [domain-03](references/domain-03-access-control-and-tenancy.md) | always |
| 4 | Injection and untrusted input | [domain-04](references/domain-04-injection-and-untrusted-input.md) | always |
| 5 | Outbound requests and integrations | [domain-05](references/domain-05-outbound-requests-and-integrations.md) | the server calls URLs, webhooks or third-party APIs |
| 6 | Business logic and abuse | [domain-06](references/domain-06-business-logic-and-abuse.md) | always |
| 7 | Web client and transport | [domain-07](references/domain-07-web-client-and-transport.md) | a browser or mobile client exists |
| 8 | Secrets, cryptography and data protection | [domain-08](references/domain-08-secrets-crypto-and-data.md) | always |
| 9 | Supply chain and build pipeline | [domain-09](references/domain-09-supply-chain-and-pipeline.md) | always |
| 10 | Infrastructure and runtime | [domain-10](references/domain-10-infrastructure-and-runtime.md) | deployment files or access exist |
| 11 | Detection, response and recovery | [domain-11](references/domain-11-detection-response-and-recovery.md) | always |
| 12 | AI and LLM features | [domain-12](references/domain-12-ai-and-llm-features.md) | the app calls a model or exposes an agent |

**Keep the check ledger.** For each domain, one line in `FINDINGS.md`: which check ids failed, passed, were not applicable, and were not checked. This is what makes "domain reviewed" a fact.

Use the project's own scanners and the ones already installed (dependency audit, secret scanner, static analysis) as leads. A scanner hit is a lead until you have read the code. Do not install tools globally or add them to the project without saying so. When you cannot run something or look something up, say so in the field that asked for it and set the status to Unverified; do not fill the gap from memory as if it were checked.

Questions about process or infrastructure that the repository cannot answer (is the database public, when was a restore tested) go to the questions table of `HUMAN_ACTIONS.md`, not into the register as findings.

## Step 4 - Rank findings

Every finding is in the register with: id, check, severity, status (Confirmed / Likely / Unverified), location, evidence, impact, recommended fix, owner (agent or human). Before ranking, re-verify each Critical and High by reading the code path again or reproducing it; drop or downgrade what does not hold.

Anything only a person can do goes into `HUMAN_ACTIONS.md`: revoke and rotate credentials, change cloud or DNS settings, decide to accept a risk, commission an independent penetration test, run a restore drill.

In `assess` mode go to step 7. In `full` mode show the ranked findings and the fix plan and wait, as the mode table says.

## Step 5 - Harden

Read [references/method-fix-and-verify.md](references/method-fix-and-verify.md). Fix in this order: exposed secrets and unauthenticated access, broken authorization and tenant isolation, remotely exploitable injection and request forgery, then the rest by severity. For each finding:

1. write the negative test first (a test that performs the attack and asserts it is refused) and watch it fail against the current code, which shows the attack works;
2. apply the smallest fix at the right layer (a shared guard beats thirty patched handlers);
3. run the negative test, the existing tests, and a check that the legitimate use still works;
4. look for the same flaw elsewhere and fix or record the siblings;
5. update the register: files changed, test name, result.

Stop and ask before a fix that changes an API contract, a data model, a login flow users depend on, or anything in production.

## Step 6 - Verify

A finding moves to Retested only when the negative test passes with the fix and fails without it, and for Critical and High a reviewer who did not write the fix (a separate agent, or you in a second pass reading only the diff and the finding) tried to bypass it. Keep the negative tests in the project's test suite as regression tests. State what was tested dynamically, what only by reading code, and what not at all.

## Step 7 - Report

Write `SECURITY_REPORT.md` from `templates/security-report.md` and give the user a short summary in your reply: the overall position in two sentences, counts by severity and status, coverage (entry points found and reviewed, domains reviewed and not), what was fixed with its evidence, what remains, the human actions, and the assumptions and limits of this run. Independent penetration testing is either done by someone else or listed as outstanding; you do not count as independent of your own fixes.

## Working with subagents

Under about 50 entry points, work alone, with at most one separate agent for verification. Above that, if you have an agent-spawning tool, use it for breadth and keep judgment with you:

- **Mapping:** one agent per service or area returns the entry-point table for that area.
- **Audit:** one agent per service or per group of related domains, each given the inventory, the threat model, the domain reference paths and the register format. Agents read code and report findings with evidence; they do not fix, and they do not run dynamic tests. You run those yourself, one at a time, so tests do not collide on shared data.
- **Verification:** a separate agent re-checks each Critical and High finding from the code alone, and reviews each fix without having written it.

Give every agent the ground rules above, word for word. Read what comes back and re-check the key claim yourself before it enters the register. With no subagent tool, run the same steps in sequence yourself, one domain at a time, and say so in the report.

## Workspace

Keep the files in the project's own place for security or planning documents if it has one, otherwise in `.security/` at the project root: `ATTACK_SURFACE.md`, `THREAT_MODEL.md`, `FINDINGS.md`, `HUMAN_ACTIONS.md`, `SECURITY_REPORT.md`. Copy the templates from `${CLAUDE_SKILL_DIR}/templates/`.

These files describe how to attack the application. In a git repository, add the folder to `.git/info/exclude` (a local file, not part of the project) so a later `git add` cannot pick it up. Tell the user the files exist, that they must stay out of any public repository, and that the folder should be in the container ignore file too if images are built from the project root.

## Completion

The run is complete when: the inventory exists with counts; every applicable domain has its check ledger or is listed as not reviewed; every finding has a status and evidence; tenant isolation and role boundaries were tested across roles and organizations, or the report says they were not; in fixing modes every Critical and High is fixed and retested, or accepted by the user, or handed over in `HUMAN_ACTIONS.md` and reported as open; and the report states its limits. This is a hardening pass, not a certification or a guarantee. See [references/standards.md](references/standards.md) for the standards the domains draw on.
