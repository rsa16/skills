---
name: codebase-design
description: Shared vocabulary for designing deep modules. Use when the user wants to design or improve a module's interface, find deepening opportunities, decide where a seam goes, make code more testable or AI-navigable, or when another skill needs the deep-module vocabulary.
---

# Codebase Design

Design **deep modules**: a lot of behaviour behind a small interface, placed at a clean seam, testable through that interface. Use this language and these principles wherever code is being designed or restructured. The aim is leverage for callers, locality for maintainers, and testability for everyone.

## Glossary

Use these terms exactly: don't substitute "component," "service," "API," or "boundary." Consistent language is the whole point.

**Module**: anything with an interface and an implementation. Deliberately scale-agnostic: a function, class, package, or tier-spanning slice. _Avoid_: unit, component, service.

**Interface**: everything a caller must know to use the module correctly: the type signature, but also invariants, ordering constraints, error modes, required configuration, and performance characteristics. _Avoid_: API, signature (too narrow, they refer only to the type-level surface).

**Contract**: the part of an **Interface** a caller can rely on: input and output types, error modes, ownership of mutable state, and invariants. _Avoid_: API contract, signature.

**Implementation**: what's inside a module, its body of code. Distinct from **Adapter**: a thing can be a small adapter with a large implementation (a Postgres repo) or a large adapter with a small implementation (an in-memory fake). Reach for "adapter" when the seam is the topic; "implementation" otherwise.

**Depth**: leverage at the interface. The amount of behaviour a caller (or test) can exercise per unit of interface they have to learn. A module is **deep** when a large amount of behaviour sits behind a small interface, **shallow** when the interface is nearly as complex as the implementation.

**Seam** _(Michael Feathers)_: a place where you can alter behaviour without editing in that place; the *location* at which a module's interface lives. Where to put the seam is its own design decision, distinct from what goes behind it. _Avoid_: boundary (overloaded with DDD's bounded context).

