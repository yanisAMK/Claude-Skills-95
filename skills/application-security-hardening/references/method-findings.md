# Method: findings, evidence, severity

Used in step 4, and every time something goes into the register.

## Status: how sure are you

| Status | Meaning | What it needs |
|---|---|---|
| **Confirmed** | The weakness exists and can be used. | A reproduction (request and response, test output), or a complete code path read end to end: where attacker input enters, every check on the way, where the impact happens, with file and line for each. |
| **Likely** | The code strongly suggests it, one link is not proven. | The path, and the exact link you could not prove (a middleware you could not find, a configuration value you cannot see, behaviour that needs a running instance). |
| **Unverified** | A lead: a scanner hit, a pattern, a suspicion. | What raised it and what would settle it. |

Rules:

- Without a running instance, a finding is Confirmed only when the code path leaves no doubt. Otherwise it is Likely. Say in the report that dynamic testing was not done.
- A scanner or dependency advisory is Unverified until you have checked that the vulnerable code is present and reachable in this application.
- When you cannot run a tool or look up a current fact (an advisory, a support date), say so and use Unverified; do not present memory as a check.
- "No control found" is not the same as "control absent". Search for it the way the framework would provide it (global middleware, base class, gateway, proxy configuration, platform setting) before recording an absence. If it could live in infrastructure or process you cannot see, do not record a finding: put the question in the questions table of `HUMAN_ACTIONS.md`.
- Record working controls too, briefly. The report must separate "checked and fine" from "not checked".

## False positives: checks before recording

1. Is the code reachable from an entry point in the inventory, or is it dead, test-only or build-time?
2. Is there a guard earlier in the chain (global middleware, decorator, gateway, database policy)?
3. Does the attacker control the input, or does it come from a trusted source?
4. Does the framework already neutralize this (auto-escaping templates, parameterized ORM calls, same-site cookies)?
5. What can the attacker do with it in this application? If the answer is "nothing useful", it is Low or Info, or not a finding.

Re-verify every Critical and High before ranking. When subagents report findings, re-check the key claim of each one yourself; an agent that was asked to find problems tends to find them.

## Severity: impact if used

| Severity | Typical meaning |
|---|---|
| **Critical** | Any unauthenticated or low-privilege attacker gets other tenants' data, any account, code execution, or a live high-privilege secret. Exploitable now. |
| **High** | Serious data exposure, privilege escalation or integrity loss with a precondition (an account, a known identifier, a specific role), or a secret exposed in a place fewer people can reach. |
| **Medium** | A real weakness with limited reach, or a missing standard control that makes another attack much easier. |
| **Low** | Defence in depth; small information leaks; hard to use on its own. |
| **Info** | Hygiene, dead code, observations, decisions for the owner. |

Unauthenticated changes to money, state or records rank with data exposure of the same reach. Denial of service that any anonymous user can cause with one or a few requests is High; one that needs sustained effort or an account is Medium.

Adjust for this application: exposure (internet-facing or internal), who can reach it (anyone, any user, admins only), how many users or tenants are affected, what the data is, and whether another control already limits it. Write one line of reasoning for the severity. Note when two Low findings chain into something worse, and rate the chain.

If the project uses a scoring scheme (CVSS, its own scale), use that as well; do not invent precise scores you cannot justify.

## Priority: what to do first

Severity is impact; priority is order. Fix first what is exposed and easy:

1. Live secrets exposed, unauthenticated access to data or admin functions, known-exploited vulnerabilities in reachable components.
2. Broken authorization and tenant isolation; injection and request forgery reachable by ordinary users.
3. Account takeover paths (recovery, sessions, MFA bypass); business-logic abuse with real cost.
4. Missing standard controls; hardening; hygiene.

For dependency and platform vulnerabilities, rank by evidence, not by score alone: is the vulnerable code reachable in this application; is the vulnerability known to be exploited (a known-exploited catalogue such as CISA KEV); how likely is exploitation (EPSS); then the severity score. A Critical in a build-only tool can wait behind a Medium in the request parser.

Give each finding an effort estimate (S: under two hours, M: up to a day, L: several days) and note dependencies between fixes, so the backlog can be ordered.

## Writing a finding

- **Title:** who can do what. "Any logged-in user can read another tenant's invoices by id", not "IDOR in invoices".
- **Location:** file and line for the missing or broken check, and the entry point id from the inventory.
- **Evidence:** the path or the reproduction. Redact secrets, tokens and personal data; use your own test accounts' data.
- **Impact:** what the attacker gains, in the terms of the threat model.
- **Fix:** the specific change and the layer it belongs at. Mention the siblings that share the flaw.
- **Reference:** a CWE number when it is obvious; a standards reference only if the user wants one.
- **Owner:** agent (a code or configuration change in the repository) or human (a decision, a credential, an external system).

**Ids.** Findings are numbered `F-<PREFIX>-<nn>` (`F-AC-03`, `F-INJ-01`), which keeps them apart from the check ids in the domain references (`AC-7`, `INJ-1`). Record the check or checks that exposed the finding in the register's Check column. Never renumber; a fixed or dropped finding keeps its id and gets a state.

**One flaw, one finding.** Many flaws touch several domains (an unverified token is a token flaw, an access-control flaw and a path to other flaws). Use the prefix of the domain where the broken control lives, record it once, and list the other checks it fails in the Check column.

## State: where the finding is

Open -> Fixed (change applied, negative test passes) -> Retested (independently re-checked; the final state for the agent). Or: Accepted (the user decided to live with it; record who and why), Not applicable, Dropped (did not hold; say why in one line). Whether a fix is deployed is tracked separately in the register; a human confirms it.

## What does not belong in the register

Style preferences, theoretical issues with no path to impact, and advice that applies to every application equally. Put general recommendations in one short section of the report, not as findings.
