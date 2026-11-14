# Unserved-element taxonomy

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
