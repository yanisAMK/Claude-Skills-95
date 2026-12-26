# Actions for a human

**Application:** <name>  **Date:** <YYYY-MM-DD>

Things this assessment found that code changes in the repository cannot do: credentials, consoles, live systems, decisions. Ordered by urgency. Each has exact steps and a way to confirm it worked.

> No secret values in this file. Name the credential and where it is used.

## Do now

Exposed credentials and anything reachable by an attacker today.

| # | Action | Why (finding) | Steps | How to confirm | Done |
|---|---|---|---|---|---|
| 1 | Revoke and replace <credential type> used by <component> | <F-DATA-nn>: found in <location> | 1. Revoke in <provider>. 2. Create a new one. 3. Set it in <secret store or environment>. 4. Restart <service>. 5. Search provider logs for use since <date first exposed>. | <the old value is refused; the service works with the new one> | [ ] |

Order for a leaked secret: revoke and rotate first, check for misuse, and only then consider removing it from git history. Removing it from history without revoking it protects nothing.

## Before the next release

| # | Action | Why (finding) | Steps | How to confirm | Done |
|---|---|---|---|---|---|
| | Deploy the fixes for <ids> | merged fixes do not protect until deployed | | | [ ] |
| | <console or infrastructure change> | | | | [ ] |

## Decisions needed

| # | Question | Options and consequences | Recommendation | Decided by / date |
|---|---|---|---|---|
| | <Accept the risk of X, or fix at cost Y?> | | | |
| | <Intended behaviour of role R on operation O?> | | | |

An accepted risk is recorded in the findings register with the name of the person who accepted it and the reason.

## Recurring

| Action | How often | Owner | Last done |
|---|---|---|---|
| <Restore a backup into an isolated environment and check it> | <quarterly> | | |

Add only what this assessment showed is missing or untested here: restore drills, an independent penetration test on an authorized environment with an agreed scope, access reviews, key rotation, incident exercises, log reviews.

## Questions the code could not answer

Controls that may exist in infrastructure or process that this assessment could not see.

| # | Question | Related check | Answer |
|---|---|---|---|
| | <Is the database reachable from the internet?> | INFRA-1 | |
| | <When was a restore last tested?> | DET-25 | |
