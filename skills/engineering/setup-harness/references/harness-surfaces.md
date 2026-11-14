# Harness Surfaces

Read the section for the surface you are building before you write its command or workflow. Hook mechanics are owned by `setup-pre-commit`, not by this file.

## Reproducible setup

- Pin the runtime version in the ecosystem's standard file, unless the repo already pins it.
- Commit the lockfile and make the install command use the frozen or immutable mode so a drifted lockfile fails instead of silently updating.
- Document system prerequisites that the package manager cannot install.
- If the repo has several packages, expose one install command at the root that installs all of them.

## Format, lint, typecheck, test

- Reuse the existing tools and configs. Add a formatter only when none exists.
- Expose separate scripts for `format`, `format:check`, `lint`, `typecheck`, and `test`, then one aggregate `check` that runs all of them. Name the aggregate consistently across ecosystems, or use `make check` when a Makefile is the repo's existing task runner.
- The aggregate check runs the full test suite, not a subset. Focused test commands stay available for the inner loop.
- If adopting a formatter would reformat unrelated code, say so in the proposal and get approval for either a separate formatting commit or a check scoped to changed files. Never bury a repo-wide reformat inside harness work.

## CI

- Extend the existing workflow rather than adding a competing one. If none exists, add one workflow whose job names are stable, because branch protection will reference them.
- Trigger on pushes to the default branch and on pull requests.
- Each matrix cell runs the install command, then the check command. Do not duplicate the steps' logic in YAML.
- Cache the package manager's download cache, not build outputs that can hide a missing install step.
- Set least-privilege `permissions`, a concurrency group that cancels superseded runs, and a timeout.
- Use the same OS and runtime versions the proposal named. Do not add a matrix cell for an OS the repo does not support.

## Secret scanning

- Prefer the CI provider's native secret scanning when it is available and enabled. Otherwise add a scanner such as gitleaks as a CI job.
- Scan the full history on a schedule or on the default branch, and scan the pull request diff on every pull request.
- Record false positives in a reviewed baseline file with a reason. Never add a blanket ignore pattern.
- A real secret is an incident, not a lint error: stop, tell the user to rotate it, and leave history rewriting to a human.

## Dependency audit

- Use the ecosystem's native auditor: `npm audit`, `pnpm audit`, `pip-audit`, `govulncheck`, `cargo audit`, `bundler-audit`, or `composer audit`.
- Run it in CI and on a weekly schedule. Fail on high and critical findings; report lower severities without blocking.
- Record accepted advisories with an owner, a reason, and a review date. Do not auto-fix or upgrade majors as part of harness setup.
- If the advisory database is unreachable in CI, fail or report loudly rather than passing silently.

## Compose the AGENTS.md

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

## Write docs/agents/verification.md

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
