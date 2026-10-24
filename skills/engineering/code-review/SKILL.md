---
name: code-review
description: "Review a change along two axes: Standards (does the code follow this repo's documented coding standards?) and Spec (does the code match the originating issue/spec, or its ticket acceptance criteria?). Reviews a committed range or uncommitted and staged changes, runs both axes in parallel sub-agents, and reports findings with severity and evidence plus a merge recommendation. Use when the user wants to review a branch, a PR, work-in-progress changes, the working tree, or asks to \"review since X\"."
---

Two-axis review of a change, either a committed range or the working tree:

- **Standards**: does the code conform to this repo's documented coding standards?
- **Spec**: does the code faithfully implement the originating issue / spec?

Both axes run as **parallel sub-agents** so they don't pollute each other's context, then this skill aggregates their findings. When the harness cannot spawn sub-agents, run the two axes sequentially in separate passes and record in the final report that the axes were not isolated in parallel. The two-axis structure and the finding contract do not change.

The issue tracker should have been provided to you. If not, tell the user to run `/setup-skills`.

## Track the work

Open a todo list before step 1, using the harness's todo tool (OpenCode: `todowrite`; Claude Code: `TodoWrite`; Codex: `update_plan`): one item for pinning the comparison, one for the evidence base, one for each sub-agent axis, one for aggregation, and one for any delegated security or verification pass. Keep exactly one item `in_progress`, and mark an item `completed` only when its output exists (the resolved ref, the inspected files, the returned axis report), not when it is dispatched.

The list is a session aid, not the review. The report with its severity, merge recommendation, and executed checks is the deliverable; a `completed` item is not a finding and not a check that ran.

## Modes

Pick the mode before anything else. The user may name one explicitly; otherwise infer it.

- **Committed range**: the user names a fixed point (a commit SHA, branch name, tag, `main`, `HEAD~5`, etc.). Review `git diff <fixed-point>...HEAD` (three-dot, so the comparison is against the merge-base), plus the commits via `git log <fixed-point>..HEAD --oneline`.
- **Working tree**: review uncommitted or staged changes that have no fixed point yet. Read `git status --short`, the unstaged diff (`git diff`), and the staged diff (`git diff --cached`). If both exist, review `git diff HEAD` as the combined change a commit would contain, and use the split diffs to say which changes are staged. Untracked files appear in neither diff: read them from the status output and review them as part of the change. This is the default when the user says "review my changes" without naming a ref.

A working-tree review is a first-class review, not a pre-check. Apply the same finding contract, the same two axes, and the same final report. State which mode was used in the report.

## Process

### 1. Pin the comparison

For a committed range, whatever the user said is the fixed point. If they didn't specify one and clearly mean a branch or PR, ask for it.

For a working tree, capture the status and both diffs, and note whether the tree is clean apart from what is being reviewed.

Before going further, confirm the comparison resolves (`git rev-parse <fixed-point>` for a committed range) and the diff is non-empty. A bad ref or empty diff should fail here, not inside two parallel sub-agents. An empty working tree is a clean review: say there are no changes to review and stop.

### 2. Build the evidence base

Do not trust the implementer's summary. Commit messages, PR descriptions, ticket comments, and handoff notes describe intent, not what the code does. The diff is the evidence.

Before spawning the sub-agents, inspect:

- **The diff**: every hunk, including deleted code and changes to configuration, fixtures, migrations, and generated files. Do not review only the lines that look interesting.
- **Callers and callees**: who calls the changed code, what it calls, and whether the change breaks a contract at either edge.
- **The tests**: the tests touching the changed behaviour, whether they exercise the claimed behaviour, and what they deliberately do not cover.

Record the files and symbols you inspected so the final report can name what the review was grounded in.

**Generated tests are code under review.** Tests produced by an agent, a codemod, or a generator are not exempt because a tool wrote them. Check them for tautological assertions, assertions that merely restate the implementation, weakened or deleted expectations, snapshot churn that hides a behaviour change, and nondeterminism. A generated test that cannot fail is a finding.

### 3. Identify the spec source

Look for the originating spec, in this order:

1. Issue references in the commit messages (`#123`, `Closes #45`, GitLab `!67`, etc.), fetched via the workflow in the tracker doc.
2. A path the user passed as an argument.
3. A spec file under `docs/`, `specs/`, or `.scratch/` matching the branch name or feature.
4. The originating ticket's acceptance criteria, when a spec is absent but the ticket states testable outcomes.

