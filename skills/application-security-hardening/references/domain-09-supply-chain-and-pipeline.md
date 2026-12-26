# Domain 9: Supply chain and build pipeline

**Applies** always. Software Supply Chain Failures is a category of its own in the OWASP Top 10:2025, and the build pipeline is a production system: whoever controls it controls what ships.

## Map first

- **Dependencies:** package manifests and lockfiles for every component and language; direct against transitive counts; vendored code; packages installed in build files outside the manifest.
- **Runtimes and base images:** language runtime versions, operating-system base images, database and proxy versions, and the support status of each.
- **The pipeline:** every CI/CD workflow, what triggers it, what secrets and permissions it has, what third-party actions, plugins or scripts it runs, where artifacts go, how deployment is triggered and by whom.
- **Registries and sources:** public registries, private registries, git dependencies, `curl | sh` installers, scripts downloaded at build or start.
- **Repository protections:** branch protection, required reviews, who can push, who can change the pipeline.

## Checks

**Known vulnerabilities**

- SC-1 Run the ecosystem's audit tool for every component, production dependencies first. Treat the output as leads and rank each by: is the vulnerable code reachable in this application (is the package imported, is the affected function used, can attacker input get there); is it known to be exploited (a known-exploited catalogue such as CISA KEV); exploitation likelihood (EPSS); then the severity score. Development-only and build-only packages matter less, unless they run in CI with secrets.
- SC-2 Fix in this order: non-breaking updates within the same major version; packages that are unused (remove them, which is the best fix); deprecated packages with no fix (replace); major upgrades (plan, test, do not force). Never apply a forced or breaking bulk fix without running the tests.
- SC-3 **Runtime and platform end of life.** The language runtime, framework major version, base image and database are still supported and patched. A runtime that is past its end of life receives no fixes for new vulnerabilities, whatever the dependency audit says. Check the vendor's support calendar; note the patch level as well as the major version.
- SC-4 Dependencies that are deprecated, unmaintained (no release in years, archived repository) or single-maintainer with broad use are flagged for replacement over time.
- SC-5 Container images and build artifacts are scanned for operating-system and library vulnerabilities where a scanner is available.

**Integrity of what gets installed**

- SC-6 A lockfile exists, is committed, and is what CI and image builds install from, using the reproducible install command (`npm ci`, `pnpm install --frozen-lockfile`, `pip install --require-hashes`, and equivalents). A build that ignores the lockfile is a finding.
- SC-7 Lifecycle or install scripts of dependencies do not run by default where the package manager allows turning them off, with an explicit allowlist for packages that need a build step.
- SC-8 A release cooldown is configured where the package manager supports it (a minimum age for new versions, for example npm's `min-release-age`, in days, or pnpm's `minimumReleaseAge`, in minutes), so a freshly published malicious version is not pulled in immediately. Security updates may need an exception.
- SC-9 Dependency confusion and typosquatting: private package names are scoped and the registry mapping is explicit, so a public package with the same name cannot be installed instead; new dependencies are checked for name, publisher, age and download history.
- SC-10 Base images and third-party CI components are pinned to a digest or a full commit hash, not a moving tag (`latest`, `v3`). Images come from trusted publishers.
- SC-11 Nothing is fetched and executed at build or start without verification: remote scripts piped to a shell, binaries downloaded without a checksum, git dependencies on a branch.
- SC-12 Unused dependencies are removed; the fewer packages, the smaller the problem.
- SC-13 A software bill of materials can be produced for a release, and artifacts carry provenance where the platform supports it.

**The pipeline**

- SC-14 Workflow tokens have least privilege: the default token is read-only and each job declares only the permissions it needs.
- SC-15 Untrusted input never reaches a shell: event fields such as pull request titles, branch names, issue bodies and commit messages are passed through environment variables, never interpolated into a script line (script injection).
- SC-16 Workflows triggered by forks or by untrusted contributors do not run with secrets or write permissions. Triggers that run in the context of the base repository with access to secrets (such as `pull_request_target` or `workflow_run` on GitHub) never check out and execute the contributor's code.
- SC-17 Secrets are scoped to the environments and branches that need them, protected environments require approval for production, and secrets never appear in logs (no `set -x` around them, no echo, no artifact upload of the workspace).
- SC-18 Cloud access from CI uses short-lived federated credentials (OIDC) instead of long-lived keys where the platform supports it, with the trust policy restricted to the specific repository and branch.
- SC-19 Self-hosted runners are not used for public repositories or untrusted code, and are ephemeral where they are used.
- SC-20 Caches and artifacts cannot be poisoned by an untrusted job and then consumed by a trusted one.
- SC-21 Who can change the pipeline, approve a deployment or bypass a check is limited; branch protection covers the default and release branches (review required, no force push, status checks required, applies to admins).
- SC-22 The build produces the deployed artifact from the reviewed commit, and deployment uses that artifact; nobody builds production from a laptop.

**Security checks in the pipeline**

- SC-23 Static analysis (SAST) for the project's languages runs on changes; findings above an agreed severity block the merge.
- SC-24 Dependency analysis (SCA) runs on changes and on a schedule, since new advisories appear without a code change.
- SC-25 Secret scanning runs on every push and, ideally, before commit; the hosting platform's push protection is on where available.
- SC-26 Infrastructure-as-code and container build files are scanned for misconfiguration where they exist.
- SC-27 Dynamic testing (DAST) runs against a deployed test environment where one exists, never against production without agreement.
- SC-28 The security regression tests from this work (authorization, tenant isolation, fixed findings) run in CI and block the merge.
- SC-29 It is written down which findings block a release, who owns triage, and the deadline by severity. Tools that nobody reads are worth nothing.
- SC-30 Dependency update automation is configured, with grouping and a cooldown, and someone reviews what it proposes.

## Negative tests

By default these are answered by reading the workflow files. Running them for real needs the user's approval, a test repository, and obviously fake values (a realistic-looking key can trigger a provider's automatic revocation).

- Would the build fail with the lockfile out of sync?
- Which secrets and permissions would the jobs of a pull request from a fork get?
- Would a shell metacharacter in a branch name or pull request title be executed by a workflow step?
- Would a committed secret be blocked or reported by the scanner?
- Would a known-vulnerable package version be flagged by the pipeline?

## Fix patterns

- Apply safe updates and removals first, with the test suite as the gate; open separate tracked items for each major upgrade.
- Move the runtime and base image to a supported version in one deliberate change, tested on its own.
- Add a top-level read-only permission block to every workflow, then grant per job.
- Replace moving tags with digests or commit hashes; let update automation keep them current.
- Add the three baseline CI jobs (dependency audit, secret scan, static analysis) using the tools the team already has or widely used open-source ones, starting in report-only mode if the backlog is large, with a date for enforcement.

## Leave to a human

Repository and organization settings (branch protection, push protection, who has admin), registry and cloud trust configuration, buying or enabling scanning services, and the release-blocking policy.
