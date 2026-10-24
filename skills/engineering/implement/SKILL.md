---
name: implement
description: "Implement a piece of work from a spec or set of tickets, stage it, and return a review packet with a commit message."
disable-model-invocation: true
---

# Implement

You are the orchestrator for one bounded change. Work these phases in order. Do not skip a phase because the change looks small.

## Track the work

Open a todo list before step 1 with one item per phase below, using the harness's todo tool (OpenCode: `todowrite`; Claude Code: `TodoWrite`; Codex: `update_plan`). Keep exactly one item `in_progress`, and mark a phase `completed` only when its output exists (the restated criteria, the plan, the observed green suite, the review packet), not when you start it. Add items for work discovered mid-flight and mark abandoned items `cancelled` rather than deleting them.

The list is a session aid, not evidence: it does not replace the review packet or the verification matrix, and a `completed` item never stands in for a command you actually ran.

## 1. Fetch and restate the ticket

Fetch the ticket from the tracker configured in `AGENTS.md` or `docs/agents/issue-tracker.md`. Quote its acceptance criteria verbatim and number them.

Stop and ask if the ticket is missing, if any criterion is ambiguous or untestable, or if it has no acceptance criteria. Never edit the ticket, spec, or acceptance criteria to make the work easier.

## 2. Investigate before editing

Read, in this order:

- the module the change belongs in, and its tests;
- the nearest analogous implementation, for file placement, naming, error handling, validation, and test style;
- every caller of the interfaces you expect to touch, including exported symbols, routes, events, and schemas;
- `GLOSSARY.md` if it exists, and ADRs that govern the area.

Run `git status` first. Preserve unrelated working-tree changes: do not revert, stash, discard, or commit them. Keep your own edits inside the touch set; staging happens in step 8.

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

Read the complete change, not just the files you remember editing: `git diff HEAD` plus untracked files listed by `git status --short`. Look for:

- scope creep and files outside the touch set;
- unrelated refactors or formatting churn;
- weakened, skipped, or deleted tests;
- silent failure: swallowed errors, ignored return values, over-broad catches, and defaults that hide a failure;
- debug output, commented-out code, secrets, and unapproved dependency or lockfile changes.

Fix findings in a separate pass, then re-run the affected checks.

## 7. Verify and review

Call the Skill tool with "verify-change", then the Skill tool with "code-review".

This skill never commits, so review the working tree: use `code-review`'s working-tree mode and read `git diff HEAD` plus untracked files. There is no committed range to review. Keep the order verify, review, fix, stage, packet.

Fix findings in a separate pass, one correction at a time, and re-run the checks they affect. If a correction reopens the design or expands scope, return to step 3 or stop and report.

## 8. Stage the change

Stage only when every acceptance criterion is met, `verify-change` is green, and `code-review` has no open blocker or major. If a criterion is unmet, or a check is red or unrun without a reason, skip this step: write the packet without a `Staged` section and leave the working tree unstaged. Minors from `code-review` do not block staging; list them under remaining risk.

Stage the touch set with explicit paths, never with `git add -A`, `git add .`, or `git commit -a`:

```text
git add -- path/to/changed path/to/new
git diff --cached --stat
```

Confirm the staged set is exactly the touch set and that no unrelated working-tree change is staged. Unstage a file you did not intend with `git restore --staged <path>`. Never commit and never push. If the change is stopped for a reason in "Stop and report", do not stage it.

## 9. Write the review packet

The review packet is the deliverable. A human reads it to understand what changed, why the change flows the way it does, and how it fits the rest of the system. It replaces the file inventory with a readable account of the change. Write it after staging so it describes the staged set.

Use this template:

````markdown
# Review packet: <ticket title>

**Ticket:** #123 · <one-line intent>

## What changed

<2 to 4 sentences in the project's domain language: the behaviour that is different now.>

## Flow

<The smallest before and after visual that makes the change legible: a call tree, request sequence, state transition, data flow, or diff sketch. One visual, scaled to the change.>

## How it fits

- **Callers and consumers:** <who reaches this code and what they now get>
- **Contracts and boundaries:** <routes, events, exports, schemas, storage>
- **Left untouched:** <adjacent code and refactors deliberately not taken>

## Design choices

- Chose <X> over <Y> because <reason>. <Only consequential choices; omit the section when there are none.>

## Acceptance criteria

1. <criterion, quoted from the ticket>: met | unmet
2. ...

## Evidence and checks

- **Before:** <failing test or observed behaviour>
- **After:** <passing test or observed behaviour>

| Level | Command | Observed result |
| --- | --- | --- |
| Static | `<command>` | <observed result> |
| Focused | `<command>` | <observed result> |
| Integration | `<command>` | <observed result> |
| Runtime | `<command>` | <observed result> |
| Diff audit | `git diff HEAD` | <observed result> |

## How to review

1. `<path>`: <what to read for>
2. `<path>`: <what to read for>

**Highest risk:** <area>, because <failure it could cause>.

## Staged

```text
<git diff --cached --stat output>
```

Not staged: <anything deliberately left in the working tree, or "nothing">

## Remaining risk and unverified

- <what could still break, and how it would be detected>
- <anything you could not prove, and the missing evidence or environment>

## Commit message

```text
<subject in the repository's log style>

<body: what changed and why, with the ticket reference>
```
````

### Writing the packet

- Start at the title. No preamble and no restating of the template headings.
- **Flow:** derive the visual from the diff and the callers you read, not from memory. Show the before and after shape for a behaviour change; for new code, show where it enters the existing flow. A three-line diff sketch is enough for a one-file change.
- **How it fits:** name the callers and the contract each one relies on, then say what you deliberately left untouched so the boundary stays visible.
- **Design choices:** only choices a reviewer would otherwise question, each with the alternative you rejected.
- **Acceptance criteria:** quote them from the ticket and mark each met or unmet.
- **Evidence and checks:** carry the `verify-change` matrix with exact commands and observed results. A check not run is a row with its reason. Before and after are observed, not planned.
- **How to review:** a read order with a reason per stop, then the highest-risk area and the failure it could cause. "Review carefully" is not a risk area.
- **Staged:** paste `git diff --cached --stat` and annotate a file only when its role is not obvious from its path. Do not add a second file list.
- **Security:** add one line only when the diff touches authentication, authorization, input handling, PII, secrets, uploads, deserialization, SQL, shell execution, or a dependency. Name what changed, or state that it did not, and omit the section otherwise.
- **Commit message:** one message for the whole staged change. Match the repository's recent log style; when there is no clear style, use an imperative summary and a body that references the ticket. Never suggest `--no-verify`.
- End after the packet. Do not commit, push, or offer to. Close with one line naming the next human action: review the staged diff, or run `git commit -F -` and paste the message. When nothing is staged, name what must happen before it can be.

Never present a planned check as an executed one.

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
- Only the touch set is staged, nothing is committed, and no unrelated working-tree change was staged.
- The review packet is complete, its flow visual is grounded in the diff, and it carries a commit message in the repository's log style.
- A red or incomplete change is left unstaged and its packet says why; a stopped change is never staged.
