---
name: plan-change
description: Produce a read-only, code-grounded implementation plan for a change whose what and why are already settled by a ticket, spec, or conversation. Use when the user wants to plan an implementation before editing, asks what a change will touch, wants the touch set, seams, and verification commands mapped, or asks how to implement a settled ticket. Not for product planning or requirements grilling, and not for diagnosing why something is broken.
---

# Plan Change

The what and why are already settled by a ticket, a spec, or a conversation. This skill answers the how and where: it investigates the code before anything is written, names the smallest viable approach, and gives a reviewer something concrete to approve.

It does not re-open product decisions. If the acceptance criteria, scope, or intent are unclear, stop and ask. If the problem is "why is this broken?", call the Skill tool with "diagnosing-bugs" instead. If the idea still needs interviewing, the user should run `/grill-with-docs` or `/grilling` first.

## Read-only rule

**Make no production edits during planning.** Do not edit source, tests, configuration, migrations, or dependencies. Do not stage, commit, or stash. Reading, searching, running existing commands, and inspecting history are allowed. The only file you may write is a plan document, and only when the user asks for one.

If a plan cannot be produced without a spike, say so and propose the spike as a separate step. Do not run it as part of planning.

## Track the work

Open a todo list before step 1 with one item per process step below, using the harness's todo tool (OpenCode: `todowrite`; Claude Code: `TodoWrite`; Codex: `update_plan`). Keep exactly one item `in_progress`, and mark a step `completed` only when its output exists (the quoted criteria, the touch set, the verification table), not when you start it. Add steps discovered while reading and mark abandoned ones `cancelled`.

The list is session state, not a file, so it does not break the read-only rule. It also is not the plan: the plan is the deliverable, and a `completed` item never stands in for a touch set or a command you actually identified.

## Process

### 1. Restate the acceptance criteria

Fetch the ticket, spec, or issue and quote its acceptance criteria verbatim. Number them so later steps can refer to each one. If any criterion is missing, ambiguous, or untestable, stop and ask rather than inventing one. Do not edit the ticket or spec to make it easier.

### 2. Read the module and its tests

Read the module the change belongs in, plus its tests. Prefer the public interface and the test seams over internal helpers. Note:

- What the module is responsible for, and what it deliberately is not.
- Existing behaviour that the acceptance criteria depend on.
- Test style, fixtures, and the fastest command that exercises this module.
- Any behaviour that is currently untested and would be risky to change.

### 3. Find the nearest analogous implementation

Locate an existing feature, endpoint, command, or component that already does the same shape of thing. Name the path. Use it to infer conventions: file placement, naming, error handling, logging, validation, and test structure. An analogy is evidence for how to fit in, not a template to copy blindly.

### 4. Check the callers

Find every caller of the interfaces you expect to change. Search by symbol, route, event name, or schema, not just by filename. Record which callers are inside the touch set and which are merely affected. A change that looks local is often a public contract change in disguise.

### 5. Read the glossary and area ADRs

Read `GLOSSARY.md` if it exists so the plan uses the project's domain language. Read ADRs that govern the area you are touching, and check whether the proposed approach contradicts one. If it does, the ADR wins or the conflict becomes an open question for the user.

### 6. Map the touch set

List every module, file, and test the change will touch, with its path. Separate:

- **Edit**: files whose contents change.
- **Create**: new files.
- **Affected, unchanged**: callers, consumers, docs, or configs that must be checked but should not be edited.
- **Explicitly out of scope**: adjacent code you are deliberately leaving alone.

Name tests in the touch set too. A plan that names production files but not their tests is incomplete.

### 7. Propose the smallest viable approach

Choose one recommended approach and state why it is the smallest change that satisfies the acceptance criteria. Prefer extending an existing seam over adding a new abstraction. Mention one or two rejected alternatives only when the choice is consequential, and say what ruled them out. Do not add speculative generality, new dependencies, migrations, or public contract changes without flagging them as consequential. If the approach still looks larger than the problem, tell the human they can run `/minimal-change` in plan mode to audit it element by element. It is user-invoked, so do not call it with the Skill tool.

### 8. Name the seams and verification commands

For each seam the change will be tested at, state what it catches and what it misses. Map each acceptance criterion to at least one runnable command: a focused test, a typecheck or lint, an integration or end-to-end check, or a runtime invocation with expected output. Use commands that exist in the repo (check `AGENTS.md`, CI config, package scripts, or a Makefile). If a command does not exist yet, say so and treat adding it as part of the plan, not as a verified check.

## Output template

Present the plan with these headings, in this order:

```markdown
## Goal

One or two sentences: the change and the outcome it produces.

## Acceptance criteria

Numbered, quoted from the ticket or spec. Note any that are ambiguous.

## Current behaviour

What the code does today, grounded in files and tests you read. Include the
nearest analogous implementation and any caller that constrains the design.

## Touch set

- Edit: `path/to/module` (why)
- Create: `path/to/new_file` (why)
- Tests: `path/to/test` (what it proves)
- Affected, unchanged: `path/to/caller` (what must be checked)
- Out of scope: `path/to/adjacent` (why it stays untouched)

## Approach

The recommended smallest viable change, step by step. Note rejected
alternatives only where the choice is consequential.

## Seams and verification commands

| Acceptance criterion | Seam | Command | Proves |
| --- | --- | --- | --- |
| AC1 | ... | `...` | ... |

Each seam: what it catches and what it misses.

## Risks

What could break, what is hard to reverse, what is untested today. Mark each
as low, medium, or high and say how it will be detected.

## Out of scope

Work this plan deliberately does not do, and where it would go instead.

## Open questions

Decisions that need the user, with a recommended default and the consequence
of getting it wrong. Empty is fine, but say "none" rather than omitting it.
```

## Completion criterion

The plan is done only when all of these are true:

- [ ] Every module in the touch set is named by path, including tests.
- [ ] Every acceptance criterion maps to at least one verification command, or is explicitly marked as not yet verifiable with the reason.
- [ ] Every consequential choice (architecture, public contract, dependency, migration, security, scope) is either approved by the user or explicitly waived by them.
- [ ] No production or test files changed; the only new file is the plan document if the user asked for one.

If the user declines to approve or waive a consequential choice, leave it under open questions and stop. Do not start implementing around an unapproved decision.
