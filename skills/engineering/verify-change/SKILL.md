---
name: verify-change
description: "Verify a change against a ladder of static checks, focused tests, integration, runtime or end-to-end proof, and a diff audit, recording the exact command and observed result at each level. Use before declaring work done, before marking a PR ready, after resolving merge conflicts, or whenever the user asks whether a change actually works."
---

# Verify Change

A claim that work is done is a claim about evidence. This skill produces the evidence, or it reports that the evidence does not exist.

Reach for it in four moments:

- before saying a change is complete;
- before marking a pull request ready for review;
- after resolving merge conflicts, because a merge can quietly keep both sides of a wrong pair;
- whenever the user asks whether a change works, including "does this still work?", "can we ship this?", or "is it fixed?".

Verification is independent. Do not accept the implementer's summary, including your own earlier summary, as evidence. Inspect the diff and run the commands yourself.

## Track the work

Open a todo list before the first command, using the harness's todo tool (OpenCode: `todowrite`; Claude Code: `TodoWrite`; Codex: `update_plan`): one item per rung of the ladder below, plus one for the adversarial pass. Keep exactly one item `in_progress`, and mark a rung `completed` only after its row exists in the matrix with a command and an observed result. A rung you skip is marked `cancelled` with the reason, and its matrix row still says "not run".

The list is a session aid, never evidence. The verification matrix is the deliverable, and a `completed` item is not a passing check.

## The rules

1. **Record the exact command and the observed result.** Write the command as it was run, including the directory if it matters. Never write "ran the tests" in place of `pnpm test src/orders`. The result is what the command actually printed or returned, not what it was expected to print.
2. **A check not run is recorded "not run" with a reason.** It is never silently omitted and never assumed to pass. "Requires production credentials" is a reason; "probably fine" is not.
3. **A red check blocks completion.** Stop. Do not mark the work done, do not mark the PR ready, and do not move on to the next level as if the failure were not there. Fix the cause, then rerun the same command and replace the row with the new observed result.
4. **Never weaken a check to get green.** Green obtained by changing the test instead of the code is not verification. Specifically forbidden:
   - deleting, skipping, or marking a test `todo`/`skip`/`xfail`;
   - loosening an assertion, widening a tolerance, or updating a snapshot without explaining why the new value is correct;
   - reducing test scope, running a subset while claiming the whole, or excluding the failing file;
   - suppressing the error, catching and ignoring it, lowering a lint rule, adding `--no-verify`, or disabling the type checker;
   - editing the acceptance criteria so the current behaviour becomes compliant;
   - retrying until green and reporting only the passing attempt.
   A flaky check is a finding, not a pass. Record the flake, its command, and how many attempts were needed.
5. **A check that cannot fail proves nothing.** Watch a new check go red for the right reason before trusting it, or state in the evidence that it was not observed red.

If the check itself is wrong, stop and ask the human. Changing what "done" means is a human decision, not a verification step. If the fix belongs in code, return to the implementation flow; this skill reports, it does not quietly patch.

## The ladder

Run the levels in order. Each level tests a different claim, and a pass at one level does not imply the next. Record every level in the matrix, including the ones you skip.

Tier by risk rather than by ritual: a one-line docs fix can stop after the diff audit, while an auth, payment, migration, or public-contract change runs every applicable level. The tier narrows what is run. It never turns an unrun level into a pass.

### 1. Static checks

What it proves: the change parses, compiles, type-checks, and obeys the repository's lint and format rules. It catches broken imports, type drift, dead references, and style drift.

What it cannot prove: that any behaviour is correct.

When it may be skipped: only when the project has no formatter, linter, type checker, or build step for the touched files. Record "not run" and name the missing tool. For a docs-only change with no such tooling, say so.

### 2. Focused tests

What it proves: the changed seam behaves as its tests specify, including the failure path and the boundary cases the change touches. Run the narrowest command that covers the changed module, package, or file, then the tests around its callers.

What it cannot prove: that separately tested pieces still agree with each other, or that the assembled program runs.

When it may be skipped: only when no test covers the changed seam, or the change is prose, configuration, or formatting with no executable behaviour. Record "not run" with that reason and flag the missing test in the adversarial pass.

### 3. Integration

What it proves: interfaces across modules, services, layers, or storage still line up. This is where contract tests, repository tests against a real database, migration up/down checks, and cross-package tests live.

What it cannot prove: that the deployed shape works for a real user in a real environment.

When it may be skipped: when the change has no surface that crosses a boundary, for example a pure function behind its own focused tests. Record why, and name the boundaries you judged unaffected.

### 4. Runtime or end-to-end checks

What it proves: the changed path actually executes outside the test harness. Start the app, run the CLI, call the endpoint, open the page, run the migration on a copy, or replay the failing scenario. Capture concrete evidence: the request and response, the command output, the rendered screen, the relevant log line, or a screenshot.

