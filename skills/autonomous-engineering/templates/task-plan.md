# Task plan: <task title>

Level: <1-4> - <one-line reason>
Status: draft | reviewed | in execution | complete
Last updated: <date>

## 1. Objective

<the outcome and why it is wanted>

## 2. Scope

In scope:
- 

Out of scope:
- 

## 3. Requirements

<At Level 3+ link to REQUIREMENTS.md. At Level 2 list them here.>

| ID | Requirement | Explicit / implied |
|---|---|---|
| FR-1 | | |
| NFR-1 | | |

Assumptions:
- 

## 4. Existing components to reuse

| Component | Location | Used for |
|---|---|---|
| | `path:line` | |

## 5. Components to modify

| Component | Location | Change |
|---|---|---|

## 6. New components

| Component | Location | Purpose |
|---|---|---|

## 7. Database changes

<models, migrations, rollback; or "none">

## 8. API changes

<endpoints with request, response and error shapes; or "none">

## 9. UI/UX changes

<screens, states (loading, empty, success, error), or "none">

## 10. Security requirements

<controls needed; whether the security review is required and why>

## 11. Workstreams and tasks

| ID | Description | Owner (role / agent type) | Files | Depends on | Output | Completion criteria | Verification |
|---|---|---|---|---|---|---|---|
| T-01 | | | | - | | | `<command or behaviour>` |

## 12. Execution order

| Batch | Tasks | Parallel? | File overlap checked |
|---|---|---|---|
| 1 | T-01, T-02 | yes | yes |

## 13. Testing strategy

<test types, the project's test command, what is mocked, what needs a running app>

## 14. Acceptance criteria and traceability

| AC | Criterion | Tasks | Tests |
|---|---|---|---|
| AC-1 | | T-01 | TS-01 |

## 15. Plan review

- [ ] Every FR, NFR and AC maps to a task and a test
- [ ] Parallel tasks own disjoint files
- [ ] Dependencies are ordered, no cycles
- [ ] Negative and permission cases are planned
- [ ] Docs, configuration and migration tasks included where needed
- [ ] Nothing outside scope

## Revisions

| Date | What changed | Why |
|---|---|---|
