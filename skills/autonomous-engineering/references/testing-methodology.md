# Testing methodology

Testing answers one question: are the acceptance criteria met, and is what existed before still working? It is driven by the requirements, not by the code that happened to be written.

## Before running anything

Find out how this project runs tests: its scripts, its documentation, its own instructions and warnings. Use the project's test command. Some projects have scripts that touch real services or data when run the wrong way; if the documented way is unclear, read the test configuration before running, and never point tests at production.

## Build the scenario list

Start from the acceptance criteria. For each `AC`, write at least one scenario, then add the scenarios below that apply to the feature:

| Kind | Examples |
|---|---|
| Normal | the main workflow, start to finish |
| Invalid input | missing, empty, too long, wrong type, wrong format, boundary values |
| Unauthorized | not logged in; logged in without the role; another user's or tenant's record |
| Missing data | record not found, empty list, deleted reference |
| Session | expired session or token in the middle of the flow |
| Failure | network error, external service down or slow, partial failure |
| Repetition | duplicate request, double submit, retry |
| Concurrency | two users changing the same thing |
| Recovery | retry after failure, state after an interrupted operation |

Give each scenario an id (`TS-01`) and the `AC` it covers.

## Choose the test type

Use the lowest level that proves the scenario, in the project's existing framework and style:

- **Unit** - logic and validation.
- **Integration / API** - endpoints with persistence and permissions.
- **End-to-end** - the user workflow through the real UI, when a browser or app-driving tool exists.
- **Security** - the permission and input scenarios from the security review.
- **Performance** - only when there is a performance requirement; measure before and after.
- **Manual exploratory** - what automation does not reach; still recorded.
- **Regression** - the existing suites, plus the features next to the change.

Do not add a new test framework to prove a point; if the project has no tests at all, say so and use the lightest approach that fits its stack.

## Run it for real

- Run the new tests and see them pass. Where practical, confirm a new test fails without the change; a test that passes either way proves nothing.
- Run the application and walk the main workflow when the environment allows: UI, the request it sends, the stored result, a reload.
- Check the browser console and server logs for new errors during the run.
- Run the existing suites last, on the final state of the code.

Use development data, mocks and sandbox credentials. Label mocked results as mocked.

## Report honestly

Each scenario gets exactly one status:

- **Passed** - executed, expected result observed.
- **Failed** - executed, wrong result. Include what happened.
- **Blocked** - could not be executed; say what is missing.
- **Not executed** - not attempted; say why.

Record the command and the relevant output for executed tests in `TEST_REPORT.md`. Only executed tests count as evidence. "Should work" and "the code looks correct" are not test results.

## Defects

For each failure: steps to reproduce, expected against actual, suspected cause. Then:

1. Find the root cause.
2. Send the fix to the owner of the code; QA does not patch product code to make its own test pass.
3. Re-run the failed scenario.
4. Re-run the regression suites.
5. Repeat until fixed, or record a real blocker.

A test that fails because the test is wrong is fixed in the test, with a note. A failing test is never deleted, skipped or loosened to get a green run.
