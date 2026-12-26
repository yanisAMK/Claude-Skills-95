# Findings register

**Application:** <name>  **Started:** <YYYY-MM-DD>  **Last updated:** <YYYY-MM-DD>  **Commit:** <id>

> This file lists exploitable weaknesses. Keep it private. Never write a secret value here: location, type and a redacted form only.

## Legend

**Severity** (impact if used): Critical, High, Medium, Low, Info.

**Status** (how sure):
- **Confirmed**: reproduced, or the complete code path was read from input to impact.
- **Likely**: the code strongly suggests it; one named link is not proven.
- **Unverified**: a lead (scanner hit, pattern); what would settle it is stated.

**State** (where it is): Open, Fixed (change applied, negative test passes), Retested (independently re-checked), Accepted (decided by the owner, with name and reason), Not applicable, Dropped (did not hold). Deployment is tracked in its own field and confirmed by a human.

**Owner**: Agent (a change in this repository) or Human (a decision, a credential, an external system).

**Effort**: S (under 2 hours), M (up to a day), L (several days).

**Ids**: findings are `F-<PREFIX>-<nn>` and are never renumbered. The prefixes are the domains': AUTH, TOK, AC, INJ, OUT, BL, WEB, DATA, SC, INFRA, DET, AI. The **Check** column holds the check ids from the domain references that the finding fails (`AC-7`, `TOK-1`). One flaw is one finding, under the domain where the broken control lives.

## Summary

| | Critical | High | Medium | Low | Info |
|---|---|---|---|---|---|
| Open | | | | | |
| Fixed, awaiting retest | | | | | |
| Retested | | | | | |
| Accepted | | | | | |

| | Confirmed | Likely | Unverified |
|---|---|---|---|
| All findings | | | |

## Register

| Id | Check | Sev | Status | State | Title (who can do what) | Location | Owner | Effort | Depends on |
|---|---|---|---|---|---|---|---|---|---|
| F-AC-01 | AC-7, AC-15 | High | Confirmed | Open | <Any logged-in user can ...> | `path:line`, EP-0xx | Agent | M | - |

## Details

Use the full block for Critical and High findings. For Medium, three lines are enough: evidence, impact, fix. Low and Info findings stay as table rows with a one-line note.

### <Id>: <title>

- **Severity and reasoning:** <severity>, because <exposure, who can reach it, what is affected>.
- **Status:** <Confirmed | Likely | Unverified>. <For Likely and Unverified: the link that is not proven and what would prove it.>
- **Location:** `<file:line>` and entry point <EP-id>.
- **Evidence:** <the code path from input to impact with file:line for each step, or the reproduction: request, response, test output. Redacted. Test accounts only.>
- **Impact:** <what the attacker gains, in the threat model's terms; abuse case T-id.>
- **Recommended fix:** <the specific change and the layer it belongs at.>
- **Siblings:** <other places with the same flaw, or "searched, none found" with the search used.>
- **Reference:** <CWE-nnn; standard requirement if a mapping was asked for.>

Filled in when fixed:

- **Fix applied:** <files changed; one line on what changed.>
- **Negative test:** `<test file and name>`; failed before the fix: <yes, output | not shown, why>; passes after: <yes>.
- **Positive check:** <the legitimate use still works: test or manual step.>
- **Retest:** <by whom (separate agent | second pass | person), date, bypass attempts made, result.>
- **Deployed:** <yes, date | no, waiting for a human>.

## Check ledger

One line per domain, using the check ids of its reference. This is the record of what "reviewed" means.

| Domain | Failed | Passed | Not applicable | Not checked (why) |
|---|---|---|---|---|
| 1 Authentication and sessions | AUTH-1, 6, 8 | AUTH-21, 27 | AUTH-10 to 15 (no MFA feature: see F-AUTH-02) | AUTH-4 (needs running instance) |
| 2 Federation, tokens and API keys | | | | |
| 3 Access control and tenant isolation | | | | |
| 4 Injection and untrusted input | | | | |
| 5 Outbound requests and integrations | | | | |
| 6 Business logic and abuse | | | | |
| 7 Web client and transport | | | | |
| 8 Secrets, cryptography and data protection | | | | |
| 9 Supply chain and build pipeline | | | | |
| 10 Infrastructure and runtime | | | | |
| 11 Detection, response and recovery | | | | |
| 12 AI and LLM features | | | | |

## Working controls

Checked and found to work. One line each, with the evidence.

| Domain | Control | Evidence |
|---|---|---|
| | | |

## Not reviewed

| Domain or area | Reason | What it would take |
|---|---|---|
| | | |