**Adapter**: a concrete thing that satisfies an interface at a seam. Describes *role* (what slot it fills), not substance (what's inside).

**Leverage**: what callers get from depth. More capability per unit of interface they learn. One implementation pays back across N call sites and M tests.

**Locality**: what maintainers get from depth. Change, bugs, knowledge, and verification concentrate in one place rather than spreading across callers. Fix once, fixed everywhere.

## Deep vs shallow

**Deep module** = small interface + lots of implementation:

```
┌─────────────────────┐
│   Small Interface   │  ← Few methods, simple params
├─────────────────────┤
│                     │
│  Deep Implementation│  ← Complex logic hidden
│                     │
└─────────────────────┘
```

**Shallow module** = large interface + little implementation (avoid):

```
┌─────────────────────────────────┐
│       Large Interface           │  ← Many methods, complex params
├─────────────────────────────────┤
│  Thin Implementation            │  ← Just passes through
└─────────────────────────────────┘
```

When designing an interface, ask:

- Can I reduce the number of methods?
- Can I simplify the parameters?
- Can I hide more complexity inside?

## Dependencies flow one direction

Domain logic depends only on what it owns. UI, transport, and persistence depend on the domain, never the reverse. A domain module does not import a framework request object, serialize itself to a wire format, or open a database connection; it accepts what it needs and returns results. Details may depend on the domain because details change more often, and pointing the arrows inward keeps that change away from the rules.

**The project names its allowed direction.** One line in `AGENTS.md`, an ADR, or the relevant module README is enough, for example "domain depends on nothing; adapters depend on domain." A named direction turns a design review into a check: this edge points the wrong way. This skill does not choose the direction for a project. If no direction is named, ask for one before designing across a layer, and stop if the answer needs an architecture decision a human must make.

An edge that points the wrong way is coupling to remove, not a rule to waive. If a domain module needs something from a detail, invert the dependency: pass in what the domain needs as a value or an interface it owns, and let the detail adapt to that interface at the seam.

## Contracts are explicit

A contract is the part of the interface a caller can rely on. Leave any of these implicit and callers learn it by reading the implementation, or by breaking it in production. Name all four:

- **Input and output types.** What the caller passes and gets back, including units, optionality, and the shape of collections. A type that exists only inside the implementation is not part of the contract.
- **Error modes.** Every failure a caller must handle, how it is signalled (returned value, exception, rejection), and which failures are programming errors rather than conditions to handle. An error that escapes the interface without being declared is a contract leak.
- **Ownership of mutable state.** Who may mutate each piece of state, who may read it, how long it lives, and whether a returned value aliases internal state. "The caller must not mutate this" belongs in the contract, not in a comment.
- **Invariants.** What is always true before and after a call: ordering, idempotency, concurrency limits, and the states the module can be in. State them where a caller can see them.

If a fact changes how a caller uses the module, it belongs to the interface. When adding a contract, say what is guaranteed, not how it is achieved.

## God-module guard

**Depth is leverage, not size.** A module that absorbs everything looks deep because its implementation is large, but callers get a shallow interface over hidden coupling: unrelated concerns share one lifecycle, one set of tests, and one reason to change. The tell is that adding a responsibility does not reduce what callers must know; it only adds weight behind the same surface.

Before adding a responsibility, ask whether it makes the interface simpler for callers or merely bigger. If a caller must know about the new concern to use the module safely, the interface just grew. Prefer a new module at a clean seam, or hide the concern behind an existing one. Apply the deletion test to the responsibility as well as to the module: if removing it leaves the rest smaller and clearer, it was size, not depth.

## Principles

- **Depth is a property of the interface, not the implementation.** A deep module can be internally composed of small, mockable, swappable parts; they just aren't part of the interface. A module can have **internal seams** (private to its implementation, used by its own tests) as well as the **external seam** at its interface.
- **The deletion test.** Imagine deleting the module. If complexity vanishes, it was a pass-through. If complexity reappears across N callers, it was earning its keep.
- **The interface is the test surface.** Callers and tests cross the same seam. If you want to test *past* the interface, the module is probably the wrong shape.
- **One adapter means a hypothetical seam. Two adapters means a real one.** Don't introduce a seam unless something actually varies across it.

## Designing for testability

Good interfaces make testing natural:

1. **Accept dependencies, don't create them.**

   ```typescript
   // Testable
   function processOrder(order, paymentGateway) {}

   // Hard to test
   function processOrder(order) {
     const gateway = new StripeGateway();
   }
   ```

2. **Return results, don't produce side effects.**

   ```typescript
   // Testable
   function calculateDiscount(cart): Discount {}

   // Hard to test
   function applyDiscount(cart): void {
     cart.total -= discount;
   }
   ```

3. **Small surface area.** Fewer methods = fewer tests needed. Fewer params = simpler test setup.

## Relationships

- A **Module** has exactly one **Interface** (the surface it presents to callers and tests).
- **Depth** is a property of a **Module**, measured against its **Interface**.
- A **Seam** is where a **Module**'s **Interface** lives.
- An **Adapter** sits at a **Seam** and satisfies the **Interface**.
- A **Contract** is the part of an **Interface** a caller can rely on: types, error modes, state ownership, and invariants.
- **Dependencies** point from details toward the domain, along the direction the project names.
- **Depth** produces **Leverage** for callers and **Locality** for maintainers.

## Rejected framings

- **Depth as ratio of implementation-lines to interface-lines** (Ousterhout): rewards padding the implementation. We use depth-as-leverage instead.
- **"Interface" as the TypeScript `interface` keyword or a class's public methods**: too narrow: interface here includes every fact a caller must know.
- **"Boundary"**: overloaded with DDD's bounded context. Say **seam** or **interface**.

## Going deeper

- **Deepening a cluster given its dependencies**, see [DEEPENING.md](DEEPENING.md): dependency categories, seam discipline, and replace-don't-layer testing.
- **Exploring alternative interfaces**, see [DESIGN-IT-TWICE.md](DESIGN-IT-TWICE.md): spin up parallel sub-agents to design the interface several radically different ways, then compare on depth, locality, and seam placement.
