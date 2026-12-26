# Planning methodology (phases 1-5)

Nothing in these phases changes product code. Their output is the plan that implementation follows.

## Phase 1 - Requirements

Goal: know what "done" means before looking for how.

Produce (in `REQUIREMENTS.md` at Level 3+, inside the plan at Level 2):

- **Objective** - the outcome the user wants and why.
- **Functional requirements** - numbered `FR-1…`, each marked *explicit* or *implied*.
- **Non-functional requirements** - `NFR-1…`: security, performance, accessibility, compatibility, only those that apply.
- **Roles and workflows** - who does what, step by step.
- **Edge cases and failure scenarios.**
- **Out of scope** - what will not be built, to stop drift later.
- **Acceptance criteria** - `AC-1…`, each one checkable by a test or an observation. "Works well" is not a criterion; "a user without role X gets 403 on endpoint Y" is.
- **Assumptions** - each minor ambiguity you resolved and how.
- **Open questions** - only those needing a business decision.

Ask the user when the answer changes the solution: which roles may do something, whether data may be removed, which of two incompatible behaviours is wanted, a paid or external dependency. Ask once, with all such questions together, and continue with the work that does not depend on the answers. Do not ask about naming, layout, library choice within existing conventions, or anything the codebase already answers.

## Phase 2 - Codebase investigation

Goal: know what exists before proposing anything new. Read the project's own instructions and documentation first.

Cover what applies: project structure, architecture, the frontend and backend paths the task touches, data models and relationships, endpoints, existing services and components, authentication and authorization on the path, integrations, design patterns, test infrastructure and how tests are run, dependencies, configuration, documentation, relevant technical debt.

Splitting: one investigator for a contained area. For larger tasks, split by independent area (for example data layer / API layer / UI / auth) and run them in parallel, each with a distinct question so they do not repeat each other.

The result must state three lists: **reuse**, **modify**, **introduce**. Every claim cites `path:line`. Spot-check the claims the design will rest on by opening the files yourself; investigators do misread code.

## Phase 3 - External research

Only when the task depends on something outside the repository: a third-party API, a protocol, a framework capability, a compatibility or licensing question. Give the research agent specific questions, not a topic. Require a source URL per fact and a clear "could not confirm" list. An unverified capability is treated as absent until proven by documentation or a sandbox call.

Research and investigation run in parallel.

## Phase 4 - Architecture

Goal: one design that satisfies the requirements and fits the system as it is.

Give the architect the requirements, the investigation findings and the research. The design defines: components and responsibilities, data model and migrations, API contracts (request, response, errors, status codes), frontend and backend changes, external integrations, security controls, failure handling, performance considerations, backwards compatibility, migration and rollback.

Check the design yourself before planning (Gate 2):

- Does it use the existing patterns, components and libraries the investigation found?
- Is every new dependency or abstraction justified?
- Does each requirement have a place in the design?
- Are the contracts precise enough that frontend and backend can be built separately?
- What happens on each failure path?

For significant choices, record the decision, the alternatives and the reason in `DECISIONS.md`.

## Phase 5 - Plan

At Level 3+ a planning agent consolidates everything; at Level 2 you write the plan. Either way you review it before any implementation starts.

The plan (`TASK_PLAN.md`, from `templates/task-plan.md`) contains: objective, scope, requirements, components to reuse, to modify, to introduce, database changes, API changes, UI/UX changes, security requirements, workstreams, dependencies, agent assignments, testing strategy, acceptance criteria.

### Task units

Every task has:

| Field | Meaning |
|---|---|
| ID | `T-01`, stable for the life of the plan |
| Description | one outcome, small enough for one agent in one go |
| Owner | role, and the agent type that will hold it |
| Files | the files or modules it may edit |
| Depends on | task IDs that must be accepted first |
| Output | what exists when it is done |
| Completion criteria | conditions that make it done |
| Verification | the command to run or the behaviour to observe |

Sizing: a task that needs more than a few files across more than one layer is two tasks. A task whose verification is "looks right" needs a better verification.

### Plan review checklist

- Every `FR`, `NFR` and `AC` maps to at least one task and one test.
- No two tasks that can run in parallel list the same file.
- Dependencies form no cycle; migrations and contracts come before what uses them.
- Each task names files that exist (or says "new").
- Tests are planned for negative and permission cases, not only the normal path.
- Documentation, configuration and migration tasks are present if the change needs them.
- Nothing in the plan is outside the stated scope.

### Revising the plan

When implementation finds something that invalidates part of the plan (an assumed function does not exist, a contract cannot work, a hidden dependency), stop the affected tasks, update the plan and `DECISIONS.md`, tell any agent whose task changed, then continue. Small corrections that do not affect other tasks are noted in `PROGRESS.md` only.

### Level 4 staging

Split the initiative into stages that each leave the system working. Plan the first stage in full detail and later stages in outline; replan each stage when it starts, using what the previous one taught. Each stage passes all gates and gets its own report before the next begins. Check in with the user between stages.
