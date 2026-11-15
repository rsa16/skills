---
name: tdd
description: Test-driven development. Use when the user wants to build features or fix bugs test-first, mentions "red-green-refactor", or wants integration tests.
---

# Test-Driven Development

TDD is the red → green → refactor loop. This skill is the reference that makes that loop produce tests worth keeping: what a good test is, where tests go, the anti-patterns, and the rules of the loop. Every section applies on every cycle: consult them before and during the loop, not after.

When exploring the codebase, read `GLOSSARY.md` (if it exists) so test names and interface vocabulary match the project's domain language, and respect ADRs in the area you're touching.

## What a good test is

Tests verify behavior through public interfaces, not implementation details. Code can change entirely; tests shouldn't. A good test reads like a specification: "user can checkout with valid cart" tells you exactly what capability exists, and it survives refactors because it doesn't care about internal structure.

See [tests.md](tests.md) for examples and [mocking.md](mocking.md) for mocking guidelines.

## Seams: where tests go

A **seam** is the public boundary you test at: the interface where you observe behavior without reaching inside. Tests live at seams, never against internals.

**Test only at pre-agreed seams.** Before writing any test, write down the seams under test and confirm them with the user. No test is written at an unconfirmed seam. You can't test everything, so agreeing the seams up front is how testing effort lands on the critical paths and complex logic instead of every edge case.

Ask: "What's the public interface, and which seams should we test?" Give each proposed seam a one-line note on what it catches and what it misses.

When the shape of that interface is itself in question (how deep the module is, where the seam belongs, what the interface should expose), call the Skill tool with "codebase-design" for the vocabulary. It is the shared source of the module, interface, depth, seam, adapter, leverage and locality terms, and it is a reference to consult, not a session to run.

## Anti-patterns

- **Implementation-coupled**: mocks internal collaborators, tests private methods, or verifies through a side channel (querying the database instead of using the interface). The tell: the test breaks when you refactor but behavior hasn't changed.
- **Tautological**: the assertion recomputes the expected value the way the code does (`expect(add(a, b)).toBe(a + b)`, a snapshot derived by hand the same way, a constant asserted equal to itself), so it passes by construction and can never disagree with the code. Expected values must come from an independent source of truth: a known-good literal, a worked example, the spec.
- **Horizontal slicing**: writing all tests first, then all implementation. Bulk tests verify _imagined_ behavior: you test the _shape_ of things rather than user-facing behavior, the tests go insensitive to real changes, and you commit to test structure before understanding the implementation. Work in **vertical slices** instead: one test → one implementation → repeat, each test a **tracer bullet** that responds to what the last cycle taught you.
- **Implementation-first**: writing the code, then a test that passes against it. The test describes what the code already does, so it cannot disagree with it, and a red manufactured afterwards (by commenting code out, or by expecting the value the code happened to produce) proves nothing about the behaviour. It is the inverse of the loop, not a slower version of it. If you catch yourself here, delete the implementation, keep the test, watch it fail for the right reason, and rebuild. The mutation check under "Cover the edges" is not an exception: it can only confirm a test that was already red first.

## Rules of the loop

- **Red before green.** For each behaviour, write the failing test first, then only enough code to pass it. Don't anticipate future tests or add speculative features.
- **Watch the red fail for the right reason.** Before touching the implementation, read the failure. It must fail on the assertion or error you intended, not on setup, a typo, a missing import, or an unrelated error. A red that fails for another reason proves nothing about the behaviour; fix the test first.
- **One slice at a time.** One seam, one test, one minimal implementation per cycle.
- **Green, then refactor.** Once the test passes, take a short, timeboxed pass over the code you just wrote, limited to the current seam: remove duplication, clarify names, align with local conventions. No new behaviour, no new tests, and no unrelated cleanup. If a cleanup crosses the seam, note it and leave it for review. Re-run the focused tests afterwards; they must stay green.
- **Never weaken a test to get green.** Do not relax an assertion, change the expected value to match the output, skip, mark expected-failure, or delete a test because it fails. A requirement change goes to the human: the test encodes a requirement you do not own. Do not edit test and code together just to agree.
- **Determinism.** Pin time, seed randomness, and isolate the filesystem and network: use a temp directory per test, inject or fake the boundary, and avoid sleeps as synchronisation. A flaky test is a finding, so stop and fix it rather than retrying.
- **Cover the edges.** For each seam, cover the failure path (invalid input, downstream error, timeout, empty result) and the boundaries (empty, one, maximum, just over the limit, duplicates), not only the happy path. For critical logic, test the tests: break the implementation deliberately, confirm the test fails, then revert. A test that stays green was not testing the behaviour.
- **Close with the full suite.** Run the focused file during the cycle, then the full suite before calling the change done. Passing at one seam does not prove you left the others intact.
