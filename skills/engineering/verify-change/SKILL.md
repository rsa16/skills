---
name: verify-change
description: "Verify a change with static checks, focused tests, integration, runtime proof, and a diff audit, recording command and observed result. Use before declaring work done, before a PR is ready, after merge conflicts, or when asked whether a change works."
---

# Verify Change

A claim that work is done is a claim about evidence; this skill produces it or reports that it does not exist.

Verification is independent: do not accept the implementer's summary, including your own, as evidence. Inspect the diff and run the commands yourself.

Track the phases with your harness's todo tool; a todo is not evidence.

## The rules

1. **Record the exact command and observed result.** Write it as run, with the directory if it matters. Never write "ran the tests"; record what the command printed or returned, not what was expected.
2. **A check not run is recorded "not run" with a reason.** Never silently omitted or assumed to pass.
3. **A red check blocks completion.** Stop: do not mark the work done or the PR ready, or move on. Fix the cause, rerun, and replace the row with the new result.
4. **Never weaken a check to get green.** Green obtained by changing the test is not verification. Specifically forbidden:
   - deleting, skipping, or marking a test `todo`/`skip`/`xfail`;
   - loosening an assertion, widening a tolerance, or updating a snapshot without explaining why the new value is correct;
   - reducing test scope, running a subset while claiming the whole, or excluding the failing file;
   - suppressing the error, catching and ignoring it, lowering a lint rule, adding `--no-verify`, or disabling the type checker;
   - editing the acceptance criteria so the current behaviour becomes compliant;
   - retrying until green and reporting only the passing attempt.
   A flaky check is a finding, not a pass: record it, its command, and the attempts.
5. **A check that cannot fail proves nothing.** Watch a new check go red for the right reason, or state it was not observed red.

Never invent findings or a pass; a clean result is valid. If the check is wrong, stop and ask: changing what "done" means is a human decision. If the fix belongs in code, return to implementation.

## The ladder

Run the levels in order; each tests a different claim. Record every level, including skipped ones.

Tier by risk: a docs-only one-liner can stop after the diff audit; auth, payment, migration, or public-contract changes run every level. The tier narrows what is run, never turning an unrun level into a pass.

| Level | Proves | Cannot prove | Skip when |
| --- | --- | --- | --- |
| 1. Static checks | Parses, compiles, type-checks, obeys lint and format rules; catches broken imports, type drift, dead references, style drift. | That any behaviour is correct. | No formatter, linter, type checker, or build step for the touched files. Record "not run" naming the missing tool. |
| 2. Focused tests | The changed seam behaves as specified, covering failure paths and touched boundaries. Run the narrowest covering command, then its callers' tests. | That separately tested pieces still agree, or that the assembled program runs. | No test covers the seam, or the change is prose, config, or formatting with no behaviour. Record the reason; flag the missing test in the adversarial pass. |
| 3. Integration | Interfaces across modules, services, layers, or storage line up: contract tests, repository tests against a real database, migration up/down checks, cross-package tests. | That the deployed shape works for a real user in a real environment. | No surface crosses a boundary. Record why and name the boundaries judged unaffected. |
| 4. Runtime or end-to-end | The changed path executes outside the test harness: start the app, run the CLI, call the endpoint, or replay the failing scenario. Capture the request and response, output, screen, log line, or screenshot. | That untested paths are correct, or that production data and load behave the same. | The environment is unavailable: credentials, hardware, or an unreachable sandbox. Record "not run" and the missing environment; passing integration tests are a different rung. |
| 5. Diff audit | The change is what you think it is. Read the complete change, not the files you remember editing. | That the behaviour is right; the levels above own that. | Never. Even a one-line change gets a diff audit. |

Diff audit:

- **Committed range:** `git diff --stat <base>...HEAD` and `git diff <base>...HEAD`.
- **Working tree:** `git diff --stat HEAD` and `git diff HEAD` for staged plus unstaged changes, plus untracked files from `git status --short`; read those directly.
- **Staged only:** `git diff --cached --stat` and `git diff --cached` when nothing is unstaged.

When both exist, review `git diff HEAD` as the commit's combined change; use the split diffs to say what is staged.

Check for:

- files outside the touch set, unrelated refactors, formatting churn;
- debug output, commented-out code, temporary flags, local paths;
- secrets, tokens, credentials;
- deleted or weakened tests, skipped cases, assertions that no longer assert;
- generated files, lockfile changes, unapproved dependencies;
- accidental reversions, especially after a conflict resolution;
- acceptance criteria, item by item, against the diff.

## After a merge conflict

Treat the merge as a new change. Restart at the lowest rung the conflict touched, run upward, and finish with the diff audit. Application-code resolutions earn static checks, focused tests, and any needed integration or runtime level; prose-only ones still earn a diff audit reading both sides. A clean merge is not evidence: clean text, wrong behaviour.

## The adversarial pass

Before declaring done, argue against the change:

1. **Name the most plausible regression**, concretely and tied to a changed seam: "an order with a zero quantity now skips the inventory decrement", not "something might break". Usually the failure path or an unupdated caller.
2. **Name the test that would catch it.** Say whether it exists and ran. A passing suite that lacks this test is not evidence against the regression.
3. **If it does not exist, propose it:** the file, seam, scenario, setup, assertion, and the red you expect. Do not silently add it; a test written during verification can redefine scope or confirm the implementation. Get approval, then build it test-first with the Skill tool using "tdd".
4. **If the proposed test would fail, you have a red check.** It blocks completion. Fix the cause or report the change incomplete.

Name one regression per independently changed seam, at minimum.

## Report

Report with [the verification report template](references/verification-report.md). Keep the table even when every row is "not run". Result is one of `pass`, `fail`, or `not run`; evidence quotes observed output: exit code, key line, URL, screenshot reference. An empty evidence cell is not a recorded check.

## Completion criterion

The change is verified only when:

- every applicable rung is `pass`, every other `not run` with a stated reason;
- no check is red;
- the diff audit is complete and matches the touch set and acceptance criteria;
- the adversarial pass names the regression and test, and any proposed test is approved and run or listed under unverified;
- the matrix, unverified items, and remaining risk appear in the report, review packet, PR body, or ticket.

Otherwise the status is blocked: name the red or missing check and hand the decision back to the human.
