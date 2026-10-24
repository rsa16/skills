---
name: setup-harness
description: Set up a repo's engineering harness: reproducible setup, one check command, CI, fast hooks, secret scanning, dependency audit, branch protection guidance, and an AGENTS.md operating manual. Run once before feature work.
disable-model-invocation: true
---

# Setup Harness

Establish the engineering harness before feature work: the commands and automation that make "done" mean the same thing on a laptop and in CI.

This skill changes the repo it is run in. It does not build product features, refactor application code, or upgrade dependencies beyond the tools the harness needs.

Run it once per repo, after `/setup-skills` has configured the issue tracker and docs, and before the first `/implement`.

## Track the work

Open a todo list before exploring, using the harness's todo tool (OpenCode: `todowrite`; Claude Code: `TodoWrite`; Codex: `update_plan`): one item per process step, and one per harness surface in the contract table. Keep exactly one item `in_progress`, and mark a surface `completed` only when its command exists and has been run, not when it is proposed. Add surfaces the repo turns out to need and mark ones that do not apply `cancelled` with the reason.

The list is a session aid: the working commands and the written docs are the deliverable, and a `completed` item is not a check that passed.

## The contract

The finished harness provides these surfaces:

| Surface | Requirement | Runs |
| --- | --- | --- |
| Install | One command bootstraps a fresh clone | Local and CI |
| Check | One command runs format check, lint, typecheck, and the full test suite | Local and CI |
| Pre-commit | Fast format, lint, and typecheck on staged files only | Local |
| Pre-push | Optional full check, when the stack supports a pre-push hook | Local |
| CI | Same install and check commands, on the agreed matrix | CI |
| Secret scanning | Full diff or history scan | CI, optionally pre-commit |
| Dependency audit | Known vulnerabilities at high and critical severity | CI, plus a schedule |
| Docs | Compact `AGENTS.md` and `docs/agents/verification.md` | Repo |

Two rules govern every choice:

- **One command per surface.** A human or agent must be able to copy one line. `make setup`, `npm run check`, and `uv run check` are commands; a paragraph of steps is not.
- **The same command runs locally and in CI.** CI calls the repo's scripts, not a second copy of their logic. A check that exists only in a workflow file will drift.

## Process

### 1. Explore

Read the repo before proposing anything. Do not assume a stack, and do not propose a tool the repo already has an equivalent for.

Inventory:

- **Language and runtime**: source file extensions, `go.mod`, `Cargo.toml`, `pyproject.toml`, `package.json`, `Gemfile`, `pom.xml`, and any version pin such as `.nvmrc`, `.tool-versions`, `.python-version`, `rust-toolchain.toml`, or `global.json`.
- **Package manager and lockfile**: `package-lock.json`, `pnpm-lock.yaml`, `yarn.lock`, or `bun.lockb`; `uv.lock`, `poetry.lock`, `Pipfile.lock`, or pinned requirements; `go.sum`, `Cargo.lock`, `Gemfile.lock`. Record which one is authoritative and whether more than one is present.
- **Existing scripts and task runners**: `package.json` scripts, `Makefile`, `justfile`, `Taskfile`, `tox.ini`, `noxfile.py`, `gradlew`, and any `bin/` or `scripts/` entry points. These are the raw material for the one-command surfaces.
- **Existing checks**: formatter, linter, typechecker, and test runner, with their config files. Note the command that runs a single test file, not only the whole suite.
- **CI**: every workflow under `.github/workflows/`, plus `.gitlab-ci.yml`, `circle.yml`, `azure-pipelines.yml`, or another provider. Record triggers, runtime versions, OS, cache use, and what actually runs.
- **Hooks**: `.husky/`, `.pre-commit-config.yaml`, `lefthook.yml`, `simple-git-hooks`, `core.hooksPath`, and any non-sample files under `.git/hooks/`.
- **Security**: existing secret scanning, dependency audit, dependency update automation, and whether the CI provider offers native scanning.
- **Docs and conventions**: `README.md`, `CONTRIBUTING.md`, `AGENTS.md`, `CLAUDE.md`, `docs/agents/`, and any recorded build or release steps.
- **Repo shape**: default branch, remotes, monorepo signals (workspaces, multiple lockfiles, `packages/*`), supported OS matrix, and whether the current checkout has unrelated uncommitted changes.

