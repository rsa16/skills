---
name: to-tickets
description: Break a plan, spec, or the current conversation into a set of tracer-bullet tickets, each declaring its blocking edges, published to the configured tracker (edges as text in one file per ticket locally, or native blocking links on a real tracker).
disable-model-invocation: true
---

# To Tickets

Break a plan, spec, or conversation into a set of **tickets**: tracer-bullet vertical slices, each declaring the tickets that **block** it.

The issue tracker and triage label vocabulary should have been provided to you. If not, tell the user to run `/setup-skills`.

## Track the work

Open a todo list before step 1 with one item per step below, using the harness's todo tool (OpenCode: `todowrite`; Claude Code: `TodoWrite`; Codex: `update_plan`). Keep exactly one item `in_progress`, and mark a step `completed` only when its output exists (the drafted slices, the checked edges, the published tickets), not when you start it. Add steps discovered while exploring and mark abandoned ones `cancelled`.

The list is a session aid: the published tickets are the deliverable, and a `completed` item is not a ticket that exists on the tracker.

## Process

### 1. Gather context

Work from whatever is already in the conversation context. If the user passes a reference (a spec path, an issue number or URL) as an argument, fetch it and read its full body and comments.

### 2. Explore the codebase (optional)

If you have not already explored the codebase, do so to understand the current state of the code. Ticket titles and descriptions should use the project's domain glossary vocabulary, and respect ADRs in the area you're touching.

Look for opportunities to prefactor the code to make the implementation easier. "Make the change easy, then make the easy change."

### 3. Draft vertical slices

Break the work into **tracer bullet** tickets.

<vertical-slice-rules>

- Each slice cuts a narrow but COMPLETE path through every layer (schema, API, UI, tests): vertical, NOT a horizontal slice of one layer
- A completed slice is demoable or verifiable on its own
- Each slice is sized to fit in a single fresh context window
- Any prefactoring should be done first

</vertical-slice-rules>

Give each ticket its **blocking edges**: the other tickets that must complete before it can start. A ticket with no blockers can start immediately.

**Wide refactors are the exception to vertical slicing.** A **wide refactor** is one mechanical change (rename a column, retype a shared symbol) whose **blast radius** fans across the whole codebase, so a single edit breaks thousands of call sites at once and no vertical slice can land green. Don't force it into a tracer bullet; sequence it as **expand–contract**. First expand: add the new form beside the old so nothing breaks. Then migrate the call sites over in batches sized by blast radius (per package, per directory), each batch its own ticket blocked by the expand, keeping CI green batch to batch because the old form still exists. Finally contract: delete the old form once no caller remains, in a ticket blocked by every migrate batch. When even the batches can't stay green alone, keep the sequence but let them share an integration branch that all block a final integrate-and-verify ticket; green is promised only there.

### 4. Check independence

Compare every ticket's **touch set**: the modules and named symbols it changes. Tickets that share a touch set are **sequenced, not parallelised**, even when their behaviour is otherwise independent. Add a blocking edge between them so only one is in flight at a time, or fold them into one ticket if they cannot be separated cleanly. A shared touch set is a reason to order work, not a reason to run it concurrently.

Record an **independence note** in the breakdown: list which tickets have disjoint touch sets and can run in parallel, and which are serialised because they touch the same module or symbol, with the reason. Missing or vague touch sets are a reason to keep two tickets serialised until the overlap is resolved.

### 5. Quiz the user

Present the proposed breakdown as a numbered list. For each ticket, show:

- **Title**: short descriptive name
- **Blocked by**: which other tickets (if any) must complete first
- **What it delivers**: the end-to-end behaviour this ticket makes work
- **Touch set**: the modules and named symbols it changes
- **Verification**: how the work will be proven
- **Risk**: what could go wrong, and whether it needs human sign-off

Include the independence note with the list.

Ask the user:

- Does the granularity feel right? (too coarse / too fine)
- Are the blocking edges correct: does each ticket only depend on tickets that genuinely gate it?
- Is the independence note correct: are any tickets that share a touch set still shown as parallel?
- Should any tickets be merged or split further?

Iterate until the user approves the breakdown.

### 6. Publish the tickets to the configured tracker

Publish the approved tickets. **How** depends on the tracker `/setup-skills` configured; the tickets are the same either way, only the shape of the blocking edges changes:

- **Local files** → write one file per ticket under `.scratch/<feature-slug>/issues/<NN>-<slug>.md`, numbered from `01` in dependency order (blockers first). Each file's "Blocked by" lists the numbers/titles it depends on. Use the per-ticket file template below: one ticket per file, never a single combined file.
- **A real issue tracker (GitHub, Linear, …)** → publish one issue per ticket in dependency order (blockers first) so each ticket's blocking edges can reference real identifiers. Use the platform's native blocking relationship where it has one; otherwise set each ticket's "Blocked by" to the blocking issues. If the source was an existing issue, make each ticket its sub-issue (tracker doc's operation). Apply the `ready-for-agent` triage label unless instructed otherwise; the tickets are agent-grabbable by construction.

Work the **frontier**: any ticket whose blockers are all done. For a purely linear chain that means top to bottom.

Do NOT close or modify any parent issue.

<local-ticket-template>

# <NN>: <Ticket title>

**What to build:** the end-to-end behaviour this ticket makes work, from the user's perspective, not a layer-by-layer implementation list.

**Blocked by:** the numbers/titles of the tickets that gate this one, or "None (can start immediately)".

**Status:** ready-for-agent

## Acceptance criteria

- [ ] Acceptance criterion 1
- [ ] Acceptance criterion 2

**Verification:** the commands or observable checks that prove each criterion, with the expected result. Prefer a command over an assertion.

**Definition of done:** every acceptance criterion met and verified, the named checks green with observed results, and no unrelated changes in the diff.

**Risk:** low, medium, or high, with the reason. Call out public contracts, data migration, security-sensitive code, and irreversible operations.

**Touch set:** the modules and named symbols this ticket changes. No line numbers or transient file paths.

**Stop if:** conditions that require stopping and asking the human, such as a schema or public contract change, a new dependency, a security-sensitive edit, or a touch set that has to grow beyond this list.

</local-ticket-template>

<issue-template>

## Parent

A reference to the parent issue on the tracker (if the source was an existing issue, otherwise omit this section).

## What to build

The end-to-end behaviour this ticket makes work, from the user's perspective, not layer-by-layer implementation.

## Acceptance criteria

- [ ] Criterion 1
- [ ] Criterion 2

## Verification

The commands or observable checks that prove each criterion, with the expected result. Prefer a command over an assertion.

## Definition of done

Every acceptance criterion met and verified, the named checks green with observed results, and no unrelated changes in the diff.

## Risk

Low, medium, or high, with the reason. Call out public contracts, data migration, security-sensitive code, and irreversible operations.

## Touch set

The modules and named symbols this ticket changes. No line numbers or transient file paths.

## Stop if

Conditions that require stopping and asking the human, such as a schema or public contract change, a new dependency, a security-sensitive edit, or a touch set that has to grow beyond this list.

## Blocked by

- A reference to each blocking ticket, or "None (can start immediately)". Omit this section when blockers were set as native edges.

</issue-template>

In either form, name modules and symbols instead of line numbers or transient file paths: say which module changes and which named symbol it exposes, not a file path with a line number. Paths move and lines drift; modules and symbols survive both. The same goes for code snippets, which go stale fast. Exception: if a prototype produced a snippet that encodes a decision more precisely than prose can (state machine, reducer, schema, type shape), inline it and note briefly that it came from a prototype. Trim to the decision-rich parts, not a working demo, just the important bits.
