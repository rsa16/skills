# Domain Docs

How the engineering skills should consume this repo's domain documentation when exploring the codebase.

## Before exploring, read these

- **`GLOSSARY.md`** at the repo root, or
- **`GLOSSARY-MAP.md`** at the repo root if it exists: it points at one `GLOSSARY.md` per context. Read each one relevant to the topic.
- **`docs/domain.md`**, when it exists: the repo's invariants, business rules, and edge-case scenarios. In multi-context repos, read the one beside each context glossary that `GLOSSARY-MAP.md` points at.
- **`docs/adr/`**: read ADRs that touch the area you're about to work in. In multi-context repos, also check `src/<context>/docs/adr/` for context-scoped decisions.

If any of these files don't exist, **proceed silently**. Don't flag their absence; don't suggest creating them upfront. The `/domain-modeling` skill (reached via `/grill-with-docs` and `/improve-codebase-architecture`) creates them lazily when terms, invariants, or decisions actually get resolved. That includes `docs/domain.md`, which appears only once the first invariant is written down.

## File structure

Single-context repo (most repos):

```
/
├── GLOSSARY.md
├── docs/
│   ├── domain.md                       ← invariants, business rules, edge cases
│   └── adr/
│       ├── 0001-event-sourced-orders.md
│       └── 0002-postgres-for-write-model.md
└── src/
```

Multi-context repo (presence of `GLOSSARY-MAP.md` at the root):

```
/
├── GLOSSARY-MAP.md
├── docs/
│   ├── domain.md                       ← system-wide invariants, when needed
│   └── adr/                            ← system-wide decisions
└── src/
    ├── ordering/
    │   ├── GLOSSARY.md
    │   ├── docs/
    │   │   ├── domain.md               ← ordering invariants
    │   │   └── adr/                    ← context-specific decisions
    └── billing/
        ├── GLOSSARY.md
        └── docs/
            ├── domain.md               ← billing invariants
            └── adr/
```

## Use the glossary's vocabulary

When your output names a domain concept (in an issue title, a refactor proposal, a hypothesis, a test name), use the term as defined in `GLOSSARY.md`. Don't drift to synonyms the glossary explicitly avoids.

If the concept you need isn't in the glossary yet, that's a signal: either you're inventing language the project doesn't use (reconsider) or there's a real gap (note it for `/domain-modeling`).

## Respect the domain rules

When `docs/domain.md` exists, treat its invariants as constraints on any proposal, refactor, test, or ticket you write. If your output would break an invariant, say so and point at the entry plus the ADR or ticket it cites. Do not silently override it. New invariants are recorded through `/domain-modeling`, not added to the glossary.

## Flag ADR conflicts

If your output contradicts an existing ADR, surface it explicitly rather than silently overriding:

> _Contradicts ADR-0007 (event-sourced orders), but worth reopening because..._