Report what you found as a short table: area, what exists, and the gap against the contract. Include what is already healthy; this skill fills gaps, it does not rewrite a working harness.

Stop and ask if a dependency manifest declares external dependencies but its lockfile or package manager cannot be determined, if package managers conflict, if the CI provider is unclear, if a required tool cannot be installed, or if uncommitted changes overlap the files you would edit. When the repo declares no external dependencies, including when there is no dependency manifest or lockfile at all, record "no external dependencies", skip the dependency audit, and continue with the language-native setup and checks.

### 2. Propose and confirm

Present **one** proposal. It includes:

1. **The install command**, exactly as it will be written, including frozen-lockfile or CI mode.
2. **The check command**, exactly as it will be written, and the scripts it aggregates.
3. **The CI matrix**: provider, OS values, runtime versions, and which events trigger it. Derive versions from the repo's stated support policy, not from the newest release. Default to one OS and the current supported runtime when the repo declares no matrix.
4. **The hook split**: what pre-commit runs, what moves to pre-push or CI, and the expected duration of the pre-commit hook.
5. **The `AGENTS.md` draft**, and which file it goes in.
6. **The `docs/agents/verification.md` outline.**
7. **Secret scanning and dependency audit**: tool, trigger, failure threshold, and where exceptions are recorded.
8. **Branch protection changes** you recommend, including the exact required status check names.
9. **Files to create or change, and any new development dependency.** Name each dependency and why an existing tool cannot do the job.

Wait for explicit confirmation before writing. If the user changes a material part of the proposal, restate the final version and confirm again.

### 3. Build

#### Reproducible setup

- Pin the runtime version in the ecosystem's standard file, unless the repo already pins it.
- Commit the lockfile and make the install command use the frozen or immutable mode so a drifted lockfile fails instead of silently updating.
- Document system prerequisites that the package manager cannot install.
- If the repo has several packages, expose one install command at the root that installs all of them.

#### Format, lint, typecheck, test

- Reuse the existing tools and configs. Add a formatter only when none exists.
- Expose separate scripts for `format`, `format:check`, `lint`, `typecheck`, and `test`, then one aggregate `check` that runs all of them. Name the aggregate consistently across ecosystems, or use `make check` when a Makefile is the repo's existing task runner.
- The aggregate check runs the full test suite, not a subset. Focused test commands stay available for the inner loop.
- If adopting a formatter would reformat unrelated code, say so in the proposal and get approval for either a separate formatting commit or a check scoped to changed files. Never bury a repo-wide reformat inside harness work.

#### CI

- Extend the existing workflow rather than adding a competing one. If none exists, add one workflow whose job names are stable, because branch protection will reference them.
- Trigger on pushes to the default branch and on pull requests.
- Each matrix cell runs the install command, then the check command. Do not duplicate the steps' logic in YAML.
- Cache the package manager's download cache, not build outputs that can hide a missing install step.
- Set least-privilege `permissions`, a concurrency group that cancels superseded runs, and a timeout.
- Use the same OS and runtime versions the proposal named. Do not add a matrix cell for an OS the repo does not support.

#### Hooks

- Use the hook manager already in the repo. If there is none, choose the lightest option the ecosystem supports, such as Husky with lint-staged, `pre-commit`, lefthook, or a tracked `.githooks/` directory plus `core.hooksPath`.
- Pre-commit runs format and lint on **staged files only**, plus a fast typecheck when it finishes in a few seconds. It never runs the full test suite.
- Pre-push may run the full check when the hook manager supports it. Otherwise the full suite belongs to CI.
- A hook must never `git add`, stage unrelated files, or rewrite files outside the staged set.
- Time the hook on a typical change. If it exceeds a few seconds, move the slow work to pre-push or CI rather than training people to bypass it.
- Document the bypass command and make clear that CI still enforces the check.

#### Secret scanning

