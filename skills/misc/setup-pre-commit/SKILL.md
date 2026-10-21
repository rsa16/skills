---
name: setup-pre-commit
description: Set up a fast, staged-file pre-commit hook that formats and lints only staged files and runs a quick typecheck, with full tests, secret scanning, and dependency audit in CI or pre-push. Use when the user wants to add pre-commit hooks, set up Husky or lint-staged, configure commit-time formatting or typechecking, or stop hooks from running the full test suite.
---

# Setup Pre-Commit Hooks

A pre-commit hook exists to catch cheap mistakes before they leave the machine. It should be fast, act only on the files being committed, and never stage work the user did not choose.

The full contract:

- Pre-commit formats and lints staged files, then runs a fast typecheck.
- Full tests run in CI or in a pre-push hook, never in pre-commit.
- The hook targets a few seconds. Time it and demote any step that blows the budget.
- Detect the formatter, linter, and typechecker the repo already uses. Never impose Prettier.
- Stage only the files this skill created or modified, and show the diff before committing.
- Add secret scanning and dependency audit to CI, not to the commit path.

If the repo already uses a different hook manager (Lefthook, the `pre-commit` framework, a raw `.git/hooks/pre-commit`), extend it instead of adding Husky. Ask before replacing a hook or installing dependencies.

## 1. Inspect before changing anything

Read the repo's `AGENTS.md` or `CONTRIBUTING.md`, `package.json` scripts, lockfile, existing hook manager, and CI workflows. Record:

- package manager: `package-lock.json` (npm), `pnpm-lock.yaml` (pnpm), `yarn.lock` (yarn), `bun.lockb` or `bun.lock` (bun)
- existing hook manager and any current pre-commit or pre-push commands
- formatter: a Prettier config or dependency, `biome.json` or `@biomejs/biome`, `dprint.json`, or ESLint with fixable/stylistic rules
- linter: ESLint config, Biome, or the repo's own `lint` script
- typecheck command: a `typecheck` script, `tsc --noEmit`, or `tsc -b`
- full test command and where it runs today

State the detected tools and the proposed hook commands back to the user before writing files. If there is no formatter or linter, ask whether to add one. Do not create `.prettierrc`, install Prettier, or add any other new tool by default.

## 2. Build the staged-file hook

Use `lint-staged` when the repo is JavaScript or TypeScript, and configure it for the detected tools:

- Prettier: `prettier --ignore-unknown --write`
- Biome: `biome check --write --no-errors-on-unmatched`
- dprint: `dprint fmt`
- ESLint: `eslint --fix` (plus `--max-warnings=0` only if that matches the repo's lint script)

Keep linters that cannot auto-fix in the hook as checks over staged files. Do not add a formatter config with invented style choices.

Create or merge `.lintstagedrc` (or the `lint-staged` key in `package.json`) without overwriting existing entries. For Husky v9 and later, `.husky/pre-commit` needs no shebang:

```sh
npx lint-staged
npm run typecheck --if-present
```

Replace `npm` with the detected package manager. Keep the typecheck fast: prefer an incremental `tsc --noEmit` or `tsc -b`, and cache it if the repo already does. Never put `npm test`, the full build, end-to-end tests, or a cold full typecheck in pre-commit. Never silence a failing step with `|| true` or by weakening lint rules.

If the repo has no typecheck script, skip that line and tell the user. Do not invent one unless they ask.

## 3. Move slow checks out of the commit path

Put the full test suite in CI. If the repo has no CI or the user wants local coverage before pushing, add `.husky/pre-push` with the full test command instead. Pre-push may also carry a slow typecheck, build, or end-to-end run.

Do not add both a duplicate pre-push suite and a CI suite unless the user asks. One authoritative place avoids two slow paths that drift.

## 4. Add CI checks for secrets and dependencies

Prefer the repo's existing CI workflow and append jobs or steps instead of creating a parallel pipeline. Use the detected tooling where it exists. Otherwise add:

- Secret scanning: `gitleaks detect` (or the `gitleaks/gitleaks-action`), TruffleHog, or GitHub secret scanning when the repo is on GitHub. Scan the working tree and history, and fail the job on a finding.
- Dependency audit: the lockfile audit for the package manager, such as `npm audit --audit-level=high`, `pnpm audit --audit-level high`, or `bun audit`, or an OSV-Scanner/Dependabot setup the repo already trusts. Fail on high and critical findings. Do not run `audit fix` in CI.

Pin action versions, keep tokens in CI secrets, and make both jobs blocking. If a scanner needs a token or network access that is not available, report the check as not run rather than claiming it passed.

## 5. Time the hook

Run the hook once to warm it, then time a second run on a realistic staged change, using the command for the detected manager:

- Husky: `time .husky/pre-commit`
- pre-commit framework: `time pre-commit run --hook-stage pre-commit`
- Lefthook: `time lefthook run pre-commit`
- Raw Git hook: `time .git/hooks/pre-commit`

The Husky file above is only an example. Use a budget of about 5 seconds. Record the measured time. If the hook exceeds it, demote the slowest step (usually the typecheck) to pre-push or CI, then re-time. Hook time is a design constraint, not an afterthought.

## 6. Verify without touching unrelated work

- Confirm the hook file exists and is executable, the lint-staged config parses, and CI YAML is valid.
- Create a scratch file with a formatting error, stage only that file, and run the hook to confirm the formatter fixes it and the hook passes. Remove the scratch file afterwards.
- Deliberately break a type or a lint rule in a scratch file, stage only that file, and confirm the hook fails. This proves the check is wired, not just present.
- Record the commands and observed results.

## 7. Stage exactly your files and show the diff

Never run `git add -A`, `git add .`, `git commit -a`, or an equivalent. Stage the specific paths this skill created or modified:

```sh
git status --short
git add .husky/pre-commit .lintstagedrc .github/workflows/ci.yml package.json
git diff --cached --stat
git diff --cached
```

Check the cached diff for files you did not touch, secrets, and generated artifacts. Show the diff to the user and get confirmation before committing. Commit only after the hook passes on that staged set. If the hook rewrites files, review the rewritten diff and re-stage only those paths.

Suggested message: `Add fast pre-commit checks (format, lint, typecheck) and CI secret/audit checks`.

## 8. Report

Tell the user:

- detected package manager, formatter, linter, and typecheck command
- files changed, including CI and hook files
- measured hook time before and after any demotion
- which checks run in pre-commit, pre-push, and CI
- checks actually run with their results, and anything not run

## Notes

- `prettier --ignore-unknown` and `biome check --no-errors-on-unmatched` skip files the tool cannot parse, such as images.
- Husky v9 and later do not need a shebang in hook files.
- `lint-staged` passes only staged filenames, so hook cost scales with the commit, not the repo.
- A hook that stages unrelated files or runs the full suite will be bypassed with `--no-verify`, which is worse than a smaller hook.
