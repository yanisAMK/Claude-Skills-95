# Threat model

**Application:** <name>  **Date:** <YYYY-MM-DD>  **Based on:** `ATTACK_SURFACE.md` of <date>

Keep this to what is specific to this application. Its purpose is to decide what the audit looks at first.

## What must be protected

| # | Asset | Why it matters | Where it lives |
|---|---|---|---|
| 1 | <all tenants' data> | | |
| 2 | <ability to act as any user> | | |
| 3 | <stored third-party credentials> | | |

## Who might attack

| Actor | Starting position | Motivation |
|---|---|---|
| Anonymous internet user | no account | |
| Lowest-role user | valid account in a tenant | |
| User of another tenant | valid account elsewhere | |
| Tenant admin | full rights in one tenant | |
| External party | a link or token to one object | |
| Compromised dependency or CI job | code execution in build or runtime | |
| Insider or compromised staff account | internal access | |
| Hostile third-party service or data source | controls responses, webhooks or imported content | |

Remove actors that do not exist here; add the ones that do.

## Abuse cases

Write each as: **As** <actor>, **I can** <action through entry point>, **which gives me** <impact on asset>.

| Id | Abuse case | Entry points | Existing mitigation (file:line or "none found") | Likelihood | Impact | Rank | Recommended control | Residual risk after it |
|---|---|---|---|---|---|---|---|---|
| T-01 | As a user of another tenant, I can read records by changing the id in the URL, which gives me that tenant's data. | EP-0xx | | High / Medium / Low | High / Medium / Low | 1 | | |
| T-02 | | | | | | | | |

Prompts to walk through for each important workflow:

- Pretend to be someone else. Reuse or forge a token, session or link.
- Reach an object, field or function that is not yours.
- Change something without leaving a trace, or change the trace.
- Skip a step, repeat a step, do two steps at once.
- Approve your own request, directly or by rearranging who approves.
- Make the server call an address, send a message or spend money for you.
- Feed hostile content through a file, an import, a webhook, a third-party response or a model.
- Use up a shared resource so others cannot work.
- Learn what exists: accounts, tenants, identifiers.

## Assumptions

<What this model takes for granted and has not checked: the network is private, the identity provider is trustworthy, staff accounts use MFA. Each is a question for the owner.>

## Audit order

From the ranking: the domains and entry points to review first, and why.

1. <Domain 3, operations EP-0xx to EP-0yy: highest-ranked abuse cases T-01, T-04>
2.
3.

## Open questions for the owner

- <Intended behaviour that the code and documentation do not settle>

## Revisit when

A new integration, a new role or tenant type, a new entry point type, a change to authentication or data storage, or an incident.
