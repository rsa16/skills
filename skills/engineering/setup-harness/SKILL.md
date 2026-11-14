---
name: setup-harness
description: Set up a repo's engineering harness: one install command, one check command, CI, hooks, secret scanning, dependency audit, branch protection, and an AGENTS.md operating manual. Run once before feature work.
disable-model-invocation: true
---

# Setup Harness

Establish the commands and automation that make "done" mean the same thing locally and in CI.

This skill changes the repo it is run in. It does not build features, refactor application code, or upgrade dependencies beyond the tools the harness needs.

Run it once per repo, after `/setup-skills` has configured the issue tracker and docs, and before the first `/implement`.

## Track the work

Track the phases with your harness's todo tool; a todo is not evidence.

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

Read the repo before proposing anything. Do not assume a stack, and do not propose a tool the repo already has an equivalent for. When you need the full checklist for an unfamiliar stack, read [references/inventory.md](references/inventory.md).

Report what you found as a short table: area, what exists, and the gap against the contract. Include what is already healthy; this skill fills gaps, it does not rewrite a working harness.

Stop and ask if a dependency manifest declares external dependencies but its lockfile or package manager cannot be determined, if package managers conflict, if the CI provider is unclear, if a required tool cannot be installed, or if uncommitted changes overlap the files you would edit. When the repo declares no external dependencies, including when there is no dependency manifest or lockfile at all, record "no external dependencies", skip the dependency audit, and continue with the language-native setup and checks.

### 2. Propose and confirm

Present **one** proposal. It includes:

1. **The install command**, exactly as it will be written, including frozen-lockfile or CI mode.
2. **The check command**, exactly as it will be written, and the scripts it aggregates.
3. **The CI matrix**: provider, OS values, runtime versions, and triggering events. Derive versions from the repo's stated support policy, not the newest release; default to one OS and the current supported runtime when none is declared.
4. **The hook split**: what pre-commit runs, what moves to pre-push or CI, and the expected duration of the pre-commit hook.
5. **The `AGENTS.md` draft**, and which file it goes in.
6. **The `docs/agents/verification.md` outline.**
7. **Secret scanning and dependency audit**: tool, trigger, failure threshold, and where exceptions are recorded.
8. **Branch protection changes** you recommend, including the exact required status check names.
9. **Files to create or change, and any new development dependency.** Name each dependency and why an existing tool cannot do the job.

Wait for explicit confirmation before writing. If the user changes a material part of the proposal, restate the final version and confirm again.

### 3. Build

Work surface by surface. Before writing a surface's command or workflow, read its section in [references/harness-surfaces.md](references/harness-surfaces.md).

**Hooks.** Call the Skill tool with `setup-pre-commit` to set up or change the pre-commit and pre-push hooks. It owns the staged-file mechanics and the timing budget; record the measured hook time. Document the bypass command and note that CI still enforces the check. Keep secret scanning and dependency audit out of the commit path: they are CI surfaces.

#### Branch protection

Read the current protection first, for example with `gh api repos/{owner}/{repo}/branches/{default}/protection`. Then show the user the exact change and recommend requiring a pull request, the CI check names from the proposal, an up-to-date branch before merge, blocked force pushes and deletions, and conversation resolution. Never change remote settings, rulesets, or required checks without explicit approval, and never claim protection is active without reading it back. If the account lacks admin rights, write the settings into the report for a maintainer to apply.

### 4. Verify

Run the harness. Do not report success from inspection alone.

1. **Fresh clone**: clone the repo to a temporary directory and run the install command there, then the check command. This is the actual completion test. If install needs credentials, private registries, or a large download, run it in the current tree and state exactly what the fresh clone could not prove.
2. **Full check**: run the check command in the working tree and record the exit code and summary.
3. **Hooks**: run the verification from `setup-pre-commit` on a scratch staged file. Confirm the hook touched only that file and never staged work you did not choose. Remove the scratch file and unstage it afterward.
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
