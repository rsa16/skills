# Terms

- **Element**: one added or changed unit a reader has to accept: a symbol, file, dependency, config key, flag, code path, migration, or public API entry. Not an individual line.
- **Requirement trace**: each acceptance criterion mapped to the elements that serve it, and to the evidence that it is met.
- **Element ledger**: every element mapped to the criterion it serves, or marked unserved.
- **Cut**: a proposed removal backed by evidence. Distinct from an **observation**, which is a suspicion with no evidence yet.
- **Requirement challenge**: a proposal to drop or change a criterion. Addressed to the spec owner, never to the author, and never part of the cut list.
- **Viability floor**: the non-functional conditions outside the criteria: the change builds, its tests pass, it does not open a security hole or lose data.
- **Provisional verdict**: the verdict when no spec or acceptance criteria exist and intent had to be reconstructed.
