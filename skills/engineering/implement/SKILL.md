---
name: implement
description: "Implement a bounded change from a spec or tickets, then stage it and return a review packet with a commit message."
disable-model-invocation: true
---

# Implement

Orchestrate one bounded change. Work these phases in order; skip none because the change looks small. Track the phases with your harness's todo tool; a todo is not evidence.

| Phase | Work | Owner | Exit gate |
| --- | --- | --- | --- |
| 1. Fetch and restate | Read the ticket from the configured tracker (`AGENTS.md`, `docs/agents/issue-tracker.md`); quote its acceptance criteria verbatim and number them. Never edit the ticket, spec, or criteria. | This skill | Numbered criteria quoted; missing, ambiguous, or untestable ones stopped on. |
| 2. Investigate | Run `git status`; preserve unrelated changes, staying inside the touch set. Read the module, tests, analogue, callers, glossary, and ADRs. | This skill | Working tree preserved; unrelated refactors left out. |
| 3. Plan | Call the Skill tool with "plan-change" before editing; stop if the plan reveals an unsettled decision. | `plan-change` | Touch set, seams, and commands named; decisions surfaced. |
| 4. Build test-first | Call the Skill tool with "tdd" at pre-agreed seams. Where no seam can prove it, stop and report; a non-code edit may go untested if the packet names it. | `tdd` | Every criterion proven by a test red first, or the packet names the non-code edit. |
| 5. Verify and review | Call the Skill tool with "verify-change", then again with "code-review", on the working tree; fix findings one at a time, re-running affected checks. Then call the Skill tool with "code-readability" in change mode on the working tree. If a correction reopens the design, return to phase 3. | `verify-change`, `code-review`, then `code-readability` | `verify-change` matrix green; `code-review` has no blocker or major; readability pass applied or explicitly declined. |
| 6. Stage and hand back | Stage only when every criterion is met, `verify-change` is green, and `code-review` has no blocker or major; minors go under remaining risk. Stage explicit paths, never `git add -A`, `git add .`, or `git commit -a`; confirm the staged set equals the touch set. Never commit, push, or offer to; never suggest `--no-verify`. Write the packet after staging. | This skill | Only the touch set staged, never a commit; a red or incomplete change left unstaged, the packet saying why; packet complete against [references/review-packet.md](references/review-packet.md), with a commit message. |

Rules owned elsewhere:

- `tdd` owns red-first, vertical slices, refactor, and never weakening a test.
- `verify-change` owns recording the command and observed result, the "not run" rule, and the diff audit.
- `plan-change` owns the touch-set plan.
- `docs/domain.md` #49 owns the invariants.

In the packet, quote each criterion and mark it met or unmet; add one security line only when the diff touches authentication, authorization, input handling, PII, secrets, uploads, deserialization, SQL, shell execution, or a dependency; close naming the next human action: review the staged diff, or run `git commit -F -` and paste the message; when nothing is staged, name what must happen before it can be.

Stop immediately, change nothing further, and report when you hit: **scope expansion** (another behaviour, ticket, or fix), **schema or data migration**, **new dependency** or unrequested lockfile change, **public contract change** (API, CLI, event, config, exported type), **security-sensitive modification**, **architectural change** (new layer, module boundary, pattern), or **problem larger than the ticket**. State the finding, why it crosses the line, the options, and the work so far; leave the decision to the human.
