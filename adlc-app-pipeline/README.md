**English** | [Русский](README.ru.md)

# Blueprint: adlc-app-pipeline

A reusable pipeline for producing applications together with coding agents: requirement, specification change, acceptance scenarios, agent prompt, scrub, pull request, acceptance and retrospective. The pipeline lives in one repository, every new project starts from it, every living project takes its updates as a pull request, and every problem found on the way is turned into the strongest safeguard that is possible. The document answers these questions: which layers the pipeline has, how each layer reaches the projects, which rule decides where a lesson goes, how to adopt the pipeline in a new and in an existing project, and what to check before relying on it. This blueprint fixes the scope, the composition by stage, the flow, the rights, the check matrix, the known issues, the alternatives and the open questions.

**Status:** draft blueprint. Created 2026-12-05. The normative text is this English one; [README.ru.md](README.ru.md) is a translation. The company mess.systems is fictional, so names below are examples under the `mess.systems` domain. The reference implementation is a real repository, [mess-systems/app-factory](https://github.com/mess-systems/app-factory), tag `v0.1.0`; the lessons in it come from one batch of work on the [linked-workspace](https://github.com/mess-systems/linked-workspace) project. Versions and dates were taken from the GitHub API and the official documentation on 2026-12-05 and should be rechecked before adoption. Rings of new components are proposals until the radar cards are merged.

**Capability codes.** The pipeline uses the code `delivery` of the domain `adlc` (delivery processes in which agents, scripts and people work), and for the skills and templates that agents read the code `skills`. CI is the code `ci` of the domain `sdlc`. No separate code is introduced. The folder name is built from the capability (`adlc-app-pipeline`); the repository name `app-factory` is the name of a product.

**Plane.** `eng`, the default plane of the domain `adlc`.

**Related blueprints.** Checks of agents in CI: [`adlc-agent-evals`](https://github.com/mess-systems/blueprints/blob/main/adlc-agent-evals/README.ru.md). Self-hosted runners that run the CI jobs: [`sdlc-ci-runners`](https://github.com/mess-systems/blueprints/blob/main/sdlc-ci-runners/README.ru.md).

## 1. Scope

| In scope | Out of scope |
|---|---|
| The flow from a requirement to a retrospective and the artifact of each step | Features of any application: they stay in the application repositories |
| Three layers of delivery to projects: skeleton, reusable workflow, checks package | Deployment of the projects that the pipeline produces: see [`sdlc-ci-runners`](https://github.com/mess-systems/blueprints/blob/main/sdlc-ci-runners/README.ru.md) |
| The lessons log and the rule that promotes a lesson to a safeguard | Evaluation of the quality of agent answers: see [`adlc-agent-evals`](https://github.com/mess-systems/blueprints/blob/main/adlc-agent-evals/README.ru.md) |
| Updating living projects from the pipeline | Project-specific checks (for example brand token sync): they stay in the project |
| Adoption in a new and in an existing project | Choice of a coding agent product: the pipeline is written for any agent that reads `AGENTS.md` |

## 2. Composition

The skeleton is a golden path in the sense of the [Spotify description](https://engineering.atspotify.com/2020/08/how-we-use-golden-paths-to-solve-fragmentation-in-our-software-ecosystem/): an opinionated and supported way to build something. Here it is delivered as files that a project receives and updates through Git tags.

| Part | Role | Product | Radar |
|---|---|---|---|
| Project skeleton and updates | Creates a project, brings later template changes to it | Copier | [Trial (proposed)](https://github.com/mess-systems/tech-radar/blob/main/technologies/copier.md) |
| Dependency and template updates | Opens pull requests when a new template tag or package version exists | Renovate (self-hosted CLI) | [Trial (proposed)](https://github.com/mess-systems/tech-radar/blob/main/technologies/renovate.md) |
| Specification workflow | A change as a folder with proposal, design, tasks and a spec with WHEN and THEN scenarios | OpenSpec | [Trial (proposed)](https://github.com/mess-systems/tech-radar/blob/main/technologies/openspec.md) |
| Instructions for agents | One file that every agent reads first | AGENTS.md | [Trial (proposed)](https://github.com/mess-systems/tech-radar/blob/main/technologies/agents-md.md) |
| Procedures for agents | Skills with a `SKILL.md` that an agent loads when the task fits | Agent Skills | [Trial (proposed)](https://github.com/mess-systems/tech-radar/blob/main/technologies/agent-skills.md) |
| Secret scan | Stops a secret before it reaches the default branch | gitleaks | [Trial (proposed)](https://github.com/mess-systems/tech-radar/blob/main/technologies/gitleaks.md) |
| CI | Runs the reusable workflow | GitHub Actions | no card yet, see [14](#14-open-questions) |
| Runtime of the starter project and of the checks | Scripts, tests, lint | Bun, TypeScript, ESLint | no cards yet, see [14](#14-open-questions) |

Licences on the critical path, from the repositories on 2026-12-05: Copier MIT, OpenSpec MIT, gitleaks MIT, AGENTS.md repository MIT, Agent Skills Apache-2.0, Renovate AGPL-3.0.

Versions checked on 2026-12-05: Copier 9.19.1, Renovate 45.15.3, OpenSpec 2.3.0, gitleaks 8.30.1. The reference implementation pins Bun 1.4.4 and TypeScript `~6.0.0` ([11](#11-known-issues)).

### 2.1 Goal and tasks by part

| Part | Goal | Tasks | Done when |
|---|---|---|---|
| Skeleton (Copier template) | A new project starts with the whole pipeline in one command | AGENTS.md, skills, OpenSpec skeleton and templates, requirement template, agent prompt template, pull request template, CODEOWNERS, release draft workflow, Renovate config | `copier copy` produces a project in which `bun run check:all` passes |
| Reusable workflow | One CI definition for all projects | Secret scan, pipeline checks, install from a frozen lockfile, lint, build, test, optional end-to-end tests with a full log | A project calls it with a short file pinned to a tag and the run is green |
| Checks package | Turn a lesson into a check that fails the build | Forbidden content, lockfile, acceptance scenarios, plan, thresholds, skills, agent report, release notes, logged runs, lint rules | Each check has a unit test, and a fixture in the rendered project proves it |
| Lessons log | Memory of the pipeline | One entry per lesson with origin, action item, level, place of promotion and proof | The log validator passes and prints the burndown of open lessons |
| Updates | Living projects take improvements as a diff | `copier update`, Renovate pull requests, a weekly warning when a project is behind | A pull request with the new tag opens and the checks pass |

### 2.2 Composition by stage

| Role | Simple | Medium | Target |
|---|---|---|---|
| Home of the pipeline | One repository holds the skeleton, the reusable workflow, the checks, the skills and the log (the reference implementation today) | Separate repositories: skeleton, checks package, skills, shared Renovate preset, each with its own version | The same, plus a list of projects with the pipeline version each one runs |
| Checks | Copied into each project by the template; a fix reaches projects with `copier update` | A versioned package that Renovate updates | The same |
| Updates | The maintainer runs `copier update`; a workflow warns every Monday when a project is behind | Self-hosted Renovate opens pull requests for template tags, package versions and the workflow tag | Renovate plus a scheduled review of open lessons |
| Review of guard files | The maintainer reviews every change to checks, workflows, thresholds and the log | CODEOWNERS with required review from code owners on guard files | The same, with a second reviewer for the checks package |
| Lessons | Added by pull request at the end of each batch | The same, with a monthly look at the burndown | Obsolete lessons are closed with a reason; promotion to a safeguard is tracked per lesson |

**When to move to the medium stage.** Proposed conditions, our choice: three or more living projects take updates, or the checks need a release cycle that differs from the skeleton, or a second maintainer joins.

**When to move to the target stage.** Proposed conditions, our choice: more projects than one person can follow by hand, or an audit asks which pipeline version each project ran at a given date.

## 3. Path of a change

The flow of one batch of work. Every step has an artifact and an owner.

```mermaid
flowchart LR
  R[Requirement] --> C[OpenSpec change: proposal, design, tasks, spec]
  C --> A[Acceptance scenarios AC-n with WHEN and THEN]
  A --> P[Approval pull request: status approved]
  P --> N[Plan of ready changes]
  N --> X[Prompt for the coding agent]
  X --> B[Branch off fresh main: work and agent report]
  B --> S[Scrub: all checks]
  S --> PR[Pull request from the template, one label]
  PR --> V[Acceptance: run the scenarios, merge]
  V --> Rel[Release: milestone, tag, notes by requirement]
  Rel --> T[Retrospective]
  T -->|lesson| L[(Lessons log)]
  L -->|strongest safeguard| G[Check, skill or template rule, AGENTS.md line]
  G -->|copier update| P2[All projects]
```

| Step | Artifact | Who |
|---|---|---|
| 1. Requirement | A file with an id such as `APP-FR-EDT-001` | The maintainer or an agent proposes, the maintainer approves |
| 2. OpenSpec change | A folder `openspec/changes/<name>/` with `proposal.md`, `design.md`, `tasks.md` and a spec | An agent drafts it with status `proposed` |
| 3. Acceptance scenarios | `#### Scenario: AC-n title` with WHEN and THEN in the spec, written before the code | Validated by the acceptance check |
| 4. Approval | A pull request that changes only the status line to `approved` | The maintainer |
| 5. Plan | A generated list of changes that are ready or blocked, never edited by hand | Generated |
| 6. Prompt | A short prompt: take the issue and follow `AGENTS.md` | The maintainer |
| 7. Work | A branch off fresh main, one commit per task, an agent report with a table per scenario | The coding agent; it does not push unless the task says so |
| 8. Scrub | All checks, then a read of the findings | The maintainer or the agent, findings shown to the maintainer |
| 9. Pull request | A body from the template and one type label | The owner of the pushed branch |
| 10. Acceptance | Run the scenarios and merge; merging is the acceptance | The maintainer |
| 11. Release | A milestone, a tag created by a person, notes grouped by requirement | The maintainer |
| 12. Retrospective | Lessons promoted to the strongest safeguard | The maintainer with the agent |

### 3.1 The rule for lessons

A lesson goes to the strongest safeguard that is possible, in this order:

| Level | Safeguard | Example |
|---|---|---|
| 1 | An automated check that fails the build or the commit range | A rule in the checks package, a lint rule, a CI step |
| 2 | A rule in a skill or a template field that cannot be skipped | A section of a skill, a line of the prompt template |
| 3 | One short line in the `AGENTS.md` template | Needed in nearly every task |
| none | A note | A one-off event; the entry says why |

A lesson at level 2 or 3 states why it is not higher. A lesson without an action item (a verb, a narrow scope, a done criterion, a priority, an owner) stays a draft. The ladder is our own construction on top of the practice of blameless postmortems with action items and a burndown ([Sources](#sources)); the sources fix no review interval, and the reference implementation uses 30 days as its own choice. An open lesson that nobody will do is closed as obsolete with a reason.

Examples from the first batch, phrased generically:

| Lesson | Safeguard | Level |
|---|---|---|
| A setup function read a variable before it was initialised | The lint rule `no-use-before-define` with `variables: true`, run in CI | 1 |
| An agent could move a metric threshold until a red run turned green | A check on the commit range: a marked threshold changes only in a separate commit, with evidence, and a weakening needs a stated reason; CODEOWNERS on threshold files | 1 |
| Non-English text in test fixtures of an English-only repository | A forbidden-content rule for other scripts outside localisation paths | 1 |
| A private network range in unit tests | The same check; the hint names the documentation ranges of RFC 5737 | 1 |
| A lockfile rewritten with the URLs of a package mirror | A lockfile check: only the public registry host, matching tarball paths, integrity present | 1 |
| A long test run piped into `tail` hid the output | A wrapper that saves the full log; a rule against such pipes in committed automation, repeated in the skill and the prompt template | 1 |
| Quirks of a headless browser at a device pixel ratio other than 1 | A skill with a reference test harness: the environment facts, the formula for the backing size, how to set the ratio | 2 |
| The agent's own todo list stayed stale during a run | A section in the skill and the prompt template, plus a form check of the final report | 2 |

## 4. Names

The public repository is `mess-systems/app-factory`. In the internal Git organisation form of the [naming standard](https://github.com/mess-systems/naming-standard/blob/main/01-naming-conventions.md) (`<plane>/<domain>-<product>`) the same repository would be `eng/adlc-app-factory`. Which form to use is an open question ([14](#14-open-questions)).

| Object | Name | Rule |
|---|---|---|
| Change folder | `<prefix>-chg-NNN-<short-name>` | Own rule of the pipeline; the prefix is a project answer in `copier.yml` |
| Requirement id | `<PREFIX>-FR-AREA-NNN` | Own rule of the pipeline; the prefix is a project answer |
| Pipeline version | Git tag `vX.Y.Z` | Copier reads Git tags and compares them as PEP 440 versions |
| Lesson id | `L-NNN` | Own rule of the lessons log |

## 5. Authentication and credentials

### 5.1 Requirements

1. The reusable workflow runs with `permissions: contents: read` and needs no secret of its own.
2. An agent never reads, prints or stores a secret value. If a task needs one, the agent asks the maintainer.
3. A project installs dependencies only from the public registry, and the lockfile check fails on any other host.
4. A project that calls a reusable workflow from a private repository needs the Actions setting that allows access from other repositories of the organisation. A public repository needs no such setting.

### 5.2 People and agents

Not applicable: the pipeline adds no authentication of its own. The pipeline sets up no separate identity for agents. What an agent may do is limited by rules and checks ([6](#6-permissions)).

### 5.3 What is not placed in the repository

Private values stay out of tracked files: hostnames, addresses, machine paths, secret locations, names of employers or other organisations, personal data. They live in `AGENTS.local.md`, which is gitignored and read by the agent at the start of a task. A template for it ships with the skeleton, with placeholders only. The forbidden-content check and the secret scan enforce the rule.

## 6. Permissions

| Layer | Answers the question | Where | Example |
|---|---|---|---|
| Agent rules | What an agent may do | `AGENTS.md`, skills | Never raise a requirement status above `proposed`; never edit the generated plan; no new dependency outside the `add-dependency` skill |
| Checks | What cannot reach the default branch | Checks package, reusable workflow | A threshold weakened without evidence fails the build |
| Guard files | Who must review changes to the pipeline itself | CODEOWNERS, required review from code owners | Checks, workflows, thresholds and the lessons log need the maintainer |
| Approval | Who moves a change to `approved` | A separate pull request that changes only the status line | An agent drafts a change as `proposed` and stops |
| Acceptance | Who accepts the result | Merge by a person | Merging is the acceptance |

## 7. Network

The pipeline needs outgoing access to the Git host, the public package registry and the hosts of the CI service. Nothing listens. A machine may default to a package mirror; the install command in the `add-dependency` skill sets the public registry explicitly, and the lockfile check keeps mirror URLs out of the repository. The network itself is described in [`net-mesh`](https://github.com/mess-systems/blueprints/tree/main/net-mesh).

## 8. TLS and encryption

Not applicable: the pipeline adds no encryption requirements of its own. Its downloads (packages, the gitleaks release, the template) use HTTPS.

## 9. Audit

| Log | What is visible | Where it is kept |
|---|---|---|
| Git history and pull requests | Every change, its review and its approval | The Git host |
| Agent report | One table per acceptance scenario with a status and a reason, limitations, open questions | `AGENT-REPORT-<change>.md` in the pull request |
| Run logs | The full output of long test runs | `.pipeline-logs/`, uploaded by CI as an artifact |
| Lessons log | Origin, action, level and proof of each lesson, plus the burndown | `LESSONS.md` of the pipeline repository |
| Update pull requests | Which project took which pipeline version and when | The project's pull requests from Renovate or `copier update` |

## 10. Deployment

The pipeline is described as code and goes through review like any other repository. Readiness looks like the rows of matrix 10.2 with the status "passed".

### 10.1 Order of changes

| # | Step | Where | Rollback |
|---|---|---|---|
| 1 | Create the pipeline repository from the skeleton, checks and workflow; tag `v0.1.0` | Pipeline repository | Delete the tag and the repository |
| 2 | Start a new project with `copier copy` and run `bun run check:all` | New project | Delete the project |
| 3 | Adopt in a living project on a branch with `copier copy --overwrite`, review the diff, fix the first findings | Living project, one pull request | Close the pull request |
| 4 | Turn on required review from code owners and create the labels listed in the generated pipeline page | Project settings | Switch the setting off |
| 5 | Start self-hosted Renovate with the shared preset | Renovate host | Stop Renovate; projects keep their pinned tags |
| 6 | Split the repository into skeleton, checks package, skills and preset | Pipeline repositories | Keep the single repository; tags stay valid |

### 10.2 Check matrix

The reference implementation runs these checks against a project generated from the template. Result of the run on 2026-12-05: 25 checks passed, plus the unit tests of the checks package (51) and of the log validator (6).

| Source | Target | Action | Expected | Evidence |
|---|---|---|---|---|
| Template | Generated project | `copier copy`, then the starter project's `verify` | Typecheck, lint and tests pass | `scripts/test-template.sh`, case "the starter project passes bun run verify (typecheck, lint, test)" |
| Lint | Use before declaration | Lint a fixture shaped like the real bug | The `no-use-before-define` rule fails it; the corrected order passes | Cases "L-001 use before define is flagged by lint" and "L-001 the corrected order passes lint" |
| Forbidden content | Non-English text | Cyrillic in a source file, then the same text under an i18n path | Flagged, then allowed | Cases "L-004 Cyrillic in a fixture is flagged" and "L-004 the same text under an i18n path passes" |
| Forbidden content | Private addresses | A private range, then a documentation range | Flagged, then allowed | Cases "L-009 a private address is flagged" and "L-009 a documentation address passes" |
| Threshold check | Commit range | Lower a threshold without evidence; then an isolated change with an evidence trailer | Fails, then passes | Cases "L-003 lowering a threshold without evidence is flagged" and "L-003 an isolated, evidenced change passes" |
| Lockfile check | `bun.lock` | A foreign host, then a public-registry install | Fails, then passes | Cases "L-008 a lockfile with a foreign host is flagged" and "lockfile check passes after a public-registry install" |
| Logged run | Long test run | Run through the wrapper | The whole log is kept | Case "L-006 the logged wrapper keeps the whole log" |
| Report check | Agent report | A complete report, then one with an invalid item status | Passes, then fails | Cases "L-005 a complete report passes" and "L-005 a report with an invalid item status is flagged" |
| Plan | Generated plan | Add a change, then regenerate | Stale, then current | Cases "plan is stale after adding a change" and "plan is current after plan:next" |
| Acceptance check | Spec | A scenario without a stable id | Fails | Case "acceptance check fails without a stable id" |
| Update | Generated project | Change the template, edit the project locally, `copier update` | The change arrives, the local edit stays | Case "copier update brings the change and keeps local edits" |
| Update | Version | `copier check-update` | Reports up to date | Case "copier check-update reports up to date" |
| Adoption | Copy of a living project | `copier copy --overwrite` over it | An ordinary diff to review | Tried on 2026-12-05 on a scratch copy of linked-workspace; not repeated in CI |
| Renovate | Update pull request | Run Renovate against a project with `.copier-answers.yml` | A pull request with the new tag | Not run yet |

### 10.3 Measurements and drills

No timing was measured. The facts found by running the template, not taken from a document, are in [11](#11-known-issues). The adoption in a living project through a pull request has not happened yet.

## 11. Known issues

**Bun and the lockfile.** Bun 1.4.4 writes an empty tarball URL into `bun.lock` for packages from the default registry. The lockfile check therefore accepts an empty URL and rejects every other host. Whether this affects a given project is checked when the pipeline is adopted there.

**typescript-eslint and TypeScript 7.** typescript-eslint 8.74.0 declares `typescript >=4.8.4 <6.1.0` and stops with an error under TypeScript 7.0, which is the `latest` tag today. The starter install pins `typescript@~6.0.0`. Recheck when typescript-eslint supports 7.

**Copier in a Bun ecosystem.** Copier is a Python tool. It is needed to create and update projects, not to build them.

**Heavily edited generated files.** A project that edits generated files gets conflicts at update time. Conflicts are written as inline markers, and the forbidden-content check fails on leftover markers and `.rej` files, so an unresolved conflict cannot reach the default branch. Files that belong to the project are created once and never overwritten.

**The checks live inside the skeleton.** In the first iteration the checks package is copied into each project, so a fix reaches a project through `copier update` and not through a package version. The medium stage fixes this ([2.2](#22-composition-by-stage)).

**Supply chain of the reusable workflow.** The workflow downloads the gitleaks release without checking a checksum, and actions are pinned by tag. Not solved: pin by commit SHA and verify the checksum.

**Renovate is not running yet.** The Renovate preset and the `copier` manager settings are written from the official documentation and have not been run. Where to run self-hosted Renovate is an open question.

**Review interval.** The 30-day interval for open lessons is our choice. The sources on postmortem action items fix no number.

**Verdict of a threshold check.** The check can tell that a threshold changed without evidence. It cannot tell whether the new value is right; that stays with the reviewer.

## 12. Alternatives considered

| Option | Radar | Why not now |
|---|---|---|
| GitHub template repository | None | Branches made from a template have unrelated histories, so later template changes cannot be merged |
| cruft (Cookiecutter with update and check commands) | None | Fits existing Cookiecutter templates; a new template gains little from the extra engine |
| Backstage Software Templates | [Trial](https://github.com/mess-systems/tech-radar/blob/main/technologies/backstage.md) | They create components; the documentation page describes no update flow, and the request to propagate template updates to existing projects was closed as not planned (issue 31361). A running Backstage is heavy for this use |
| git subtree of a skills repository | None | Heavy vendoring with manual pulls; a skeleton needs updates that show a diff |
| Copying files by hand | None | No versions and no diff; this is the state the pipeline replaces |

**Decision.** Copier for the skeleton, a reusable workflow for CI, a checks package for the lessons, Renovate to raise the updates. Copier is the only option in the table that both creates a project and brings later template changes to it, with Git tags as versions. Rings are proposed in the radar cards.

## 13. Examples

Files in [examples/](examples/) are only examples: skeletons with conditional values that show the shape of a setting. They are not the configuration of a running system.

| File | What it shows |
|---|---|
| [ci.example.yml](examples/ci.example.yml) | The thin CI caller of a project: one `uses` line pinned to a tag |
| [renovate.example.json](examples/renovate.example.json) | The Renovate file of a project: one `extends` line that points to the shared preset |
| [renovate-preset.example.json](examples/renovate-preset.example.json) | The shared preset with the rule for the `copier` manager |
| [lesson-entry.example.md](examples/lesson-entry.example.md) | One lessons log entry with origin, action item, level and proof |

The complete working set is in the repository [mess-systems/app-factory](https://github.com/mess-systems/app-factory).

### 13.1 Adoption

**New project.** Needs git, Copier 9.3 or newer and Bun.

```bash
copier copy gh:mess-systems/app-factory ./my-app
cd my-app
git init && git add -A && git commit -s -m "chore: start from app-factory"
bun add -d eslint typescript@~6.0.0 typescript-eslint @types/bun
bun run check:all
```

Then turn on required review from code owners for the default branch and create the labels listed in the generated pipeline page.

**Existing project.**

1. Work on a branch off fresh main with a clean working tree.
2. Run `copier copy --vcs-ref v0.1.0 --overwrite` with `--skip` for the files the project already has (for example `AGENTS.md`, the CI file, the pull request template) and answer the prefix of its own requirement ids.
3. Read the diff. Expect new files for the checks, the pipeline page, Renovate and CODEOWNERS, changes in skills the project already had, and starter files to delete.
4. Add the generated scripts to the project's `package.json` and import the lint rules.
5. Run the checks. The forbidden-content rules are strict by design, so the first run produces findings. Fix them, or add project patterns and exceptions with a reason in the pull request.
6. Open a pull request. From then on use `copier update`, or let Renovate raise the update.

**Bring a lesson back.** Run the retrospective skill at the end of a batch. A generic lesson becomes a pull request to the pipeline repository: an entry in the log, the safeguard and a failing test first. After a new tag every project takes it with `copier update`.

## 14. Open questions

1. Which form of repository name the internal Git organisation uses for the pipeline: `eng/adlc-app-factory` or another.
2. Radar cards for GitHub Actions, Bun, TypeScript and ESLint, which the starter project uses but which have no cards yet.
3. Rings of the new radar cards: all are proposed as Trial and need confirmation.
4. Where to run self-hosted Renovate, and whether the preset moves to its own repository.
5. When to split the single repository into skeleton, checks package, skills and preset ([2.2](#22-composition-by-stage)).
6. The npm scope and the publishing path of the checks package at the medium stage.
7. How often to review open lessons: 30 days is our choice, to be corrected by practice.
8. Whether a Developer Certificate of Origin sign-off is required in generated projects; the template default is yes.
9. Whether Copier runs inside the CI of the pipeline repository on every pull request, or only at release.

## Sources

Checked on 2026-12-05.

- Blameless postmortems and action items: [Google SRE book, Postmortem Culture](https://sre.google/sre-book/postmortem-culture/); [Postmortem Action Items: Plan the Work and Work the Plan](https://research.google/pubs/postmortem-action-items-plan-the-work-and-work-the-plan/).
- Golden paths: [Spotify Engineering, How We Use Golden Paths to Solve Fragmentation in Our Software Ecosystem](https://engineering.atspotify.com/2020/08/how-we-use-golden-paths-to-solve-fragmentation-in-our-software-ecosystem/); [CNCF Platforms White Paper](https://tag-app-delivery.cncf.io/whitepapers/platforms/).
- Copier: [updating a project](https://copier.readthedocs.io/en/stable/updating/), [configuring a template](https://copier.readthedocs.io/en/stable/configuring/), [FAQ: applying Copier over an existing project](https://copier.readthedocs.io/en/stable/faq/); [repository](https://github.com/copier-org/copier).
- cruft: [documentation](https://cruft.github.io/cruft/).
- GitHub template repositories: [Creating a repository from a template](https://docs.github.com/en/repositories/creating-and-managing-repositories/creating-a-repository-from-a-template).
- Backstage: [Software Templates](https://backstage.io/docs/features/software-templates/); [issue 31361, propagating template updates](https://github.com/backstage/backstage/issues/31361), state read through the GitHub API.
- Renovate: [self-hosting](https://docs.renovatebot.com/getting-started/running/), [shareable presets](https://docs.renovatebot.com/config-presets/), [the Copier manager](https://docs.renovatebot.com/modules/manager/copier/); [repository](https://github.com/renovatebot/renovate).
- GitHub Actions: [reusing workflows](https://docs.github.com/en/actions/using-workflows/reusing-workflows); [about code owners](https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/customizing-your-repository/about-code-owners).
- AGENTS.md: [agents.md](https://agents.md/). Agent Skills: [specification](https://agentskills.io/specification).
- OpenSpec: [quickstart](https://openspec.dev/docs/quickstart); [repository](https://github.com/Fission-AI/OpenSpec).
- gitleaks: [repository](https://github.com/gitleaks/gitleaks).
- ESLint: [no-use-before-define](https://eslint.org/docs/latest/rules/no-use-before-define).
- Documentation address blocks: [RFC 5737](https://www.rfc-editor.org/rfc/rfc5737).
- Developer Certificate of Origin: [developercertificate.org](https://developercertificate.org/).
- Reference implementation: [mess-systems/app-factory](https://github.com/mess-systems/app-factory); reference project: [linked-workspace](https://github.com/mess-systems/linked-workspace).