- Prefer the CI provider's native secret scanning when it is available and enabled. Otherwise add a scanner such as gitleaks as a CI job.
- Scan the full history on a schedule or on the default branch, and scan the pull request diff on every pull request.
- Record false positives in a reviewed baseline file with a reason. Never add a blanket ignore pattern.
- A real secret is an incident, not a lint error: stop, tell the user to rotate it, and leave history rewriting to a human.

#### Dependency audit

- Use the ecosystem's native auditor: `npm audit`, `pnpm audit`, `pip-audit`, `govulncheck`, `cargo audit`, `bundler-audit`, or `composer audit`.
- Run it in CI and on a weekly schedule. Fail on high and critical findings; report lower severities without blocking.
- Record accepted advisories with an owner, a reason, and a review date. Do not auto-fix or upgrade majors as part of harness setup.
- If the advisory database is unreachable in CI, fail or report loudly rather than passing silently.

#### Branch protection

- Recommend: require a pull request, require the CI check names from the proposal, require the branch to be up to date before merge, block force pushes and deletions, and require conversation resolution.
- Read the current protection first, for example with `gh api repos/{owner}/{repo}/branches/{default}/protection`. Then show the user the exact change.
- Never change remote settings, rulesets, or required checks without explicit approval, and never claim protection is active without reading it back.
- If the account lacks admin rights, write the settings into the report for a maintainer to apply.

#### Compose the AGENTS.md

- Edit the file the repo already uses. If `CLAUDE.md` exists, edit it; otherwise use `AGENTS.md`. Never create both. If neither exists, ask which one to create.
- Preserve an existing `## Agent skills` block from `/setup-skills` and add the harness sections around it.
- Keep it compact enough to read in under a minute, and point at deeper docs instead of copying them:
  - what the project is
  - the install command
  - the check command and focused commands
  - where the main code and tests live
  - conventions and generated files
  - what not to touch, including unrelated work in progress
  - a pointer to `docs/agents/verification.md`
- Call the Skill tool with "writing-for-agents" if the draft needs help with structure or pointer style.

#### Write docs/agents/verification.md

Record how to verify this repo:

- prerequisites and pinned versions
- the install command
- the check command and what it covers
- focused commands for one package or one test file
- the CI workflow name, triggers, and matrix
- hooks and how to bypass them
- secret scan and audit commands
- what green means, including checks that are advisory
- known flaky tests and known unverified areas

Keep this document about how to verify, not a stale log of a past run. Results from this setup belong in the final report.

### 4. Verify

Run the harness. Do not report success from inspection alone.

1. **Fresh clone**: clone the repo to a temporary directory and run the install command there, then the check command. This is the actual completion test. If install needs credentials, private registries, or a large download, run it in the current tree and state exactly what the fresh clone could not prove.
2. **Full check**: run the check command in the working tree and record the exit code and summary.
3. **Hooks**: stage a deliberately unformatted temporary file and run the hook. With an auto-fixing formatter, confirm it fixes only that staged file, stages nothing new, and finishes fast. Without one, confirm the hook reports the problem as a pure check without modifying the file or staging anything. In both cases the hook must never stage work the user did not choose. Remove the temporary file and unstage it afterward.
4. **Secret scan and audit**: run both commands and record the result, including any baseline. Skip the audit only when there are no external dependencies, and record that.
5. **CI config**: validate the workflow syntax with the provider's checker or `actionlint` when available. A YAML parse is the minimum.
6. **CI result**: push a branch or open a pull request only with approval. Completion requires observing CI run the same commands green. If you cannot push, say CI was not observed and list it as unverified.

If a check is red, fix the harness and rerun. Never weaken or delete a check to get green.

### 5. Report

State:

- branch and files changed
- the install and check commands, with observed results
- the fresh-clone result
- the hook timing and what it touched
- secret scan and audit results
- CI status and link, or why it was not observed
- branch protection state, read back
- anything still unverified, with the reason

The harness is complete only when a fresh clone installs with one command, verifies with one command, and CI runs those same commands green.

## Guardrails

- Do not implement features or refactor application code. Stay inside the harness.
- Do not add a dependency without explicit approval.
- Do not delete existing CI, tests, or hooks without replacing their coverage.
- Do not push, open a pull request, or change remote settings without approval.
- Do not bypass a failing check to finish the setup.
- Do not report a check as passing unless you ran it and saw the result.