If none of these exists, the Spec axis still runs. It reports that **conformance cannot be judged**, names the artifact that is missing (no spec, no acceptance criteria, or criteria that are not observable), and reviews what it can against the stated intent. It must never silently skip the axis: a missing Spec verdict is itself a result the reader needs.

### 4. Identify the standards sources

Search the repo for every file that documents how code should be written. When `CODING_STANDARDS.md` or `CONTRIBUTING.md` exists, it must be on the list.

On top of whatever the repo documents, the Standards axis always carries the **smell baseline** below: a fixed set of Fowler code smells (_Refactoring_, ch.3) that applies even when a repo documents nothing. Two rules bind it:

- **The repo overrides.** A documented repo standard always wins; where it endorses something the baseline would flag, suppress the smell.
- **Always a judgement call.** Each smell is a labelled heuristic ("possible Feature Envy"), never a hard violation. Like any standard here, skip anything tooling already enforces.

Each smell reads *what it is* → *how to fix*; match it against the diff:

- **Mysterious Name**: a function, variable, or type whose name doesn't reveal what it does or holds. → rename it; if no honest name comes, the design's murky.
- **Duplicated Code**: the same logic shape appears in more than one hunk or file in the change. → extract the shared shape, call it from both.
- **Feature Envy**: a method that reaches into another object's data more than its own. → move the method onto the data it envies.
- **Data Clumps**: the same few fields or params keep travelling together (a type wanting to be born). → bundle them into one type, pass that.
- **Primitive Obsession**: a primitive or string standing in for a domain concept that deserves its own type. → give the concept its own small type.
- **Repeated Switches**: the same `switch`/`if`-cascade on the same type recurs across the change. → replace with polymorphism, or one map both sites share.
- **Shotgun Surgery**: one logical change forces scattered edits across many files in the diff. → gather what changes together into one module.
- **Divergent Change**: one file or module is edited for several unrelated reasons. → split so each module changes for one reason.
- **Speculative Generality**: abstraction, parameters, or hooks added for needs the spec doesn't have. → delete it; inline back until a real need shows.
- **Message Chains**: long `a.b().c().d()` navigation the caller shouldn't depend on. → hide the walk behind one method on the first object.
- **Middle Man**: a class or function that mostly just delegates onward. → cut it, call the real target direct.
- **Refused Bequest**: a subclass or implementer that ignores or overrides most of what it inherits. → drop the inheritance, use composition.

### 5. The finding contract

Every finding on either axis carries all six fields:

- **Severity**: `blocker`, `major`, or `minor`. A blocker breaks correctness, security, or data safety and must be fixed before merge. A major is a real defect or contract risk that should be fixed or explicitly accepted before merge. A minor is worth fixing but does not block merge.
- **Location**: `file:line`, or a narrow range when the defect spans a few adjacent lines. No finding without a location.
- **Defect**: what is wrong, in one or two sentences.
- **Failure scenario**: concrete inputs, state, or sequence that produces the wrong behaviour. "This could be cleaner" is not a failure scenario.
- **Why existing tests miss it**: the specific gap in coverage, assertion, or fixture that lets the defect pass. If tests would catch it, the finding is not real.
- **Correction**: the focused change that fixes the defect, not a rewrite of the module.

Report only actionable findings. If you cannot state a failure scenario and a correction, it is an observation, not a finding: leave it out. A clean review is valid, and "no findings" is a complete result for an axis. Never invent findings, pad the list, or promote style preferences to defects to appear thorough. That destroys the signal the review exists to provide.

Prioritise by severity. Findings are ordered blocker, then major, then minor, within each axis. There is no word cap: report every actionable finding and omit everything that is not one.

Both briefs carry this contract in full, plus the evidence rules above.

### 6. Spawn both sub-agents in parallel

Use parallel sub-agents when the harness supports them: issue both calls together, in the foreground, and aggregate the reports they return. When the harness cannot spawn sub-agents, run the two axes sequentially in separate passes instead.

**Standards sub-agent prompt** should include:

