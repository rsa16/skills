---
name: code-readability
description: "Refactor existing code for human readability and maintainability without changing behavior. Use when the user asks to clean up a change, file, or codebase, mentions readability, naming, comments, draft residue, or maintainability, or when code reads like a draft."
---

Reshape existing code so a reader understands it faster and can change it safely, without changing what it does. Readability is the lens; code-level maintainability follows from entries such as duplication, change coupling, unused surface, speculative generality, and draft debris. The rubric reference owns the 23 code-level heuristics; this skill owns the target modes, finding contract, approval gate, and apply loop.

Scope is code-level readability and maintainability. Module boundaries, interfaces, seams, dependency direction, and architecture-level maintainability belong to `codebase-design` and `/improve-codebase-architecture`. Bugs, behavior changes, security, and spec conformance belong to other skills: note them and hand off.

Track the phases with your harness's todo tool; a todo is not evidence.

## Modes

Infer the mode from what the user names; ask only when ambiguous.

- **change**: a diff, commit, or range. Read the changed files in full plus callers, callees, tests, and referenced helpers.
- **file or area**: a named path or module. Read every target file in full plus the context a reader needs.
- **codebase sweep**: a named directory or high-churn area across the repo. Never an unbounded repo walk.

## Process

### 1. Load the rubric and conventions

Read [references/rubric.md](references/rubric.md). Check the repository's documented conventions, formatter, linter, and test setup. A documented convention overrides a heuristic; tooling-enforced items are skipped and listed under tooling gaps, never hand-fixed.

### 2. Scan and collect candidates

Read the full target, not just hunks. For a large area or sweep, partition into slices and run read-only sub-agents over them. Sub-agents never edit; if the harness cannot spawn sub-agents, run slices sequentially and say so.

Check each candidate against the rubric and the conventions. Anything already owned by tooling or a documented convention is suppressed.

### 3. Write the findings report

Each finding carries five fields:

1. **Location**: `file:line` or a narrow range.
2. **Rubric entry**: the named entry from the rubric.
3. **Reading obstacle**: what concretely slows a reader.
4. **Clearer alternative**: the shape that reads more clearly.
5. **Proposed step**: the named refactoring step that gets there.

A candidate without location, reading obstacle, and clearer alternative is an observation and is dropped. If behavior preservation is uncertain, mark a risk field. On a dirty target, record the uncommitted baseline in the report and tag draft-residue findings with a confirm-intent risk so the human settles whether the placeholder is in progress. No severity tiers; order by reading impact, main-path confusion first, nitpicks last.

Keep two side lists in the report:

- **Tooling gaps / convention conflicts**: anything skipped because a formatter, linter, or documented standard owns it.
- **Not fixed here**: bugs and behavior changes found during the scan, each with the owning next action.

Findings that would change an interface, seam, module boundary, or dependency direction go to the handoff list instead of the editable list: call the Skill tool with "codebase-design" for vocabulary, and point the human at `/improve-codebase-architecture` or `/minimal-change` as appropriate.

### 4. Approval gate

Present the full findings list and wait. No file is edited until the human explicitly approves all, a subset, or none. The human may reject any finding without justification. If the human cancels or gives no answer, stop.

A read-only pass (report only) is valid whenever the human asks for it.

### 5. Apply approved findings

Establish the safety net first: record working tree state and run the repository's checks and relevant tests for a baseline. When checks or runtime proof are non-trivial, call the Skill tool with "verify-change" instead of restating its ladder. If behavior is not covered, write characterization tests that pin current behavior, label them as characterization tests, and keep any current bug pinned rather than fixed. If cheap characterization is impossible, drop that finding and say why.

When the repo has no checks or tests, say so in the report, run whatever syntax check exists, prefer findings whose behavior risk is none, and list manual verification steps instead of claiming a green loop.

Apply one approved finding at a time with the smallest named refactoring:

1. Make the change.
2. Run the checks and the tests touching the changed code.
3. A red step is reverted, never patched forward. After two consecutive reverts, stop and report.
4. If carrying out the finding needs a materially different change than described, stop and re-ask.

Do not commit unless asked. Do not fix behavior in this pass.

### 6. Close out

Run the repository checks and full test suite at the end. Done means every approved finding is applied with a passing verification, reverted, or explicitly dropped, and the final checks pass.

Report: applied changes with the check result after each, approved but not applied items, characterization tests added, the not-fixed behavior list, tooling gaps, and remaining uncertainty. Zero findings is a complete, valid result.

## Boundaries

- Active red-green loop cleanup belongs to `tdd`; do not run inside an active TDD loop.
- Scope cuts belong to `minimal-change` (point the human at it). For architecture vocabulary, call the Skill tool with "codebase-design"; point the human at `/improve-codebase-architecture` for architecture passes.
- Correctness, security, and spec conformance belong to `code-review`, `security-review`, and the spec.
- Formatter and linter own mechanical formatting, quotes, semicolons, import order, and whitespace.