What it cannot prove: that untested paths are correct, or that production data and load behave the same.

When it may be skipped: when the environment is genuinely unavailable, such as credentials, hardware, or a third-party sandbox you cannot reach. Record "not run" and the missing environment. Do not substitute "the integration tests passed" for runtime proof; that is a different rung.

### 5. Diff audit

What it proves: the change is what you think it is. Read the complete change, not just the files you remember editing. Pick the command that matches where the change lives:

- **Committed range:** `git diff --stat <base>...HEAD` and `git diff <base>...HEAD`.
- **Working tree:** `git diff --stat HEAD` and `git diff HEAD` for the combined staged and unstaged change, plus untracked files listed by `git status --short`. Untracked files appear in neither diff, so read them directly.
- **Staged only:** `git diff --cached --stat` and `git diff --cached` when the change is staged and nothing is unstaged.

When both staged and unstaged changes exist, review `git diff HEAD` as the combined change a commit would contain, and use the split diffs to say what is staged.

Check for:

- files outside the ticket's touch set, and unrelated refactors or formatting churn;
- debug output, commented-out code, temporary flags, and local paths;
- secrets, tokens, and credentials in the diff;
- deleted or weakened tests, skipped cases, and assertions that no longer assert;
- generated files, lockfile changes, and new dependencies that were not approved;
- accidental reversions, especially after a conflict resolution;
- the acceptance criteria, item by item, against the actual diff.

What it cannot prove: that the behaviour is right; that is the job of the levels above.

When it may be skipped: never. Even a one-line change gets a diff audit.

### After a merge conflict

Treat the merge as a new change. Restart at the lowest rung the conflict touched and run upward from there, then always finish with the diff audit. A conflict resolved in application code earns static checks, focused tests, and any integration or runtime level the resolved path needs. A conflict resolved only in prose still earns a diff audit that reads both sides and confirms the kept result. A clean merge is not evidence: the text can be clean and the behaviour wrong.

## The adversarial pass

Before declaring done, argue against the change:

1. **Name the most plausible regression.** Be concrete and tie it to a changed seam: "an order with a zero quantity now skips the inventory decrement", not "something might break". The most plausible regression is the one a reviewer would ask about first, often the failure path or the caller nobody updated.
2. **Name the test that would catch it.** Say whether that test exists and whether it ran. A passing suite that lacks this test is not evidence against the regression.
3. **If no such test exists, propose it.** Give the file, the seam, the scenario, the setup, and the assertion. Describe the red you expect. Propose the test; do not silently add it, because a test written during verification can quietly redefine scope or confirm the implementation rather than the requirement. Get approval first, and if asked to add it, build it test-first with the Skill tool using "tdd".
4. **If the proposed test would fail, you have found a red check.** It blocks completion. Fix the cause or report the change as incomplete.

One regression is the minimum. Name one per independently changed seam when the diff spans several.

## Output template

Report the result in this shape. Keep the table even when every row is "not run"; the gaps are the point.

```markdown
## Verification

| Level | Command | Result | Evidence |
| --- | --- | --- | --- |
| Static | `pnpm typecheck` | pass | exit 0, no diagnostics |
| Focused | `pnpm test src/orders` | pass | 12 passed, 0 failed, 1.4s |
| Integration | `pnpm test:integration` | not run | requires Docker, unavailable in this environment |
| Runtime | `pnpm dev` + `curl -X POST /orders` | pass | HTTP 201, body `{"id":"ord_123"}`, order visible in the log |
| Diff audit | `git diff main...HEAD` | pass | 4 files, all in touch set, no secrets, no weakened tests |

### Unverified

- Integration: no Docker daemon, so cross-service contract was not exercised.
- Regression test for zero-quantity inventory skip does not exist yet.

### Remaining risk

- The zero-quantity path is the most plausible regression and has no test; a future
  refactor could reintroduce the skip unnoticed.
- Migration rollback was not run against production-shaped data.

### Adversarial pass

- Most plausible regression: a zero-quantity order now skips the inventory decrement.
- Test that would catch it: `orders.test.ts`, "zero quantity does not change stock".
  Does not exist and did not run.
- Proposed test: seed stock 5, place an order with quantity 0, assert stock stays 5.
```

Result is one of `pass`, `fail`, or `not run`. Evidence quotes the observed output: exit code, counts, key line, URL, screenshot reference. A row with an empty evidence cell is not a recorded check.

## Completion criterion

The change is verified only when:

- every applicable rung is `pass`, and every other rung is `not run` with a stated reason;
- no check is red;
- the diff audit is complete and matches the touch set and acceptance criteria;
- the adversarial pass names the regression and the test, and any proposed test is either approved and run or listed under unverified;
- the matrix, unverified items, and remaining risk are in the report, review packet, PR body, or ticket comment.

Otherwise the status is blocked. Say so plainly, name the red or missing check, and hand the decision back to the human.
