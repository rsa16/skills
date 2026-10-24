---
name: minimal-change
description: Audit a change or plan for bloat: prove every element is needed, or cut it.
disable-model-invocation: true
---

# Minimal Change

An implementation is minimal when every element it adds earns its place against an acceptance criterion, and nothing survives only because it seemed useful at the time. This skill audits that claim instead of trusting it.

It is deliberately expensive. Run it when a change feels bigger than the problem, before a large PR, or before committing to a plan you suspect is over-built. It is not a general review: `code-review` covers correctness, standards, and cheap scope-creep checks. This skill goes element by element and demands evidence for each one.

**Minimal does not mean small.** Priority order:

1. **Scope**: the fewest behaviours that satisfy the criteria. This is the verdict.
2. **Surface**: the fewest new concepts, seams, dependencies, config keys, flags, and public API.
3. **Diff size**: a signal, never a target. A wider edit inside an existing module is usually better than a narrow edit that adds a concept.

## Track the work

Open a todo list before step 1, using the harness's todo tool (OpenCode: `todowrite`; Claude Code: `TodoWrite`; Codex: `update_plan`): one item per process step, plus one for the approval gate and one for the handoff brief. Keep exactly one item `in_progress`, and mark an item `completed` only when its output exists (the pinned target, the trace, the ledger, the ranked cuts, the accepted brief), not when you start it.

The list is a session aid, never the deliverable. The report is the deliverable. A completed todo is not a finding and not evidence.

## Terms

- **Element**: one added or changed unit a reader has to accept: a symbol, file, dependency, config key, flag, code path, migration, or public API entry. Not an individual line.
- **Requirement trace**: each acceptance criterion mapped to the elements that serve it, and to the evidence that it is met.
- **Element ledger**: every element mapped to the criterion it serves, or marked unserved.
- **Cut**: a proposed removal backed by evidence. Distinct from an **observation**, which is a suspicion with no evidence yet.
- **Requirement challenge**: a proposal to drop or change a criterion. Addressed to the spec owner, never to the author, and never part of the cut list.
- **Viability floor**: the non-functional conditions outside the criteria: the change builds, its tests pass, it does not open a security hole or lose data.
- **Provisional verdict**: the verdict when no spec or acceptance criteria exist and intent had to be reconstructed.

## Modes

Pick the mode first.

- **Change mode** (default): audit a finished change. Use `git diff <fixed-point>...HEAD`, or for uncommitted work `git diff HEAD` plus untracked files. State which base you used.
- **Plan mode**: audit a plan, spec, or proposed approach before code exists. Elements are the concepts, dependencies, files, config, and public surface the plan proposes to add. Cuts are planned cuts, and evidence is limited to the trace and a search for an existing equivalent.

If the target does not resolve, or the change is empty, stop and say so. Do not audit an assumed change.

## Process

### 1. Pin the target and the spec

Resolve the comparison and record it. Then find the acceptance criteria, in this order: the issue or ticket linked from the commits, a spec the user named, a spec under `docs/` or `specs/`, or the ticket's stated outcomes.

Do not trust the commit message, PR body, or author summary as the spec. They describe intent; the criteria are what the change is measured against.

If none exists, reconstruct the minimal intent from the diff, tests, and any ticket comment, and label the verdict **provisional** for the rest of the report. Never silently audit against a spec you invented as if it were real.

### 2. Build the requirement trace

List every acceptance criterion, one row each: the criterion, the elements that serve it, and the evidence it is met. A criterion with no element is a gap, not a cut. Report it and continue.

### 3. Build the element ledger

Inspect every hunk, including deleted code, configuration, fixtures, migrations, and generated files. For each element, write:

- what it is and where it lives;
- the criterion it serves, or **unserved**;
- its disposition: **keep**, **simplify**, or **candidate cut**;
- the evidence for that disposition, under step 4.

Classify unserved or weakly served elements with this closed taxonomy. Use **unclassified** when nothing fits; do not force a category.

| Kind | What it looks like |
| --- | --- |
| Speculative generality | An abstraction with one caller, an extension point or plugin hook nobody asked for, a config knob with one value |
| Duplicate path | A second implementation of something the repo already has |
| Scope creep | Behaviour no criterion asks for |
| Dead surface | Unreachable code, an unused export, a flag that is never read |
| Unused dependency | A library, config key, or environment variable with no reader in the change |
| Needless indirection | A pass-through wrapper, an interface with one implementation and no second case in sight |
| Premature optimisation | Caching, pooling, batching, or async plumbing with no measured need |
| Test-only production surface | Production API that exists only to make a test possible, where a seam would do |

