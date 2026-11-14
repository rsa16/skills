---
name: minimal-change
description: Audit a change or plan element by element, prove each one is needed, and cut what is not.
disable-model-invocation: true
---

# Minimal Change

An implementation is minimal when every element it adds earns its place against an acceptance criterion, and nothing survives only because it seemed useful at the time. This skill audits that claim instead of trusting it.

Run it when a change feels bigger than the problem, before a large PR, or before committing to a plan you suspect is over-built. It is not a general review: `code-review` covers correctness, standards, and cheap scope-creep checks. This skill goes element by element and demands evidence for each one.

**Minimal does not mean small.** Priority order:

1. **Scope**: the fewest behaviours that satisfy the criteria. This is the verdict.
2. **Surface**: the fewest new concepts, seams, dependencies, config keys, flags, and public API.
3. **Diff size**: a signal, never a target. A wider edit inside an existing module is usually better than a narrow edit that adds a concept.

Track the phases with your harness's todo tool; a todo is not evidence.

## Terms

Read [terms.md](references/terms.md) once before starting when a term below is ambiguous: element versus line, cut versus observation, trace versus ledger.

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

### 2. Trace the requirements and the elements

Build the requirement trace: one row per acceptance criterion with the elements that serve it and the evidence it is met. A criterion with no element is a gap, not a cut. Report it and continue.

Build the element ledger over every hunk, including deleted code, configuration, fixtures, migrations, and generated files. Each element gets what it is and where it lives, the criterion it serves or **unserved**, a disposition of **keep**, **simplify**, or **candidate cut**, and the evidence for that disposition.

When an element is unserved or weakly served, classify it with the closed taxonomy in [taxonomy.md](references/taxonomy.md), which also carries the scaling rule for large ledgers. Use **unclassified** when nothing fits; do not force a category.

### 3. Require evidence for every cut

A cut without evidence is an observation, not a cut. Three tiers are available:

- **Spec trace**: no acceptance criterion or stated intent names this element. Quote the criterion list.
- **Repository search**: no caller, reader, import, or test depends on it. Record the exact search or command and its zero or relevant result.
- **Deletion experiment**: remove the element in a separate worktree or a scratch copy, run the change's checks, and record that they stay green.

Use the spec trace or a repository search for every cut. The deletion experiment is optional and reserved for high-stakes cuts where both are inconclusive. Run it outside the tree under audit, name the worktree or copy, and record the commands and observed results. Never mask an experiment as proof you did not run.

This skill is read-only. Do not edit the change, do not stage anything, and do not commit. The only writes allowed are the report and the optional throwaway worktree.

### 4. Establish the viability floor

Consume, do not re-run. If `/verify-change` produced a matrix, use it. If `/security-review` ran, use its findings. If the change touches a security-sensitive surface and no security review exists, or the verification matrix is missing, mark viability **unproven** and name the missing evidence. Never present a scope verdict as a ship verdict.

### 5. Rank the cuts, up to 10

Rank by saving times confidence, divided by removal risk. Each cut carries an id, the element and its location, the evidence tier and exact command or quote, what disappears if the cut lands, the risk of removing it and the criterion that would notice, and the verification command that should stay green after the cut.

Cap the ranked list at 10. Everything below the line goes in **observations**, ordered by likelihood, with no disposition and no approval needed. A long list of weak cuts is itself bloat.

### 6. Separate the requirement challenges

When the real problem is a criterion, not its implementation, write it under **requirement challenges**: the criterion, why it may be unnecessary, the cost of keeping it, and who can decide. Do not put it in the cut list and do not act on it. The author cannot drop a requirement.

### 7. Report, then wait

Open [report-template.md](references/report-template.md) when you start writing the report; it carries the frame, trace, ledger, ranked cuts, observations, requirement challenges, viability floor, boundary, and verdict sections.

Verdict meanings:

- **minimal**: every element serves a criterion or the floor, and the surface is no larger than the problem.
- **trim**: real cuts exist, and the change remains viable after they land.
- **over-built**: the cuts are structural, or removing them puts viability or the design itself in question.

Add **provisional** when no real spec existed. When the cut list is non-empty, end with: "Reply with the cut ids you accept, or `none`." The accepted-cut list is the handoff: it is the whole brief. Do not hand off cuts that were not accepted and do not manufacture a handoff. If the cut list was empty, skip the approval gate and say the change is minimal. If the human accepts none of the cuts, stop and leave the report as the record.

## Rules

1. **Every element gets a disposition.** Silence is how bloat survives.
2. **No cut without evidence.** Taste is an observation.
3. **Line count is not a goal.** Prefer one new concept over three new files, and a wider edit inside an existing seam over a new seam.
4. **Do not invent findings.** If the change is minimal, say so and stop.
5. **Do not audit the author's explanation.** Audit the artifact.
6. **The report is not the work.** The accepted-cut list is the handoff; an unaccepted cut is not a decision.
7. **Audit this skill too.** If the ledger, taxonomy, or report is bigger than the change warrants, scale it down rather than filling the template.
