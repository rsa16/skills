# Code-readability rubric (draft reference)

Heuristic catalogue of 23 named entries across six categories. Every entry is a judgement call ("possible ..."), never a hard violation.

## Shared judgement rules

- **Heuristics, never hard violations.** A finding needs the location, the concrete reading obstacle, and a clearer alternative; without all three it is an observation, not a finding.
- **No numeric thresholds as rules.** Line counts, nesting depths, and duplicate counts are soft inspect-when cues at most; they never justify a finding alone.
- **Repo convention overrides.** A documented repo standard always wins; where it endorses something a heuristic would flag, suppress the heuristic and match surrounding conventions.
- **Tooling skip.** Anything a repo formatter, linter, or type checker already enforces is skipped. Mechanical formatting (indentation, wrapping, quotes, semicolons, import order, whitespace) is never a rubric entry. A missing formatter or lint rule is a note for the human, not a hand-fix.
- **Deliberate simplicity exemptions.** Never extract a single-use helper just to shorten a function; never split a clear function for length; declarative tables, data records, and simple records are exempt from size and extraction checks when already clear. Prefer the smallest clarifying change; a smaller diff that is harder to follow is a regression.
- **Judged code.** Hand-written production and test code; skip generated, vendored, and lock files. Test code gets the same categories with a test-explicitness exemption: repetitive setup or table rows stay when extracting would obscure the case being tested.
- **Scope.** Behavior-preserving refactors only. Bugs found are noted, not fixed. If a fix would change an interface, seam, module boundary, or dependency direction, stop and hand off to `codebase-design` (or point the human at `/improve-codebase-architecture`).

## Surface / density

1. **Unused surface.** Check: is this function, export, variable, parameter, or branch never reached or referenced? Because: unused code still has to be read and suggests live behavior. Example: `formatLegacyDate()` with no caller -> delete after searching references.
2. **Unnecessary indirection** (includes Middle Man). Check: does this wrapper, alias, or pass-through layer add a hop without adding a clearer name or contract? Because: each hop costs a lookup and hides the real target. Example: `getUser()` returning `fetchUserRecord()` unchanged -> call the record function directly or inline it.
3. **Speculative generality.** Check: are there abstractions, parameters, hooks, factories, or configuration for a need the code does not have today? Because: unused flexibility widens the reading surface and implies requirements nobody has. Example: an interface with one implementation plus a strategy factory -> collapse to the concrete function until a second caller exists.

## Naming

4. **Intention-revealing names** (includes the reader-facing side of Mysterious Name). Check: does the name say what the value or function means here, rather than how it is built or when it arrived? Because: readers navigate by names before reading bodies. Example: `const d = get(x)` -> `const overdueInvoice = findOverdueInvoice(id)`. If no honest name comes, the design is murky; that structural reading escalates to `codebase-design`.
5. **One word per concept.** Check: does one concept keep one word across the local code, and do names match domain or external names? Because: synonyms suggest distinct concepts. Example: `client` and `customer` for the same record -> pick the project's term and rename consistently; a rename is complete when searches find no old name.
6. **Plain, scoped names.** Check: is the name free of invented jargon, time-based words (`new`, `old`, `v2`, `legacy`), empty suffixes (`Manager`, `Handler`, `Helper`, `Utils`), and redundant container prefixes; are predicates phrased as questions (`is...`, `has...`, `can...`)? Because: vague words hide responsibility and temporal labels outlive their moment. Example: `const resultV2 = newUserHelper(usersList)` -> `const activeUsers = activeUsersFrom(users)`.

## Function shape / control flow

7. **Guard clauses and early exits.** Check: is the main path buried inside nested conditionals whose exits can return early? Because: indentation hides the happy path. Example: `if (user) { if (user.active) { return send(user); } }` -> `if (!user || !user.active) return; return send(user);` Keep required side effects and evaluation order.
8. **One job per function.** Check: does the function mix unrelated phases (parse, validate, persist, format) or need comments to separate them? Because: readers must hold every phase at once. Example: a handler that parses, validates, writes, and formats -> extract cohesive phases; do not split a clear function just to shorten it.
9. **Branch and nesting budget.** Check: does one block carry deep nesting or many distinct branches handling parallel cases? Because: every branch multiplies the paths a reader must trace. Example: a five-arm conditional over `event.kind` -> named predicates or separate handlers. Soft cues only (for example 3+ levels or 5+ branches, never a violation alone); genuinely independent guards stay independent.
10. **Accreted simplification** (cross-referenced from draft residue, entry 23). Check: was a once-simple block built up case by case into a chain of conditionals, flags, or bolted-on special cases instead of reshaped for the cases it now serves? Because: incremental patches from a simplified start become harder to follow than a structure designed for the real cases. Example: a short `if` for one special customer grown into a ten-arm `if`/`else` chain -> one dispatch map or set of handlers. Require at least two real existing cases; git history is supporting evidence only; independent guards stay independent.

