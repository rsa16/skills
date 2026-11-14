---
name: code-review
description: "Two-axis review: Standards (repo coding standards) and Spec (the originating issue, spec, or ticket criteria), run as parallel sub-agents with severity, evidence, and a merge recommendation. Use when reviewing a branch, PR, working tree, or changes since a ref."
---

Two-axis review of a change: committed range or working tree. **Standards** asks whether the code conforms to this repo's documented coding standards; **Spec** asks whether it faithfully implements the originating issue or spec.

Both axes run as **parallel sub-agents** so they don't pollute each other's context; this skill aggregates them. Never merge them into one ranked list.

If the tracker is missing, tell the user to run `/setup-skills`.

Track the phases with your harness's todo tool; a todo is not evidence.

## Modes

Infer the mode unless one is named.

- **Committed range**: a fixed point (commit, branch, tag, `main`, `HEAD~5`). Review `git diff <fixed-point>...HEAD` (three-dot, against the merge-base), plus `git log <fixed-point>..HEAD --oneline`.
- **Working tree**: uncommitted or staged changes with no fixed point. Read `git status --short`, `git diff`, and `git diff --cached`; if both diffs exist, review `git diff HEAD` as the combined change and say from the split diffs what is staged. Untracked files appear in neither: review them from the status output. Default for "review my changes".

A working-tree review is first-class: same contract, same report. State the mode used.

## Process

### 1. Pin the comparison

For a committed range, the user's fixed point wins; ask if missing. For a working tree, capture the status and both diffs.

Confirm the comparison resolves (`git rev-parse <fixed-point>`) and the diff is non-empty: a bad ref or empty diff fails here, not inside two sub-agents. An empty working tree is a clean review: say so and stop.

### 2. Build the evidence base

Do not trust the implementer's summary; it describes intent, not what the code does. The diff is the evidence.

Inspect:

- **The diff**: every hunk, including deleted code, configuration, fixtures, migrations, and generated files. Not only the interesting lines.
- **Callers and callees**: who calls it, what it calls, and any contract broken at either edge.
- **The tests**: those touching the changed behaviour, whether they exercise it, and what they deliberately do not cover.

Record the files and symbols inspected; the report names them.

**Generated tests are code under review.** Tests from an agent, codemod, or generator are not exempt. Check for tautological assertions, assertions that restate the implementation, weakened or deleted expectations, snapshot churn that hides a behaviour change, and nondeterminism. A test that cannot fail is a finding.

### 3. Identify the spec source

Find the originating spec, in this order:

1. Issue references in commit messages (`#123`, `Closes #45`, GitLab `!67`) from the tracker.
2. A path the user passed.
3. A spec file under `docs/`, `specs/`, or `.scratch/` matching the branch or feature.
4. The ticket's acceptance criteria when a spec is absent but the ticket states testable outcomes.

If none exists, the Spec axis still runs, reports that **conformance cannot be judged**, names the missing artifact (no spec, no acceptance criteria, or unobservable criteria), and reviews what it can against the stated intent. Never silently skip the axis.

### 4. Identify the standards sources

Search the repo for every file documenting how code should be written. When `CODING_STANDARDS.md` or `CONTRIBUTING.md` exists, it must be on the list.

On top of the repo's docs, the Standards axis always carries the [smell baseline](references/smell-baseline.md): fixed Fowler code smells that apply even when a repo documents nothing. Read it when the diff touches production code and no documented standard settles the design question. Two rules bind it:

- **The repo overrides.** A documented standard wins; where it endorses what the baseline flags, suppress the smell.
- **Always a judgement call.** Each smell is labelled a possibility, never a hard violation. Skip what tooling already enforces.

### 5. The finding contract

Every finding carries six fields:

- **Severity**: `blocker`, `major`, or `minor`. A blocker breaks correctness, security, or data safety and must be fixed before merge. A major is a real defect or contract risk to fix or explicitly accept before merge. A minor is worth fixing but does not block.
- **Location**: `file:line`, or a narrow range for a few adjacent lines. No finding without a location.
- **Defect**: what is wrong, in one or two sentences.
- **Failure scenario**: concrete inputs, state, or sequence that produces the wrong behaviour. "This could be cleaner" is not a failure scenario.
- **Why existing tests miss it**: the specific gap in coverage, assertion, or fixture that lets the defect pass. If tests would catch it, the finding is not real.
- **Correction**: the focused change that fixes the defect, not a rewrite of the module.

Report only actionable findings. Without a failure scenario and correction it is an observation: leave it out. A clean review is valid; "no findings" is complete for an axis. Never invent findings, pad the list, or promote style preferences to defects.

Within each axis order findings blocker, major, minor. Report every actionable finding; omit everything else.

### 6. Spawn both sub-agents in parallel

Issue both calls together, in the foreground, then aggregate. The [sub-agent briefs](references/subagent-briefs.md) contain the Standards sub-agent prompt and the Spec sub-agent prompt; each includes the finding contract from step 5 verbatim. If the harness cannot spawn sub-agents, run the axes sequentially and say so in the report; the structure and contract do not change.

### 7. Aggregate and report

Present the two reports under `## Standards` and `## Spec`, verbatim or lightly cleaned, ordered by severity. Do **not** merge or rerank across axes: a clean Standards axis must not hide a Spec failure.

Run the deterministic checks for the change yourself. When the ladder outgrows static checks, call the Skill tool with "verify-change". Never copy results quoted by the implementer.

Report all three:

- **Merge recommendation**: `merge`, `merge after fixing blockers` (or `merge after fixing blockers and majors`), or `do not merge`, with a one-line reason. It is the decision, not a winner across axes, and may name a blocker on either.
- **Checks actually executed**: each command run and its observed result, including failures and checks not run with the reason. Never claim a check that did not run; never present a planned check as evidence.
- **Remaining uncertainty**: what the review could not establish, such as runtime behaviour, external callers, a missing spec, a flaky test, or an unread file.

### 8. Delegate the other cognitive jobs

Security and runtime verification are separate passes with their own evidence rules, not a third axis; delegate.

- If the change touches authentication, authorization, input handling, secrets, data exposure, dependencies, or destructive operations, call the Skill tool with "security-review" and report its findings in a separate `## Security` section. Map severity: Critical or High is a blocker, Medium a major, Low a minor. A High cannot sit beside a `merge` verdict.
- If the change needs runtime, integration, or end-to-end proof, or the executed checks are only static, call the Skill tool with "verify-change" and include its verification matrix.
- If the Spec axis reports scope creep or the diff looks over-built, tell the human about `/minimal-change`, an element-by-element audit. It is user-invoked: do not call it with the Skill tool, and its absence is not a finding.

Both are model-invoked: call them directly. Their output feeds the recommendation and uncertainty; the two-axis structure stays intact.