- The mode, the diff command (or working-tree diff commands), and the commit list.
- The list of standards-source files you found in step 4, **plus the smell baseline from step 4** pasted in full (the sub-agent has no other access to it).
- The finding contract from step 5, including the six fields, the severity definitions, the actionable-only rule, the no-invention rule, and the generated-tests rule.
- The evidence rules from step 2: inspect the diff, callers, and tests; do not trust the implementer's summary.
- The brief: "Report, per finding, (a) every place the diff violates a documented standard: cite the standard (file + the rule); and (b) any baseline smell you spot: name it and quote the hunk. Distinguish hard violations from judgement calls: documented-standard breaches can be hard, but baseline smells are always judgement calls, and a documented repo standard overrides the baseline. Skip anything tooling enforces. Give severity, file and line or a narrow range, the defect, a concrete failure scenario, why existing tests miss it, and a focused correction. Report only actionable findings; if there are none, say so. Do not invent findings. Order findings by severity."

**Spec sub-agent prompt** should include:

- The mode, the diff command (or working-tree diff commands), and the commit list.
- The path or fetched contents of the spec, or the ticket acceptance criteria when no spec exists.
- The finding contract from step 5, including the six fields, the severity definitions, the actionable-only rule, the no-invention rule, and the generated-tests rule.
- The evidence rules from step 2: inspect the diff, callers, and tests; do not trust the implementer's summary.
- The brief: "Report: (a) requirements the spec or acceptance criteria asked for that are missing or partial; (b) behaviour in the diff that wasn't asked for (scope creep); (c) requirements that look implemented but where the implementation looks wrong. Quote the spec or ticket line for each finding. Give severity, file and line or a narrow range, the defect, a concrete failure scenario, why existing tests miss it, and a focused correction. Report only actionable findings; if there are none, say so. Do not invent findings. Order findings by severity. If no spec or acceptance criteria exist, state that conformance cannot be judged and name what is missing; do not omit the axis."

If no spec and no acceptance criteria exist, the Spec sub-agent still runs and returns the explicit "cannot be judged" verdict.

### 7. Aggregate and report

Present the two reports under `## Standards` and `## Spec` headings, verbatim or lightly cleaned. Order the findings within each axis by severity. Do **not** merge findings across axes or rerank them into one list, because the two axes are deliberately separate (see _Why two axes_).

Run the deterministic checks relevant to the change yourself. When the ladder is longer than static checks, call the Skill tool with "verify-change". Do not copy results quoted by the implementer.

End with a report that makes the decision explicit:

- **Merge recommendation**: one of `merge`, `merge after fixing blockers` (or `merge after fixing blockers and majors`), or `do not merge`, with a one-line reason. The recommendation is the decision, not a winner across axes; it can name a blocker on either axis.
- **Checks actually executed**: each command that was run and its observed result, including failures and checks that were not run with the reason. Never claim a check that did not run, and never present a planned check as evidence.
- **Remaining uncertainty**: what the review could not establish, such as behaviour that needs a running system, callers outside the repository, a missing spec, a flaky test, or a file that was not inspected.

Keep the summary short if the axes are clean, but do not omit any of the three parts.

### 8. Delegate the other cognitive jobs

Security and runtime verification are not a third axis. They are separate passes with their own evidence rules, and this skill points at them rather than reimplementing them.

- If the change touches authentication, authorization, input handling, secrets, data exposure, dependencies, or destructive operations, call the Skill tool with "security-review" and include its findings as a separate `## Security` section. Map its severity scale onto this review's own: Critical or High becomes a blocker, Medium a major, Low a minor. Security findings feed the merge recommendation, so a High cannot sit beside a `merge` verdict.
- If the change needs runtime, integration, or end-to-end proof, or the checks actually executed are only static, call the Skill tool with "verify-change" and include its verification matrix in the report.
- If the Spec axis reports scope creep, or the diff looks over-built, tell the human they can run `/minimal-change` for an element-by-element audit. It is user-invoked, so do not call it with the Skill tool and do not treat its absence as a finding.

Both `security-review` and `verify-change` are model-invoked, so call them directly. Their output feeds the merge recommendation and remaining uncertainty, but the two-axis structure stays intact.

## Why two axes

A change can pass one axis and fail the other:

- Code that follows every standard but implements the wrong thing → **Standards pass, Spec fail.**
- Code that does exactly what the issue asked but breaks the project's conventions → **Spec pass, Standards fail.**

Reporting them separately stops one axis from masking the other. The merge recommendation is taken after both, and after any delegated security and verification passes, so a clean Standards axis cannot hide a Spec failure or an unverified runtime path.