## Local structure

11. **Ordering and grouping by cohesion.** Check: are fields, steps, declarations, and helpers grouped by the concept they serve and ordered as a reader follows them (configuration, guards, main work, completion)? Because: proximity communicates relationship; arbitrary order forces hunting. Example: interleaved pricing and shipping fields -> group each; preserve declaration order where evaluation depends on it.
12. **Local variable vs helper.** Check: is a single-use value promoted to a helper, or a reused meaning inlined repeatedly? Because: each new name should reduce reading effort. Example: a helper used once with two locals -> inline as a named local; logic used in two places -> extract a helper.
13. **Duplication** (includes Duplicated Code). Check: does the same logic shape appear more than once locally, in the change, or across files with the same reason to change? Because: repeated logic must be fixed in every copy. Example: two handlers repeating the same validation sequence -> extract a shared function; coincidental similarity stays separate.
14. **Data clumps.** Check: do the same few fields or parameters keep travelling together? Because: the recurring group is a concept missing a name. Example: `sendEmail(host, port, user, password, from)` -> `sendEmail(mailConfig)`.
15. **Primitive obsession.** Check: is a primitive or string standing in for a domain concept with rules or meaning? Because: invariants and operations lose their names as raw values. Example: separate `string` currency plus amount -> a small `Money` type where the codebase has a place for it.
16. **Feature envy.** Check: does a function reach into another object's data more than its own? Because: behavior sits far from the data it depends on. Example: a report function reading five getters from `Invoice` -> move the computation onto `Invoice` when the move stays code-level.
17. **Message chains.** Check: does the caller walk a long navigation `a.b().c().d()` through objects it does not own? Because: the walk couples callers to the whole path. Example: `order.customer().address().city()` -> one named method on `Order` exposing the needed value.
18. **Repeated switches.** Check: does the same switch or if-cascade on the same type recur at multiple sites? Because: adding a case means finding every copy. Example: `switch (status)` repeated in three functions -> polymorphism or a shared map.
19. **Change coupling** (Divergent Change + Shotgun Surgery). Check: is one file edited for several unrelated reasons, or does one logical change force scattered edits across files? Because: change locality is readability of the codebase over time. Example: one module holds unrelated billing and rendering -> split only when the fix stays code-level; if it changes module boundaries or interfaces, stop and call `codebase-design`.
20. **Refused bequest.** Check: does a subclass or implementer ignore or override most of what it inherits? Because: denied inheritance misleads readers about shared behavior. Example: `EmptyReport extends Report` overriding most methods -> composition.

## Comments

21. **Comments explain why, not what.** Check: does the comment restate the code, narrate history, or add decorative dividers instead of explaining a non-obvious reason, constraint, or forced workaround? Because: restating comments are a second copy to keep in sync; why comments carry knowledge the code cannot. Example: `// increment i` -> delete; `// gateway drops the first connection; retry once` -> keep. Never invent a rationale; verify retained context; keep legal, license, functional directives and API docs judged from the caller's view.
22. **Stale or unverified comments.** Check: does the comment still match what the code does and what a caller observes? Because: a wrong comment misleads more than none. Example: an old parameter name still explained after a rename -> update or delete.

## Draft residue

23. **Draft debris** and **Accreted simplification** (entry 10). Draft debris check: are there debug prints, commented-out code, scratch constants, temporary scaffolding, unowned compatibility shims, flags, fallbacks, or ownerless TODO, FIXME, XXX markers? Because: leftovers obscure current intent and imply dead commitments. Example: a commented-out old implementation plus scratch logging -> delete after confirming no reference. Stance: a TODO survives only with a concrete issue link or named trigger; a stale or ownerless one is a finding; never add new TODOs during a readability pass; preserve required directives, markers, and issue links. Accreted simplification is listed under function shape entry 10 and cross-referenced here because accumulated bolted-on cases are unrevisited draft structure.
