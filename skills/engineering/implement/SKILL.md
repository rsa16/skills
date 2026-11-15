---
name: implement
description: "Implement a bounded change from a spec or tickets, then stage it and return a review packet with a commit message."
disable-model-invocation: true
---

# Implement

You are the orchestrator for one bounded change. Work these phases in order. Do not skip a phase because the change looks small.

Track the phases with your harness's todo tool; a todo is not evidence.

## 1. Fetch and restate the ticket

Fetch the ticket from the tracker configured in `AGENTS.md` or `docs/agents/issue-tracker.md`. Quote its acceptance criteria verbatim and number them.

Stop and ask if the ticket is missing, if any criterion is ambiguous or untestable, or if it has no acceptance criteria. Never edit the ticket, spec, or acceptance criteria to make the work easier.

## 2. Investigate before editing

Read, in this order:

- the module the change belongs in, and its tests;
- the nearest analogous implementation, for file placement, naming, error handling, validation, and test style;
- every caller of the interfaces you expect to touch, including exported symbols, routes, events, and schemas;
- `GLOSSARY.md` if it exists, and ADRs that govern the area.

Run `git status` first. Preserve unrelated working-tree changes: do not revert, stash, discard, or commit them. Keep your own edits inside the touch set.

Forbid unrelated refactors. If the module needs one, note it and leave it out of this change.

## 3. Plan

Call the Skill tool with "plan-change" for multi-file or consequential work. Planning is read-only, so make no production edits until the plan is approved and every consequential choice is settled.

For a small, bounded change, state the touch set and the verification commands inline instead. Either way, name what you will edit, create, and leave untouched, the first failing test and its seam for each acceptance criterion, and the command that proves each.

Stop if the plan reveals a decision the ticket has not settled.

## 4. Build test-first

Call the Skill tool with "tdd" at the pre-agreed seams.

Write no production code before a failing test demands it. Work one vertical slice at a time: write the test, watch it fail for the right reason, write the smallest implementation that passes, then refactor within the slice. A refactor needs a test that already passes before the code moves. If you find code written before its test, delete it, write the test, watch it fail, and reimplement. When no seam can prove a change first, stop and report. Only a non-code edit may go untested, and the packet names it as such.

Never weaken, skip, or delete a test to get green. A changed requirement goes to the human; the test encodes a requirement you do not own.

## 5. Check continuously

Run static checks (typecheck, lint, format, build) frequently, focused tests per slice, and the full suite at the end. Use the repository's documented commands from `AGENTS.md`, CI config, or package scripts.

Record the exact command and observed result as you go, including the red that first proved each acceptance criterion. A check you did not run is "not run" with a reason, never an assumed pass.

## 6. Self-review the diff

Read the complete change, not just the files you remember editing: `git diff HEAD` plus untracked files listed by `git status --short`. Look for scope creep and files outside the touch set, unrelated refactors or formatting churn, weakened or deleted tests, silent failure (swallowed errors, ignored return values, over-broad catches, defaults that hide a failure), debug output, commented-out code, secrets, and unapproved dependency or lockfile changes.

## 7. Verify and review

Call the Skill tool with "verify-change", then the Skill tool with "code-review".

This skill never commits, so review the working tree: use `code-review`'s working-tree mode and read `git diff HEAD` plus untracked files. Keep the order verify, review, fix, stage, packet.

Fix findings in a separate pass, one correction at a time, and re-run the checks they affect. If a correction reopens the design or expands scope, return to step 3 or stop and report.

## 8. Stage the change

Stage only when every acceptance criterion is met, `verify-change` is green, and `code-review` has no open blocker or major. If a criterion is unmet, or a check is red or unrun without a reason, do not stage. Minors from `code-review` do not block staging; list them under remaining risk.

Stage the touch set with explicit paths. Never `git add -A`, `git add .`, or `git commit -a`:

```text
git add -- path/to/changed path/to/new
git diff --cached --stat
```

Confirm the staged set is exactly the touch set and that no unrelated working-tree change is staged. Unstage a file you did not intend with `git restore --staged <path>`.

## 9. Write the review packet

A human reads the packet to understand what changed and how it fits the system. Write it after staging so it describes the staged set.

Review packet: [references/review-packet.md](references/review-packet.md).

- Quote every acceptance criterion and mark each met or unmet.
- Add one security line only when the diff touches authentication, authorization, input handling, PII, secrets, uploads, deserialization, SQL, shell execution, or a dependency; name what changed, or state that it did not, and omit the line otherwise.
- End after the packet. Do not commit, push, or offer to; never suggest `--no-verify`. Close with one line naming the next human action: review the staged diff, or run `git commit -F -` and paste the message. When nothing is staged, name what must happen before it can be.

## Stop and report

Stop immediately, change nothing further, and report when you hit:

- **scope expansion**: another behaviour, another ticket, or an unrelated fix;
- **schema or data migration** changes;
- a **new dependency** or an unrequested lockfile change;
- a **public contract change**: API, CLI, event, config, or exported type used by callers;
- a **security-sensitive modification**: authentication, authorization, payments, PII, uploads, deserialization, SQL, shell execution, secrets, or a third-party integration;
- an **architectural change**: a new layer, module boundary, or pattern;
- a **problem larger than the ticket**.

State what you found, why it crosses the line, the options, and what has been done so far. Leave the decision to the human.

## Done when

- Every acceptance criterion is met, or explicitly reported as unmet.
- The touch set, first failing test, and verification commands were stated before editing.
- Every new behaviour was proven by a test observed red before any implementation of it existed, and the full suite passes.
- Static checks pass, and the verification matrix records every level as pass or not run with a reason.
- The diff audit found no scope creep, unrelated refactors, weakened tests, or silent failure.
- Only the touch set is staged, nothing is committed, and no unrelated working-tree change was staged.
- The review packet is complete, its flow visual is grounded in the diff, and it carries a commit message in the repository's log style.
- A red or incomplete change is left unstaged and its packet says why; a stopped change is never staged.
