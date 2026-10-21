# Domain Docs

This repo uses a **single-context** domain model. These are the consumer rules for the engineering skills when they explore the codebase.

## Before exploring, read these

- **`GLOSSARY.md`** at the repo root, or
- **`GLOSSARY-MAP.md`** at the repo root if it exists: it points at one `GLOSSARY.md` per context. Read each one relevant to the topic.
- **`docs/domain.md`**, when it exists: it records the invariants, business rules, and edge-case scenarios that the glossary deliberately does not hold. In multi-context repos, read the domain file for each context the map points at.
- **`docs/adr/`**: read ADRs that touch the area you're about to work in. In multi-context repos, also check `src/<context>/docs/adr/` for context-scoped decisions.

If any of these files don't exist, **proceed silently**. Don't flag their absence; don't suggest creating them upfront. A missing `docs/domain.md` means no invariant has been resolved yet. The `/domain-modeling` skill (reached via `/grill-with-docs` and `/improve-codebase-architecture`) creates them lazily when terms, rules, or decisions actually get resolved.

## File structure

Single-context repo (this repo):

```
/
├── GLOSSARY.md
├── docs/
│   ├── domain.md
│   └── adr/
│       ├── 0001-event-sourced-orders.md
│       └── 0002-postgres-for-write-model.md
└── skills/
```

In a multi-context repo, each context keeps its own `docs/domain.md` beside its glossary, at the path the map points to (for example `src/<context>/docs/domain.md` next to `src/<context>/GLOSSARY.md`).

The glossary, domain file, and ADR directory are created only when the first term, rule, or decision is resolved, respectively. They do not need to exist for a skill to proceed.

## Use the glossary's vocabulary

When your output names a domain concept (in an issue title, a refactor proposal, a hypothesis, a test name), use the term as defined in `GLOSSARY.md`. Don't drift to synonyms the glossary explicitly avoids.

If the concept you need isn't in the glossary yet, that's a signal: either you're inventing language the project doesn't use (reconsider) or there's a real gap (note it for `/domain-modeling`).

## Respect the domain rules

When `docs/domain.md` exists, treat its invariants as constraints on any proposal, refactor, test, or ticket you write. If your output would break an invariant, say so and point at the entry plus the ADR or ticket it cites. Do not silently override it. New invariants are recorded through `/domain-modeling`, not added to the glossary.

## Flag ADR conflicts

If your output contradicts an existing ADR, surface it explicitly rather than silently overriding:

> _Contradicts ADR-0007 (event-sourced orders), but worth reopening because..._
