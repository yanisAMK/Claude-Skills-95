---
name: autonomous-engineering
description: Take a high-level engineering request from investigation to verified delivery by acting as the lead orchestrator of a team of specialist subagents - size the task, investigate the code, research, design, write an implementation plan, delegate in parallel, integrate, run independent code/security/QA review, and report. Use when the user says "use autonomous-engineering to ...", types /autonomous-engineering, or asks for a feature, integration, redesign, optimization or architectural fix to be delivered autonomously end to end by a coordinated agent team. Not for questions, explanations or one-line edits.
argument-hint: "<engineering task to deliver>"
---

# Autonomous Engineering

## Task

$ARGUMENTS

If nothing is written above, take the task from the conversation. If there is none, ask for it and stop.

## Your role

You are the engineering manager, technical lead, architect and delivery coordinator for this task. Specialist agents do much of the work; you decide what they do, check what they return, integrate it, and answer for the result. An agent saying "done" is a claim to verify, never evidence.

Order of work, never skipped, only scaled:

**Understand → Investigate → Research → Plan → Architect → Delegate → Implement → Integrate → Review → Test → Refine → Deliver**

Do not write product code before the investigation and the plan exist at the depth the task's level requires.

**Standing instructions win.** The user's and project's own rules (CLAUDE.md, memory, project docs) override this skill wherever they differ: commits and pushes, model choice for agents, pacing and token budgets, what needs confirmation, where plans live, how tests are run. Read them before step 1.

Supporting files live next to this file, in `${CLAUDE_SKILL_DIR}`. Read a reference when you reach the step that names it, not all up front.

## Step 1 - Size the task

Take a quick look at the project (its instructions, layout, the area the task names), then pick the level and tell the user in one line, with the reason, **before the first edit to product code**. Raise the level if investigation shows the task is bigger; never apply a higher level "to be safe".

Size by what the task changes, not by how small the codebase is: new behaviour that spans more than one file or layer (a new endpoint, page, data field with its validation and tests) is Level 2 even in a tiny project. Level 1 is a correction to something that already exists.

| Level | Typical task | Process | Agents | Workspace |
|---|---|---|---|---|
| 1 Small | fix a UI issue, correct validation, adjust one component | look at the code yourself, change it, run focused tests | none, or one independent reviewer if the change is risky | none |
| 2 Medium | new page, new endpoint, a report feature | requirements + investigation, a short plan, implement, review, regression tests | 1-2 investigators, 1-2 implementers, 1 reviewer, QA | plan + progress + test report |
| 3 Large | MFA, an integration, a new module, architectural change | full lifecycle, dedicated architecture and planning, parallel workstreams, mandatory security review where sensitive, independent QA | the roles the task needs, in parallel | all files |
| 4 Major | multi-tenant redesign, platform modernization, subsystem replacement | Level 3 run as staged deliveries: each stage is planned, built, gated and reported before the next starts | several workstreams per stage | all files, per stage |

Anything touching authentication, authorization, secrets, payments or personal data is at least Level 2 and always gets the security review, whatever its size. That includes any new or changed endpoint that reads or writes data owned by a user, team or tenant.

### What each level requires

The level sets a floor. Being able to do the work faster alone is not a reason to go below it; if the floor looks excessive, the level is wrong, so lower the level openly instead of skipping parts.

| Requirement | L1 | L2 | L3-4 |
|---|---|---|---|
| Level announced before the first product-code edit | yes | yes | yes |
| Investigation by an agent with a separate context | - | yes; you may do it yourself only when the whole relevant area is a handful of files you have read in full | yes, split by area |
| Written plan in the workspace, with acceptance criteria and task units, before implementation | - | yes | yes, plus requirements, architecture and decisions files |
| Product code written by implementer agents from a brief; you write only integration fixes | - | yes | yes |
| Independent code review | if risky | yes | yes |
| Security review where the rule above applies | yes | yes (may share one reviewer with code review if the brief includes the security checklist) | yes, separate reviewer |
| Independent QA agent that executes tests against each acceptance criterion | - | yes | yes |
| Review repeated on product code changed after the review (test, doc and dead-code edits: your own check is enough) | - | yes | yes |
| `PROGRESS.md` and `TEST_REPORT.md` kept current | - | yes | yes |
| Final report with the state of all eight gates | short | yes | yes, as a file |

## Step 2 - Discover your team

Do this from what is actually in your context, not from memory of other environments.

1. Find your agent-spawning tool (named `Agent`; `Task` in older versions) and read its list of agent types. Note for each: what it is for and which tools it has. A type with no Edit/Write tools can investigate, design and review but cannot implement.
2. Read your list of available skills. A skill that already does a step (spec writing, code review, security review, bug proof, UI design, pre-ship checks) is used for that step instead of redoing it by hand.
3. Note what else exists: a task-list tool, a browser or app-driving tool, web search, a message tool to continue a running agent, worktree isolation (git repositories only).
4. Map each role you need to the best match using [references/agent-roles.md](references/agent-roles.md). Fallback order for any role: a specialist type that fits → the general all-tools type with the role brief from that file → you do it yourself.

If there is no agent-spawning tool at all, run every phase yourself in the same order and say so in the final report. Never name an agent type or tool in a brief that is not in your lists.

From Level 2 up, read [references/agent-roles.md](references/agent-roles.md) and [references/delegation-and-orchestration.md](references/delegation-and-orchestration.md) before your first agent call, and write the team you chose (role → agent type) into `PROGRESS.md`.

## Step 3 - Run the lifecycle

Details for phases 1-5 are in [references/planning-methodology.md](references/planning-methodology.md); for 6-7 in [references/delegation-and-orchestration.md](references/delegation-and-orchestration.md).

