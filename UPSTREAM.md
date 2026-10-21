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
| `skills/engineering/setup-skills/` | Upstream `setup-matt-pocock-skills`. Renamed and de-branded. |
| `skills/engineering/code-review/` | Skill-id rename only. |
| `skills/engineering/implement/` | Rewritten as the orchestrator: investigation, planning, TDD, verification, review, reporting, and stop conditions. |
| `skills/engineering/implement-spec/` | Skill-id rename only. |
| `skills/engineering/to-spec/` | Skill-id rename only. |
| `skills/engineering/to-tickets/` | Skill-id rename only. |
| `skills/engineering/triage/` | Skill-id rename only. |
| `skills/engineering/wayfinder/` | Skill-id rename only. |
| `skills/engineering/tdd/` | Resolves the refactor contradiction and adds test-integrity rules. |
| `skills/engineering/README.md` | Rewritten first line, keeps the upstream skill list. |
| `skills/misc/README.md` | Reworded promotion note. |
| `skills/misc/setup-pre-commit/` | Fast staged-file hook, formatter detection, and CI secret and dependency checks. |
| `.agents/invocation.md` | Skill-id rename only. |

The six "skill-id rename only" skills are mechanical: the only difference is the `setup-matt-pocock-skills` and `ask-matt` strings. `scripts/upstream-ids.sh` re-applies that rewrite, so they can be treated as vendored during a sync.

## Syncing

```bash
./scripts/sync-upstream.sh          # diffstat against upstream, nothing touched
```

Then take the vendored paths worth having:

```bash
git checkout upstream/main -- skills/engineering/tdd
./scripts/upstream-ids.sh           # re-apply the local renames, no-op if none
git add -A && git commit -m "chore: sync tdd from upstream <sha>"
```

If upstream changes a forked path, read the diff instead:

```bash
git diff HEAD:skills/engineering/ask-skills/SKILL.md \
         upstream/main:skills/engineering/ask-matt/SKILL.md
```

and port across only what still makes sense. `ask-skills` will diverge permanently: it describes this repo's set, not upstream's.

Update the SHA at the top of this file when you sync.
