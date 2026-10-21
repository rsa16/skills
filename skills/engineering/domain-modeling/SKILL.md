---
name: domain-modeling
description: Build and sharpen a project's domain model. Use when discussing codebase terminology, writing or editing a GLOSSARY.md, recording invariants or business rules, or recording or editing an ADR.
---

# Domain Modeling

Actively build and sharpen the project's domain model as you design. This is the *active* discipline: challenging terms, inventing edge-case scenarios, and writing the glossary, rules, and decisions down the moment they crystallise. (Merely *reading* `GLOSSARY.md` for vocabulary is not this skill: that's a one-line habit any skill can do. This skill is for when you're changing the model, not just consuming it.)

## File structure

Most repos have a single context:

```
/
├── GLOSSARY.md
├── docs/
│   ├── domain.md                     ← invariants and business rules
│   └── adr/
│       ├── 0001-event-sourced-orders.md
│       └── 0002-postgres-for-write-model.md
└── src/
```

If a `GLOSSARY-MAP.md` exists at the root, the repo has multiple contexts. The map points to where each one lives. Each context keeps its own domain rules beside its glossary, following the paths in the map:

```
/
├── GLOSSARY-MAP.md
├── docs/
│   └── adr/                          ← system-wide decisions
├── src/
│   ├── ordering/
│   │   ├── GLOSSARY.md
│   │   └── docs/
│   │       ├── domain.md             ← ordering invariants and rules
│   │       └── adr/                  ← context-specific decisions
│   └── billing/
│       ├── GLOSSARY.md
│       └── docs/
│           ├── domain.md             ← billing invariants and rules
│           └── adr/
```

Create files lazily: only when you have something to write. If no `GLOSSARY.md` exists, create one when the first term is resolved. If no `docs/domain.md` exists, create it when the first invariant or business rule is resolved. If no `docs/adr/` exists, create it when the first ADR is needed. A missing domain file is normal: do not scaffold one upfront.

## Glossary versus domain rules

The two documents answer different questions, and content that belongs in one must not leak into the other.

- `GLOSSARY.md` is pure vocabulary: the canonical term, a one or two sentence definition, and the `_Avoid_` synonyms. It says what a concept is. It holds no implementation detail, no behaviour, and no edge cases.
- `docs/domain.md` holds the rules that constrain behaviour: invariants, business rules, and the edge-case scenarios that exposed them. It says what must always or never be true.

If a sentence describes how something is implemented, how a screen behaves, or what happens in an edge case, it does not belong in the glossary. Record it in `docs/domain.md` or, when it is a hard-to-reverse decision, in an ADR. ADRs record why a choice was made; `docs/domain.md` records the rule that choice leaves behind. Link the two rather than duplicating the reasoning.

## During the session

### Challenge against the glossary

When the user uses a term that conflicts with the existing language in `GLOSSARY.md`, call it out immediately. "Your glossary defines 'cancellation' as X, but you seem to mean Y. Which is it?"

### Sharpen fuzzy language

When the user uses vague or overloaded terms, propose a precise canonical term. "You're saying 'account': do you mean the Customer or the User? Those are different things."

### Discuss concrete scenarios

When domain relationships are being discussed, stress-test them with specific scenarios. Invent scenarios that probe edge cases and force the user to be precise about the boundaries between concepts.

### Record invariants in docs/domain.md

When a scenario exposes an invariant, a business rule, or an edge case that must always hold, write it to `docs/domain.md` before the conversation moves on. Capture the rule as a statement that can be checked, the scenario that exposed it, and a cross-reference to the ADR or ticket where it was decided:

```md
**An order cannot be cancelled after it ships.**
_Scenario_: A customer asks to cancel while the carrier has the parcel.
_Ref_: ADR-0007, #42
```

Every entry names at least one ADR or ticket. If neither exists yet, open or link the ticket before writing the entry, so the rule is traceable beyond this conversation. If the decision also meets the ADR bar, offer the ADR and link it both ways.

### Cross-reference with code

When the user states how something works, check whether the code agrees. If you find a contradiction, surface it: "Your code cancels entire Orders, but you just said partial cancellation is possible. Which is right?"

### Update GLOSSARY.md inline

When a term is resolved, update `GLOSSARY.md` right there. Don't batch these up: capture them as they happen. Use the format in [GLOSSARY-FORMAT.md](./GLOSSARY-FORMAT.md).

If what emerged is a rule rather than a term, it goes to `docs/domain.md` instead. The glossary records what a concept is; the domain file records what must stay true.

`GLOSSARY.md` should be totally devoid of implementation details. Do not treat `GLOSSARY.md` as a spec, a scratch pad, or a repository for implementation decisions. It is a glossary and nothing else.

### Offer ADRs sparingly

Only offer to create an ADR when all three are true:

1. **Hard to reverse**: the cost of changing your mind later is meaningful
2. **Surprising without context**: a future reader will wonder "why did they do it this way?"
3. **The result of a real trade-off**: there were genuine alternatives and you picked one for specific reasons

If any of the three is missing, skip the ADR. Use the format in [ADR-FORMAT.md](./ADR-FORMAT.md).
