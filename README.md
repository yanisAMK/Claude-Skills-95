<div align="center">

# Claude Skills

**Skills that make [Claude Code](https://claude.com/claude-code) work like a senior engineer and a security lead, not a fast typist.**

![Skills](https://img.shields.io/badge/skills-2-6f42c1)
![Made for](https://img.shields.io/badge/made%20for-Claude%20Code-d97757)
![Format](https://img.shields.io/badge/format-Agent%20Skills-2ea44f)
![Dependencies](https://img.shields.io/badge/dependencies-none-lightgrey)
![License](https://img.shields.io/badge/license-MIT-blue)

</div>

A skill is a folder of instructions that Claude loads when a task calls for it, or when you type its name as a slash command. The skills here share one idea: **a claim is not a result.** Work is planned before it is written, checked by someone who did not write it, and reported with what was verified and what was not.

| Skill | Type it | What you get |
|---|---|---|
| 🛡️ [application-security-hardening](skills/application-security-hardening/SKILL.md) | `/application-security-hardening` | A security assessment and hardening pass over your own application: every entry point mapped, twelve security domains audited, findings with evidence, fixes proven by tests that perform the attack, and an honest report. |
| 🧭 [autonomous-engineering](skills/autonomous-engineering/SKILL.md) | `/autonomous-engineering` | An engineering task taken from investigation to verified delivery. Claude leads a team of specialist subagents: investigate, plan, implement, review, test, report. |

## Contents

- [Install](#install)
- [application-security-hardening](#%EF%B8%8F-application-security-hardening)
- [autonomous-engineering](#-autonomous-engineering)
- [Adding another skill](#adding-another-skill)

## Install

Requires Claude Code. Pick one way.

### Option 1: install script

```bash
git clone https://github.com/yanisAMK/Claude-Skills-95.git
cd Claude-Skills-95
./install.sh
```

This copies the skills into `~/.claude/skills/`, so they work in every project. Start a new Claude Code session afterwards.

| Command | Effect |
|---|---|
| `./install.sh` | install all skills for your user |
| `./install.sh --project` | install into the current project's `.claude/skills/` (shared with whoever uses that repository) |
| `./install.sh --project DIR` | install into another project |
| `./install.sh application-security-hardening` | install one skill by name |
| `./install.sh --list` | list the skills in this repository |
| `./install.sh --uninstall` | remove them |

If a skill with the same name is already installed, it is moved to `~/.claude/skills-backup/` first, never overwritten. To update, `git pull` and run the script again.

### Option 2: as a plugin

Inside Claude Code:

```
/plugin marketplace add yanisAMK/Claude-Skills-95
/plugin install claudeskills@claudeskills
```

Installed this way, skill names carry the plugin prefix: `/claudeskills:application-security-hardening`, `/claudeskills:autonomous-engineering`.

### Option 3: by hand

Copy a folder from `skills/` into `~/.claude/skills/` (Windows: `%USERPROFILE%\.claude\skills\`).

---

## 🛡️ application-security-hardening

Most security checklists tell an assistant to "implement rate limiting" and "prevent IDOR". The assistant adds some code, ticks the box, and nothing has been proven. This skill works the other way round: it finds out what your application really exposes, proves what is weak, fixes what matters most, and tells you plainly what it could not check.

### Use

```
/application-security-hardening assess
/application-security-hardening full
/application-security-hardening assess access-control,secrets quick
/application-security-hardening verify
```

or in plain words: "Do a security assessment of this app before the pentest." / "Harden the API, start with tenant isolation."

| Mode | What it does | Changes code |
|---|---|---|
| `assess` (default) | Map, threat-model, audit, report. Findings, evidence, a fix plan. | no |
| `harden` | Fix the findings already in the register, test, report. | yes |
| `verify` | Retest fixed findings and re-check the register against the current code. | tests only |
| `full` | All of it: assess, show the plan and wait for your go-ahead, fix, verify, report. | yes |

Depth is `quick`, `standard` (default) or `deep`. Scope is the whole project unless you name a path, a service or a list of domains.

### How it works

```mermaid
flowchart LR
    A[Authorize<br/>and scope] --> B[Map every<br/>entry point]
    B --> C[Threat<br/>model]
    C --> D[Audit<br/>12 domains]
    D --> E[Findings<br/>with evidence]
    E --> F[Fix<br/>by risk]
    F --> G[Negative test<br/>and retest]
    G --> H[Honest<br/>report]
    E -. assess mode .-> H
```

Three rules shape every run:

1. **Inspect before changing.** The checklists are questions about your application, not features to add. A control that exists and works is recorded as working.
2. **Coverage is counted, not claimed.** The report says how many entry points exist and how many were reviewed, and lists the rest.
3. **Evidence or it is not confirmed.** A finding is Confirmed only with a reproduction or a complete code path. A fix counts only when a test that performs the attack fails against it. Everything else is labelled Likely or Unverified.

### The twelve domains

| # | Domain | Examples of what it looks for |
|---|---|---|
| 1 | Authentication and sessions | password storage, brute force, MFA bypass paths, recovery flows, session revocation |
| 2 | Federation, tokens and API keys | JWT algorithm and audience checks, OAuth and OIDC flows, SAML, key lifecycle, service-to-service trust |
| 3 | Access control and tenant isolation | missing permission checks, IDOR/BOLA, mass assignment, isolation in jobs, caches, search, files and realtime |
| 4 | Injection and untrusted input | SQL and NoSQL injection, command and template injection, XSS, deserialization, uploads, archives, parsers |
| 5 | Outbound requests and integrations | SSRF, webhook signatures and replay, hostile third-party data, stored integration credentials |
| 6 | Business logic and abuse | skipped steps, self-approval, race conditions, rate and cost limits, checks that fail open |
| 7 | Web client and transport | TLS, HSTS, Content Security Policy, cookies, CSRF, CORS, redirects, GraphQL and WebSocket |
| 8 | Secrets, cryptography and data | secrets in code, history and images, weak cryptography, encryption at rest, retention |
| 9 | Supply chain and build pipeline | reachable vulnerabilities, end-of-life runtimes, lockfiles, install scripts, CI permissions and injection |
| 10 | Infrastructure and runtime | exposed ports and stores, container hardening, cloud roles, metadata service, environments |
| 11 | Detection, response and recovery | security logging, alerting, audit trail integrity, incident readiness, tested restores |
| 12 | AI and LLM features | prompt injection, tool permissions, output handling, retrieval isolation, cost limits |

Domains that do not apply to your application are marked "not applicable" with the reason. They are never skipped silently.

### What you get

Five files in `.security/` (or your project's own place for such documents):

| File | Content |
|---|---|
| `ATTACK_SURFACE.md` | components, every entry point with its guard, roles, the authorization matrix, sensitive data |
| `THREAT_MODEL.md` | assets, actors, abuse cases for your real workflows, the audit order |
| `FINDINGS.md` | each finding with severity, status, location, evidence, fix, test and retest |
| `HUMAN_ACTIONS.md` | what only a person can do: revoke credentials, change consoles, decide, deploy |
| `SECURITY_REPORT.md` | position, coverage, what was fixed with proof, what remains, limits |

These files describe how to attack your application. Keep them private.

### What it will not do without being asked

Test anything you do not own, touch production, run destructive or disruptive tests, print a secret value, rotate live credentials, rewrite git history, commit or push. It will not call your application "secure", and it will not present itself as an independent penetration test of its own fixes.

### Good to know

- A `standard` run on a real application reads a lot of code and, with subagents, uses many more tokens than a normal request. Start with `assess` and a narrow scope if you want to see how it behaves.
- It works without subagents; it then runs the same steps in sequence.
- It uses the scanners your project already has and suggests open-source ones. It asks before adding any.
- The references draw on the OWASP Top 10:2025, the OWASP API Security Top 10, ASVS 5.0, the OWASP lists for LLM and agentic applications, NIST SP 800-63B and RFC 9700. Editions change; the skill tells Claude to check the current one before quoting it.
- It is a hardening pass, not a certification and not a guarantee.

### Files

```
skills/application-security-hardening/
├── SKILL.md                 the workflow: modes, ground rules, seven steps
├── references/              read by Claude at the step that needs them
│   ├── method-mapping.md             inventory, authorization matrix, threat model
│   ├── method-findings.md            evidence, status, severity, priority
│   ├── method-fix-and-verify.md      negative tests, fixing, retesting
│   ├── domain-01 ... domain-12       one checklist per security domain
│   └── standards.md                  sources, editions, tools
└── templates/               copied into the project's workspace
    ├── attack-surface.md
    ├── threat-model.md
    ├── findings-register.md
    ├── human-actions.md
    └── security-report.md
```

---

## 🧭 autonomous-engineering

### Use

```
/autonomous-engineering add MFA to the login flow
```

or in plain words: "Use autonomous-engineering to integrate GitHub and GitLab."

### What happens

1. **Sizes the task.** Level 1 (small fix) to Level 4 (major initiative). The level decides how much process is applied, so a small fix stays small.
2. **Discovers the team.** It reads the agent types and skills available in your session and maps roles to them. No specific agents are required; roles without a specialist run on the general-purpose agent with a role brief.
3. **Investigates and plans before coding.** Requirements with acceptance criteria, a codebase investigation, research when something external is involved, a design, then a plan made of small tasks that each have an owner, files and a verification command.
4. **Delegates.** Implementer agents work in parallel on files that do not overlap. Claude reads their output and re-runs the checks before accepting anything.
5. **Reviews and tests independently.** Code review, security review where the change is sensitive, and QA are done by agents that did not write the code.
6. **Reports.** What was delivered, what was not, the tests that actually ran, and the state of eight quality gates.

From Level 2 up it keeps its plan, progress and test report in `.engineering/<task>/` inside your project (or your project's own plans folder if it has one).

### What it will not do without being asked

Commit, push, open pull requests, deploy, touch production or real customer data, or print secrets. Your own `CLAUDE.md` and project rules override the skill wherever they differ.

### Good to know

- A run spawns several subagents and uses more tokens than a normal request. A medium feature on a small project used about one US dollar of API usage in testing.
- It has been tested end to end on medium (Level 2) tasks. The Level 3 and 4 paths follow the same rules but have had less testing.
- It works with whatever agents you have. The official `feature-dev` and `pr-review-toolkit` plugins add specialist explorer, architect and reviewer agents that it will pick up if installed.

### Files

```
skills/autonomous-engineering/
├── SKILL.md                 the workflow: sizing, lifecycle, gates, boundaries
├── references/              read by Claude at the step that needs them
│   ├── agent-roles.md
│   ├── planning-methodology.md
│   ├── delegation-and-orchestration.md
│   ├── quality-gates.md
│   ├── security-review.md
│   └── testing-methodology.md
└── templates/               copied into the project's workspace as needed
    ├── task-plan.md
    ├── requirements.md
    ├── architecture.md
    ├── decisions.md
    ├── progress.md
    ├── test-report.md
    └── delivery-report.md
```

---

## The two together

`autonomous-engineering` builds a feature and runs a security review of that change. `application-security-hardening` looks at the whole application. A good rhythm: build with the first, and run the second in `assess` mode before a launch, before a penetration test, and after any large change to authentication, tenancy or integrations.

## Adding another skill

Create `skills/<name>/SKILL.md` with `name` and `description` in its frontmatter. The install script and the plugin pick it up automatically. Add a row to the table at the top of this file.

## License

[MIT](LICENSE). Free to use, modify and share.
