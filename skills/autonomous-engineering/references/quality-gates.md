# Quality gates

A gate passes on evidence you have seen: a file, a diff, command output, an observed behaviour. An agent's summary is input to the gate, not the evidence.

Gate states: **passed**, **failed** (fix and re-check), **blocked** (cannot be run; reason recorded), **not applicable** (reason recorded). Record the state and the evidence in `PROGRESS.md`, and in the final report.

| # | Gate | When | Passes when | Evidence |
|---|---|---|---|---|
| 1 | Requirement completeness | before implementation, again before delivery | every FR, NFR and AC maps to a task and a test; at the end, each is met or listed as open | traceability table in the plan |
| 2 | Architecture approval | before implementation | the design uses existing patterns, justifies anything new, covers every requirement and failure path; you checked it against the investigation | design doc and your check notes |
| 3 | Implementation completeness | after integration | every affected layer is done: UI, API, logic, persistence, configuration, permissions, error handling; no stubs or TODOs on live paths | diff read by you; search for leftover placeholders |
| 4 | Code review | after integration | an independent reviewer examined the changed files; each finding is fixed, or declined with a reason | reviewer report and resolution list |
| 5 | Security review | after integration, when required | the review in [security-review.md](security-review.md) ran; no open high or critical finding | security report and resolution list |
| 6 | QA validation | after review fixes | every acceptance criterion has an executed test or observation; main workflow and edge cases exercised | `TEST_REPORT.md` with commands and results |
| 7 | Regression | after the last code change | existing suites pass; neighbouring features checked | test output from the final state of the code |
| 8 | Delivery readiness | before the report | docs updated; new configuration and environment variables documented without values; migrations and rollback noted; operational notes written | list in the report |

## Scaling by level

- **Level 1:** gates 3, 6 and 7 in light form: you read your own diff, run the focused test, run the nearby suite. Gate 5 if the change is security-relevant.
- **Level 2:** all gates; gates 1 and 2 are short checks on the plan; gate 4 by one independent reviewer.
- **Level 3-4:** all gates in full, at every stage for Level 4.

## When a gate fails

1. Find the root cause, not only the symptom.
2. Assign the fix to the agent that owns the code (or do it yourself).
3. Re-run the check that failed.
4. Re-run gate 7 if code changed after it last passed.
5. Repeat until it passes, or record a genuine blocker.

Any code change after gate 4, 5 or 6 passed reopens the gates it could affect. A security fix is re-reviewed; a behaviour change is re-tested.

## When a gate cannot be run

Missing credentials, no sandbox for an external service, no database, no way to start the application: mark the gate **blocked**, state exactly what was not verified and what is needed to verify it, and cover as much as possible another way (mocks, contract tests, static review). Do not convert "blocked" into "passed" in the summary.

## Declining a finding

A review finding may be declined when it is wrong, out of scope, or a matter of taste against project convention. Write the reason next to it. Security findings of high or critical severity are never declined by you alone: fix them or raise them with the user.
