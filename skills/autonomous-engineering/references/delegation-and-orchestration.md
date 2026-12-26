# Delegation and orchestration (phases 6-7, and every agent call)

## How subagents behave

Plan around these facts; confirm them against your own tool descriptions, which win if they differ.

- **Separate context.** A new agent knows only its prompt. It has not seen the conversation, the plan or the other agents' findings unless you put them in the brief or point to files it can read.
- **Only the final message comes back.** You do not see its intermediate steps. Ask for a structured report, and have long results written to the workspace (by the agent if it has edit tools, by you if it is read-only).
- **Parallel means one message.** Several agent calls sent in the same message run at the same time. Calls sent in separate turns run one after another.
- **Background.** Agents may run in the background and notify you when they finish. Never write, predict or assume a result that has not arrived.
- **Tools differ per type.** Read-only types cannot edit; a brief asking them to write a file fails quietly or returns the content as text.
- **No nesting.** Subagents usually cannot spawn agents themselves. Orchestration stays with you in the main session; do not delegate "coordinate the team".
- **Continuation.** If a message tool for agents exists, send the fix request to the agent that did the work; it still has its context. A fresh agent starts from zero.
- **Isolation.** Worktree isolation exists only in git repositories. Elsewhere, parallel safety comes only from disjoint file ownership.
- **Cost.** Each agent spends tokens. Follow the user's rules on model choice, pacing and budgets; in their absence, spawn only agents whose result you will use, and keep a note of what each one cost if the tool reports it.

## The brief

Every delegation contains, in this order:

1. **Role brief** - from [agent-roles.md](agent-roles.md), when using a general-purpose type.
2. **Goal** - the outcome and what it is for, in two or three sentences.
3. **Context** - the findings, decisions and contracts this agent needs, pasted or as file paths to read (workspace files, the skill's reference files by absolute path).
4. **Scope** - the task IDs, the files it may edit, and what it must not touch.
5. **Constraints** - project conventions that matter here, the boundaries from the skill (no secrets, no production, no commits, no unrelated changes), and how tests are run in this project.
6. **Verification** - the command or behaviour that proves each task.
7. **Return format** - the completion report below.

Bad: "Implement the backend for tags." Good: names the endpoints with their contracts, the three files owned, the existing validation helper to reuse, the test command, and what to report.

### Completion report (ask for exactly this)

```
Status: complete | partial | blocked
Tasks: T-03 complete, T-04 partial
Files changed: path - what changed
Commands run: command - result (pass/fail, key output)
Deviations from the plan: ...
Not done / blocked: ... and why
Found along the way: required / recommended / future
```

## Parallel or sequential

Run in parallel when:

- tasks are in independent modules with disjoint files;
- frontend and backend build against a contract that is already agreed and written down;
- research runs beside codebase investigation;
- test scenarios are prepared while implementation proceeds;
- documentation does not touch files under change.

Run in sequence when:

- the task depends on an architecture decision not yet made;
- a migration or schema change must exist first;
- an API contract is not yet agreed;
- two tasks need the same file;
- an integration or security decision needs one coordinated approach.

Before each parallel batch, list the files per agent and check for overlap. Shared files (routing tables, registries, barrel files, config, lockfiles, schema) are the usual collision; assign them to one task or edit them yourself after the batch.

## Tracking progress

Task states in `PROGRESS.md`: `pending → in progress → returned → accepted`, or `rework`, or `blocked`. A task is `accepted` only after you checked it. Record owner, start, result and blockers as they happen. Record significant choices in `DECISIONS.md`.

## Accepting work

For each returned task:

1. Read the completion report; anything partial or blocked goes back into the plan.
2. Read the changed files or the diff. Check they are inside the assigned scope.
3. Run the task's verification yourself, or at minimum the build and the focused tests.
4. Compare against the contract and the conventions from the investigation.
5. Accept, or send back with the specific defect and the evidence.

Common ways agent output is wrong while the report says complete: tests written but not run; tests that pass without exercising the change; a different contract than agreed (field names, status codes); an existing helper reimplemented; edits outside scope; a stub or TODO left on an error path.

Retry policy: send a failed task back to its agent with the evidence, at most twice. After that, change something: split the task, give more context, use a different agent type, or do it yourself. If it is still blocked, record the blocker and continue with independent tasks.

## Resolving conflicts

When two agents disagree (designs, findings, or a reviewer against an implementer), decide by this order: the stated requirements; safety and security; the existing architecture and conventions; simplicity and maintainability. Check the disputed fact in the code yourself instead of weighing which agent sounds more certain. Record the decision and the reason.

## Integration (phase 7)

After the workstreams return, before review:

- Frontend requests and backend responses match the contract: paths, methods, field names, types, error shapes, status codes.
- Data models agree across layers and with the migration.
- Permissions are enforced on the server, not only hidden in the UI.
- Migrations apply cleanly on a development database and can be rolled back if the project supports that.
- Error handling is consistent with the rest of the application.
- Shared components still work for their other users.
- No duplicate or conflicting implementations remain (two helpers for one job, dead first attempts).
- The whole project builds, starts, and the existing tests pass.

Fix integration problems now; review and QA should see the integrated result, not the parts.