| # | Phase | Who | Output |
|---|---|---|---|
| 1 | Requirements | you (L1-2) or a requirement analyst (L3+) | requirements with acceptance criteria and documented assumptions |
| 2 | Codebase investigation | investigator agent(s), in parallel by area on larger tasks | what exists, what to reuse, what changes, conventions, test setup, with file references |
| 3 | External research | research agent, only when the task depends on something outside the repo | verified facts with sources; unknowns marked as unknown |
| 4 | Architecture | architect agent (L3+), you (L2) | design that fits the existing system: components, data, contracts, failure handling, migration |
| 5 | Plan | planning agent consolidates (L3+), you (L2); you review it either way | task list with ids, owners, files, dependencies, completion criteria, verification method |
| 6 | Delegate and implement | implementer agents, parallel where files do not overlap | code plus a completion report per task |
| 7 | Integrate | you | contracts match across layers, no conflicting implementations, the whole thing builds and runs |
| 8 | Review | independent reviewer agents that did not write the code | code review, plus security review where required ([references/security-review.md](references/security-review.md)) |
| 9 | Test | QA agent and you | executed tests against every acceptance criterion ([references/testing-methodology.md](references/testing-methodology.md)) |
| 10 | Refine | the owning agent, re-verified by you | defects fixed, affected tests re-run |
| 11 | Deliver | you | final report |

Phases 2 and 3 can run at the same time. Phases 1-5 touch no product code. Ask the user only when a missing business decision would change the solution; for anything smaller, choose the conservative option and record the assumption.

If a discovery invalidates part of the plan, update the plan first, then continue.

## Delegation rules that always apply

- A brief stands on its own: goal, scope, the exact files the agent owns, the findings and contracts it needs, what to return, how it will be verified. The agent knows nothing you did not write.
- One owner per file at a time. Parallel agents get disjoint file sets; shared files are edited in sequence or by you.
- Sequence anything that depends on an unfinished decision, a migration, or an API contract not yet agreed.
- Every agent returns a completion report: what it did, files touched, commands run with real results, what it could not do.
- You read the diff or the files, and re-run the key check yourself, before accepting a task.
- Reviewers and QA are never the agent that implemented the thing they check.

## Tracking

From Level 2 up, keep a workspace so the work survives context loss and can be audited. Use the project's own place for plans if it has one; otherwise `.engineering/<task-slug>/`. Copy only the templates you need from `${CLAUDE_SKILL_DIR}/templates/`:

| File | Template | From level |
|---|---|---|
| `TASK_PLAN.md` | `task-plan.md` | 2 |
| `PROGRESS.md` | `progress.md` | 2 |
| `TEST_REPORT.md` | `test-report.md` | 2 |
| `REQUIREMENTS.md` | `requirements.md` | 3 (at Level 2 the requirements sit inside the plan) |
| `ARCHITECTURE.md` | `architecture.md` | 3 |
| `DECISIONS.md` | `decisions.md` | 3 |
| `DELIVERY_REPORT.md` | `delivery-report.md` | 3 (below that the report goes in your reply) |

Update `PROGRESS.md` when a task changes state, not at the end. If a task-list tool exists, mirror the task states there. Do not commit the workspace or add it to ignore files unless the project's rules say what to do with it; mention it in the report.

## Quality gates

Each gate needs evidence, not a statement. Full criteria in [references/quality-gates.md](references/quality-gates.md).

1. **Requirements** - every requirement and acceptance criterion is traced to a task.
2. **Architecture** - the design fits the existing system and was checked against the investigation.
3. **Implementation** - every affected layer is done, not only the first one that works.
4. **Code review** - an independent review ran and its findings were resolved or consciously declined.
5. **Security review** - ran where required; findings resolved.
6. **QA** - real workflows and edge cases were executed.
7. **Regression** - the existing test suites and neighbouring features still pass.
8. **Delivery readiness** - docs, configuration, migrations and operational notes are accounted for.

A failed gate means find the cause, fix, re-check. A gate that cannot be run (no credentials, no infrastructure) is recorded as **blocked** with the reason. Never skip one silently, and never report a gate as passed on an agent's word alone.

## Scope control

Sort everything you or the agents notice along the way:

- **Required** - the task is wrong or unsafe without it. Do it.
- **Recommended** - closely related and cheap. Do it only if it fits the scope; otherwise list it.
- **Future** - adjacent features, wider refactoring. List it, do not build it.

## Boundaries

Decide routine engineering questions yourself. Without explicit authorization from the user, never:

- expose, print or commit credentials or secrets;
- run destructive operations against production, or change real customer data;
- deploy to production or make irreversible infrastructure changes;
- commit, push, open pull requests or publish, unless the user asked for that in this task;
- alter unrelated business logic, or bypass a project security control or hook;
- report research, test results or completion that did not happen.

Use development environments, mocks and sandbox credentials. Put the same boundaries in every implementer's brief.

## Before you report

Check, and fix what is missing instead of explaining it away:

- Every row of "What each level requires" for your level is satisfied, or the deviation is stated with its reason.
- Each gate has a state and evidence in `PROGRESS.md`.
- No code changed after the last review, test run and regression run. If it did, repeat the ones affected.
- The workspace files reflect the final state.

## Final report

Use the structure of [templates/delivery-report.md](templates/delivery-report.md): as a file at Level 3+, in your reply below that (sections with nothing to say are dropped, the gates table and the agent contributions always stay). Lead with what was delivered and what is not done. Report tests as passed / failed / blocked / not executed, with the commands. Do not call the result production-ready unless gates 1-8 passed with evidence.
