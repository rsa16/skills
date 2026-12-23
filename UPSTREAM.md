# Upstream provenance

Every skill here started as a copy of [`mattpocock/skills`](https://github.com/mattpocock/skills), MIT licensed, Copyright (c) 2026 Matt Pocock. This file records which copy is which, so a sync never quietly throws away local edits.

**Last synced from upstream:** `5beb35b040e3de97e54fa9e386d7e42d15c295c2` (2026-10-19)

## The two classes

| Class | Rule |
| --- | --- |
| **vendored** | Untouched upstream files. Safe to overwrite wholesale. |
| **forked** | Started from upstream, now diverged. Upstream is reference only. Never overwrite; diff and hand-apply if you care about the change. |

Anything not listed as forked is vendored.

## Forked paths

| Path | Why it diverged |
| --- | --- |
| `skills/engineering/ask-skills/` | Upstream `ask-matt`. Renamed, de-branded, and extended with the beta and one-off skills that upstream's router does not cover. |
| `skills/engineering/setup-skills/` | Upstream `setup-matt-pocock-skills`. Renamed, de-branded, and narrowed to repo-context scope: issue tracker, triage labels, and domain docs, with harness work pointed at `setup-harness` before the smoke test. Seeds `docs/domain.md` plus the "Respect the domain rules" consumer rule, and runs an existing check command without creating harness instructions. |
| `skills/engineering/code-review/` | Evidence discipline, severity and merge recommendation, working-tree mode, missing-spec fallback. |
| `skills/engineering/implement/` | Rewritten as the orchestrator: investigation, planning, TDD, verification, review, reporting, and stop conditions. |
| `skills/engineering/implement-spec/` | Safe concurrency, touch-set map, per-ticket verification, progress record, human approval gate. |
| `skills/engineering/to-spec/` | Verifiable outcomes, non-functional/security/migration/verification/rollback template. |
| `skills/engineering/to-tickets/` | Verification, definition of done, risk, touch set, stop conditions. |
| `skills/engineering/triage/` | Skill-id rename plus severity and priority, security-sensitive routing, a definition of ready, and richer agent briefs. |
| `skills/engineering/wayfinder/` | Skill-id rename plus a human approval gate, charting budget, stop condition, and risk register. |
| `skills/engineering/tdd/` | Resolves the refactor contradiction and adds test-integrity rules. |
| `skills/engineering/codebase-design/` | Explicit contracts, one-way dependency direction, and a god-module guard on top of the deep-module vocabulary. |
| `skills/engineering/code-readability/` | New local skill with no upstream counterpart; never overwrite from upstream. |
| `skills/engineering/domain-modeling/` | `docs/domain.md` for invariants and business rules, kept separate from the vocabulary-only `GLOSSARY.md`. |
| `skills/engineering/plan-change/` | Todo-list discipline over the planning steps, and a note that session todos do not break the read-only rule. |
| `skills/engineering/verify-change/` | Todo-list discipline mapped to the verification ladder and its matrix. |
| `skills/engineering/diagnosing-bugs/` | Todo-list discipline across the diagnosis phases and the hypotheses under test. |
| `skills/engineering/security-review/` | Todo-list discipline across the process steps and checklist areas. |
| `skills/engineering/setup-harness/` | Todo-list discipline across the process steps and harness surfaces. |
| `skills/engineering/minimal-change/` | Body cut to the context-economy budget; terms, taxonomy, and report template offloaded to `references/`. |
| `skills/engineering/pr/` | Checks with observed results, how to review, rollback, security, and scope sections. |
| `skills/engineering/research/` | Source hierarchy, citation rule, confidence, conflict handling, negative findings, redaction, stop condition, and output template. |
| `skills/engineering/retro/` | Session metrics, proof that a proposed guardrail fails on the old mistake, action items with an owner and date, and follow-up. |
| `skills/productivity/handoff/` | Durable ten-section template: goal and state, decisions, failed attempts, open questions, artifacts by reference, commands, verification, next steps, suggested skills, redactions. |
| `skills/engineering/README.md` | Rewritten first line and updated Phase 3 summaries, keeps the upstream skill list. |
| `skills/productivity/README.md` | Updated the `handoff` summary line to match the durable template. |
| `skills/misc/README.md` | Reworded promotion note. |
| `skills/misc/setup-pre-commit/` | Fast staged-file hook, formatter detection, and CI secret and dependency checks. |
| `.agents/invocation.md` | Skill-id rename only. |

Only `.agents/invocation.md` is a mechanical rename: the only difference is the `setup-matt-pocock-skills` and `ask-matt` strings. `scripts/upstream-ids.sh` re-applies that rewrite, so that path can be treated as vendored during a sync. The other forked paths above carry substantive divergence and must be hand-ported.

## Syncing

```bash
./scripts/sync-upstream.sh          # diffstat against upstream, nothing touched
```

Then take the vendored paths worth having:

```bash
git checkout upstream/main -- skills/engineering/diagnosing-bugs
./scripts/upstream-ids.sh           # re-apply the local renames, no-op if none
git add -A && git commit -m "chore: sync diagnosing-bugs from upstream <sha>"
```

If upstream changes a forked path, read the diff instead:

```bash
git diff HEAD:skills/engineering/ask-skills/SKILL.md \
         upstream/main:skills/engineering/ask-matt/SKILL.md
```

and port across only what still makes sense. `ask-skills` will diverge permanently: it describes this repo's set, not upstream's.

Update the SHA at the top of this file when you sync.
