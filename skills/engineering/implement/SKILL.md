---
name: implement
description: "Implement a piece of work based on a spec or set of tickets."
disable-model-invocation: true
---

# Implement

You are the orchestrator for one bounded change. Work these phases in order. Do not skip a phase because the change looks small.

## Track the work

Open a todo list before step 1 with one item per phase below, using the harness's todo tool (OpenCode: `todowrite`; Claude Code: `TodoWrite`; Codex: `update_plan`). Keep exactly one item `in_progress`, and mark a phase `completed` only when its output exists (the restated criteria, the plan, the observed green suite, the report), not when you start it. Add items for work discovered mid-flight and mark abandoned items `cancelled` rather than deleting them.

The list is a session aid, not evidence: it does not replace the report or the verification matrix, and a `completed` item never stands in for a command you actually ran.

## 1. Fetch and restate the ticket

Fetch the ticket from the tracker configured in `AGENTS.md` or `docs/agents/issue-tracker.md`. Quote its acceptance criteria verbatim and number them.

Stop and ask if the ticket is missing, if any criterion is ambiguous or untestable, or if it has no acceptance criteria. Never edit the ticket, spec, or acceptance criteria to make the work easier.

## 2. Investigate before editing

Read, in this order:

- the module the change belongs in, and its tests;
- the nearest analogous implementation, for file placement, naming, error handling, validation, and test style;
- every caller of the interfaces you expect to touch, including exported symbols, routes, events, and schemas;
- `GLOSSARY.md` if it exists, and ADRs that govern the area.

Run `git status` first. Preserve unrelated working-tree changes: do not revert, stash, discard, or commit them. Stage only the files you changed.

Forbid unrelated refactors. If the module needs one, note it and leave it out of this change.

## 3. Plan

Call the Skill tool with "plan-change" for multi-file or consequential work. Planning is read-only, so make no production edits until the plan is approved and every consequential choice is settled.

For a small, bounded change, state the touch set and the verification commands inline instead. Either way, name what you will edit, create, and leave untouched, and the command that proves each acceptance criterion.

Stop if the plan reveals a decision the ticket has not settled.

## 4. Build test-first

Call the Skill tool with "tdd" at the pre-agreed seams. Work one vertical slice at a time: one failing test, the smallest implementation that passes it, then refactor within the slice.

Watch every new test fail for the right reason before making it pass.

Never weaken, skip, or delete a test to get green. A changed requirement goes to the human; the test encodes a requirement you do not own.

## 5. Check continuously

Run static checks (typecheck, lint, format, build) frequently, focused tests per slice, and the full suite at the end. Use the repository's documented commands from `AGENTS.md`, CI config, or package scripts.

Record the exact command and observed result as you go. A check you did not run is "not run" with a reason, never an assumed pass.

## 6. Self-review the diff

Read the complete diff against the merge base, not just the files you remember editing. Look for:

- scope creep and files outside the touch set;
- unrelated refactors or formatting churn;
- weakened, skipped, or deleted tests;
- silent failure: swallowed errors, ignored return values, over-broad catches, and defaults that hide a failure;
- debug output, commented-out code, secrets, and unapproved dependency or lockfile changes.

Fix findings in a separate pass, then re-run the affected checks.

## 7. Verify and review

Call the Skill tool with "verify-change", then the Skill tool with "code-review".

When review runs before the commit, use `code-review`'s working-tree mode: review `git diff HEAD` plus untracked files. Alternatively, commit first and review the committed range. Keep the order verify, review, fix, report, commit.

Fix findings in a separate pass, one correction at a time, and re-run the checks they affect. If a correction reopens the design or expands scope, return to step 3 or stop and report.

## 8. Report

Report in this shape:

- **Ticket and acceptance criteria**: the ticket reference and each criterion, marked met or not.
- **Files changed**: every path, with a one-line purpose.
- **Design choices**: what you chose, and the alternatives you rejected when the choice was consequential.
- **Checks**: each exact command and its observed result, including anything not run and why.
- **Remaining risks**: what could still break and how it would be detected.
- **Unverified**: anything you could not prove, with the missing evidence or environment.

Never present a planned check as an executed one.

## 9. Commit

Commit a coherent change on the current branch, referencing the ticket. Stage only the files in the touch set; never use `git add -A` or `git add .`. Do not commit unrelated working-tree changes. Do not push unless the user asks.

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
- The touch set and verification commands were stated before editing.
- New behaviour has a test that was observed red first, and the full suite passes.
- Static checks pass, and the verification matrix records every level as pass or not run with a reason.
- The diff audit found no scope creep, unrelated refactors, weakened tests, or silent failure.
- The report is complete and the commit contains only the change.
