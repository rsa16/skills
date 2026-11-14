# Verification report template

Report the result in this shape. Keep the table even when every row is "not run"; the gaps are the point.

```markdown
## Verification

| Level | Command | Result | Evidence |
| --- | --- | --- | --- |
| Static | `pnpm typecheck` | pass | exit 0, no diagnostics |
| Focused | `pnpm test src/orders` | pass | 12 passed, 0 failed, 1.4s |
| Integration | `pnpm test:integration` | not run | requires Docker, unavailable in this environment |
| Runtime | `pnpm dev` + `curl -X POST /orders` | pass | HTTP 201, body `{"id":"ord_123"}`, order visible in the log |
| Diff audit | `git diff main...HEAD` | pass | 4 files, all in touch set, no secrets, no weakened tests |

### Unverified

- Integration: no Docker daemon, so cross-service contract was not exercised.
- Regression test for zero-quantity inventory skip does not exist yet.

### Remaining risk

- The zero-quantity path is the most plausible regression and has no test; a future
  refactor could reintroduce the skip unnoticed.
- Migration rollback was not run against production-shaped data.

### Adversarial pass

- Most plausible regression: a zero-quantity order now skips the inventory decrement.
- Test that would catch it: `orders.test.ts`, "zero quantity does not change stock".
  Does not exist and did not run.
- Proposed test: seed stock 5, place an order with quantity 0, assert stock stays 5.
```

Result is one of `pass`, `fail`, or `not run`. Evidence quotes the observed output: exit code, counts, key line, URL, screenshot reference. A row with an empty evidence cell is not a recorded check.