Scale rule: a full ledger is honest up to roughly 40 elements. Above that, group by taxonomy and keep the ledger to the consequential elements. Either way, the boundary statement in the report must name what was grouped or not examined.

### 4. Require evidence for every cut

A cut without evidence is an observation, not a cut. Three tiers are available:

- **Spec trace**: no acceptance criterion or stated intent names this element. Quote the criterion list.
- **Repository search**: no caller, reader, import, or test depends on it. Record the exact search or command and its zero or relevant result.
- **Deletion experiment**: remove the element in a separate worktree or a scratch copy, run the change's checks, and record that they stay green.

Use the spec trace or a repository search for every cut. The deletion experiment is optional and reserved for high-stakes cuts where both are inconclusive. Run it outside the tree under audit, name the worktree or copy, and record the commands and observed results. Never mask an experiment as proof you did not run.

This skill is read-only. Do not edit the change, do not stage anything, and do not commit. The only writes allowed are the report and the optional throwaway worktree.

### 5. Establish the viability floor

Consume, do not re-run. If `/verify-change` produced a matrix, use it. If `/security-review` ran, use its findings. If the change touches a security-sensitive surface and no security review exists, or the verification matrix is missing, mark viability **unproven** and name the missing evidence. Never present a scope verdict as a ship verdict.

### 6. Rank the cuts

Rank by saving times confidence, divided by removal risk. Each cut carries:

- an id;
- the element and its location;
- the evidence tier and the exact command or quote;
- what disappears if the cut lands (concept, file, dependency, diff size);
- the risk of removing it, and the criterion that would notice;
- the verification command that should stay green after the cut.

Cap the ranked list at 10. Everything below the line goes in **observations**, ordered by likelihood, with no disposition and no approval needed. A long list of weak cuts is itself bloat.

### 7. Separate the requirement challenges

When the real problem is a criterion, not its implementation, write it under **requirement challenges**: the criterion, why it may be unnecessary, the cost of keeping it, and who can decide. Do not put it in the cut list and do not act on it. The author cannot drop a requirement.

### 8. Report, then wait

Emit the report in this shape:

```markdown
## Frame
Target and base; mode; spec source; provisional or not; verification evidence consumed.

## Requirement trace
| Criterion | Elements | Met? | Evidence |

## Element ledger
| Element | Kind | Serves | Disposition | Evidence |

## Cuts (ranked, max 10)
### C1 - <what goes>
Location, evidence tier and exact evidence, saving, risk, post-cut check.

## Observations
Suspicions below the cut line, with why they are not cuts.

## Requirement challenges
Criterion, case for dropping, decider.

## Viability floor
Evidence consumed, gaps, proven or unproven.

## Boundary
What was grouped, skipped, or could not be examined.

## Verdict
**minimal** | **trim** | **over-built** (plus **provisional** when applicable), one sentence of justification.
```

Verdict meanings:

- **minimal**: every element serves a criterion or the floor, and the surface is no larger than the problem.
- **trim**: real cuts exist, and the change remains viable after they land.
- **over-built**: the cuts are structural, or removing them puts viability or the design itself in question.

When the cut list is non-empty, end with: "Reply with the cut ids you accept, or `none`." Do not hand off cuts that were not accepted.

### 9. Emit the handoff brief

After the human answers, produce only the accepted cuts as a brief that another agent or person can execute without re-reading the report:

```markdown
## Accepted cuts
- C1: remove <element> from <path>. Evidence: <tier and result>.
- C2: ...

## Keep
Elements the audit justified that a reviewer might otherwise delete.

## Verify after the cuts
Exact commands and the expected result. Include the checks that would catch a wrong cut.

## Out of scope
Observations, requirement challenges, and anything grouped or unexamined.
```

If the cut list was empty, skip the approval gate and say the change is minimal. If the human accepts none of the cuts, stop without a brief and leave the report as the record. Do not manufacture a handoff.

## Rules

1. **Every element gets a disposition.** Silence is how bloat survives.
2. **No cut without evidence.** Taste is an observation.
3. **Line count is not a goal.** Prefer one new concept over three new files, and a wider edit inside an existing seam over a new seam.
4. **Do not invent findings.** If the change is minimal, say so and stop.
5. **Do not audit the author's explanation.** Audit the artifact.
6. **The report is not the work.** The accepted brief is the handoff; an unaccepted cut is not a decision.
7. **Audit this skill too.** If the ledger, taxonomy, or report is bigger than the change warrants, scale it down rather than filling the template.
