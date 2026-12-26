# Method: fixing and verifying

Used in steps 5 and 6. A change is not a fix until a test that performs the attack fails against it.

## Before touching code

- Confirm the mode allows changes and the finding is assigned to you, not to a human.
- Run the existing tests and note the baseline, so you can tell your breakage from old breakage.
- Check the working tree. Do not mix security fixes into someone's uncommitted work without saying so.
- Read the project's conventions for the layer you will change (how other guards, validators and tests are written) and follow them.

## The negative test first

Write the attack as an automated test in the project's own test framework, at the level where the flaw lives. The test performs the attack and asserts that it is refused, so it fails while the flaw exists and passes once it is fixed:

| Flaw | Test shape |
|---|---|
| Missing authorization | Call the operation as a role that must be refused; expect 403 (or 404 where existence is hidden) and no state change. |
| Cross-tenant access | Create an object in tenant A; as a user of tenant B read, update, delete, list, export and search for it; expect refusal and that the object is unchanged. |
| Injection | Send the payload that changes the query or command; expect it to be treated as data. |
| Request forgery (server-side) | Ask the server to fetch an internal address, a redirect to one, and a hostname that resolves to one; expect refusal before any connection. |
| Race | Send the same state-changing request many times at once; expect exactly one to succeed. |
| Token misuse | Present an expired, reused, tampered, wrong-audience or other-user token; expect refusal. |
| Missing limit | Exceed the limit; expect throttling, and that the limit cannot be reset by a parallel or slightly varied request. |

Run it against the current code and watch it fail: that failure is the proof that the attack works. A test that already passes before the fix proves nothing: either the finding is wrong or the test is. Resolve that before going on.

Assert on the effect, not only the status code. A handler that returns 403 after deleting the record passes a status-only test.

## The fix

- **Fix at the right layer.** One guard in shared middleware, a base query scoped by tenant, a central output encoder or a schema at the boundary is better than the same check pasted into every handler, and makes the next handler safe by default. Use the existing mechanism if the project has one; extend it rather than add a second.
- **Deny by default.** New guards refuse when the rule, the role or the tenant is missing. An error inside a security check must result in refusal (fail closed), never in access.
- **Fix the class, not the instance.** After the fix, search for the same pattern across the codebase. Fix the siblings in the same pass when they are the same change; otherwise add them to the register.
- **Keep it small.** No refactors, renames or upgrades that are not needed for the fix. If the finding needs a redesign (a tenant model, an authentication change, a storage migration), write the proposal with its risks and stop for a decision.
- **Do not weaken something else.** No disabling of checks, tests or lint rules to get green. No new secrets in code. No wider permissions to make a test pass.
- **Mind compatibility.** Check clients, integrations and stored data that depend on the behaviour you are closing. When a legitimate use breaks, stop and report the trade-off.
- **Configuration and infrastructure** fixes in files you can see (headers, cookie flags, container user, CI permissions) are yours. Anything that needs a console, a live credential or a production change goes to the human list with the exact steps.

## After the fix

1. The negative test passes.
2. A positive test passes: the legitimate user can still do the legitimate thing.
3. The existing suite is at least as green as the baseline. Investigate every new failure; do not edit a test to fit unless the test asserted the vulnerable behaviour, and say so when you do.
4. Try to bypass your own fix: another HTTP method, another route to the same handler, a bulk or export variant, a different encoding or case, a parallel request, the same operation through a background job or realtime channel.
5. Update the register: files changed, the test's name and location, the result, remaining siblings.

## Retest and closure

- For every Critical and High finding, the retest is done by someone who did not write the fix: a separate agent given only the finding and the diff, asked to find a bypass; or, with no agents, a second pass of your own in which you read only the diff and the finding and argue against the fix.
- Revert check: save the fix as a patch of only the files it touched (`git diff -- <files> > fix.patch` in the workspace), reverse it (`git apply -R fix.patch`), confirm the negative test fails again, then re-apply it (`git apply fix.patch`) and confirm the files match. Never use `git stash` for this: it sweeps up the user's other uncommitted work. This proves the test guards the fix. Skip only when reverting is unsafe, and say so.
- The finding moves to Retested with the evidence: test name, command, result, date. A finding without retest evidence stays at Fixed.
- Keep the negative tests in the suite as regression tests, named so their purpose is obvious. If the project has CI, they run there.

## When no test framework or environment exists

Say so, then do the best available: a script that reproduces the request, a unit test of the guard in isolation, or a documented manual reproduction with before and after output. Mark the finding Fixed, not Retested, and list "no automated regression test" as a limitation.

## What stays with a human

- Revoking and rotating any credential, key or certificate; purging history after that.
- Changes in cloud consoles, DNS, identity providers, payment providers and other third-party dashboards.
- Deploying the fixes, and confirming on the live system that they are active.
- Accepting a risk instead of fixing it.
- Restore drills, incident exercises, independent penetration tests.

Write each as an action with the exact steps, why it matters, and how to confirm it worked. A fix that is merged but not deployed is not protecting anyone; the report must say which fixes still wait for deployment.
