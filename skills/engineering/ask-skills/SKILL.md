---
name: ask-skills
description: Ask which skill or flow fits your situation. A router over the skills in this repo.
disable-model-invocation: true
---

# Ask Skills

You don't remember every skill, so ask. `ask-skills` is a router: it maps the flows and points at the skill files.

**Source of truth:** every entry below is one line and a link. The linked `SKILL.md` wins over this page. Read it before stating what a skill does, relying on its details, or recommending a step be skipped; if a summary here and the skill file disagree, the skill file is right.

A **flow** is a path through the skills. Most paths run along one **main flow**, and two **on-ramps** merge onto it. Everything else is standalone, or a vocabulary layer that runs underneath.

## The main flow: idea → ship

The route most work travels. You have an idea and want it built.

1. **Sharpen the idea.** In a working directory, start with `/grill-with-docs` ([SKILL.md](https://github.com/rsa16/skills/blob/main/skills/engineering/grill-with-docs/SKILL.md)): a relentless interview that records `GLOSSARY.md` and ADRs as it goes. With no working directory, use the stateless `/grill-me` under Standalone.

2. **Answer what conversation cannot.** A question that needs a runnable answer (state, business logic, a UI you must see) goes through a prototype. A prototype lives in its own directory, so bridge both directions with a handoff.
   - `/prototype` ([SKILL.md](https://github.com/rsa16/skills/blob/main/skills/engineering/prototype/SKILL.md)): build throwaway code that answers one design question.
   - `/handoff` ([SKILL.md](https://github.com/rsa16/skills/blob/main/skills/productivity/handoff/SKILL.md)): write the portable file that carries the question out and the answer back.

3. **Choose the build shape.**
   - **Multi-session build:**
     - `/to-spec` ([SKILL.md](https://github.com/rsa16/skills/blob/main/skills/engineering/to-spec/SKILL.md)): turn the thread into a published spec.
     - `/to-tickets` ([SKILL.md](https://github.com/rsa16/skills/blob/main/skills/engineering/to-tickets/SKILL.md)): split the spec into tracer-bullet tickets with blocking edges.
   - **Before a settled ticket:** `/plan-change` ([SKILL.md](https://github.com/rsa16/skills/blob/main/skills/engineering/plan-change/SKILL.md)) restates the acceptance criteria and produces a read-only, code-grounded plan with the touch set, seams, verification commands, and risks.
   - **Work the tickets:**
     - `/implement` ([SKILL.md](https://github.com/rsa16/skills/blob/main/skills/engineering/implement/SKILL.md)): build one ticket end to end, clearing context between tickets.
     - `/implement-spec` ([SKILL.md](https://github.com/rsa16/skills/blob/main/skills/engineering/implement-spec/SKILL.md)): run the whole spec as a parallel task graph on one integration branch.
   - **Single-session build:** use `/implement` in the current context.

4. **Build, prove, and review.**
   - `/tdd` ([SKILL.md](https://github.com/rsa16/skills/blob/main/skills/engineering/tdd/SKILL.md)): one red-green slice at a time at an agreed public seam.
   - `/verify-change` ([SKILL.md](https://github.com/rsa16/skills/blob/main/skills/engineering/verify-change/SKILL.md)): record a verification matrix of exact commands and observed results before declaring work done.
   - `/code-review` ([SKILL.md](https://github.com/rsa16/skills/blob/main/skills/engineering/code-review/SKILL.md)): review the diff on Standards and Spec with severity, evidence, and a merge recommendation.
   - `/minimal-change` ([SKILL.md](https://github.com/rsa16/skills/blob/main/skills/engineering/minimal-change/SKILL.md)): audit a change or plan for bloat, element by element: every element traced to a criterion, every cut backed by evidence, plus an approval gate and a handoff brief. Run it when the diff feels bigger than the problem.
   - `/security-review` ([SKILL.md](https://github.com/rsa16/skills/blob/main/skills/engineering/security-review/SKILL.md)): run the security pass beside code review when the change touches authentication or authorization, payments or billing, PII or other sensitive data, file uploads or parsing untrusted input, deserialization, SQL or other query construction, shell or process execution, secrets or credentials, input validation for untrusted request data, request forgery or SSRF, path traversal or open redirect, dependency or supply-chain changes, cryptography or TLS changes, or a third-party integration. The `/triage` list is the minimum routing surface for security-sensitive work, and `security-review`'s checklist is broader: a change can need this pass even when it misses the triage list.
   - `/pr` ([SKILL.md](https://github.com/rsa16/skills/blob/main/skills/engineering/pr/SKILL.md)): shape the PR body with checks, review order, rollback, security, and scope.

5. **Close the loop.** `/retro` ([SKILL.md](https://github.com/rsa16/skills/blob/main/skills/engineering/retro/SKILL.md)): propose measurable changes to the agent's environment, not the code, and prove a new guardrail catches the old mistake.

### Context hygiene

Keep steps 1 to 3 in **one unbroken context window** (don't compact or clear until after `/to-tickets`) so the grilling, spec, and tickets build on the same thinking. Each `/implement` then starts fresh, working from the ticket. Run `/retro` in the session it looks back on, before you clear.

The limit is the **[smart zone](https://www.aihero.dev/ai-coding-dictionary/smart-zone)**, the window (~150k tokens on state-of-the-art models) within which the model still reasons sharply. If a session approaches it before `/to-tickets`, `/compact` at the nearest phase boundary and carry on.

## On-ramps

A starting situation that generates work, then merges onto the main flow.

- **Bugs and requests piling up** → `/triage` ([SKILL.md](https://github.com/rsa16/skills/blob/main/skills/engineering/triage/SKILL.md)): move incoming issues through triage roles and produce agent-ready briefs; do not triage tickets that `to-tickets` produced.
- **Something's broken** → `/diagnosing-bugs` ([SKILL.md](https://github.com/rsa16/skills/blob/main/skills/engineering/diagnosing-bugs/SKILL.md)): build a tight red feedback loop, diagnose, then fix with a regression test; run `retro` after the fix, and use `improve-codebase-architecture` when the real finding is a missing seam.
- **A huge, foggy effort** → `/wayfinder` ([SKILL.md](https://github.com/rsa16/skills/blob/main/skills/engineering/wayfinder/SKILL.md)): chart a shared map of decision tickets and resolve them until the way is clear; it hands off to `to-spec`, not straight to `implement`.

## Codebase health

Not feature work, just upkeep.

- `/improve-codebase-architecture` ([SKILL.md](https://github.com/rsa16/skills/blob/main/skills/engineering/improve-codebase-architecture/SKILL.md)): surface deepening opportunities; taking one into the main flow at `/grill-with-docs` starts the work, with `codebase-design` as the bench.

## Vocabulary underneath

Two model-invoked references that run beneath the other skills, each the single source of truth for its vocabulary. Reach for them when the **words**, not the process, are the problem.

- `/domain-modeling` ([SKILL.md](https://github.com/rsa16/skills/blob/main/skills/engineering/domain-modeling/SKILL.md)): sharpen domain language, keep `GLOSSARY.md` clean, and record invariants and hard-to-reverse decisions.
- `/codebase-design` ([SKILL.md](https://github.com/rsa16/skills/blob/main/skills/engineering/codebase-design/SKILL.md)): the deep-module vocabulary for interfaces, seams, contracts, and dependency direction.

## Phase boundaries

A **phase** is a chunk of work inside a session: the grilling, the implementation, the QA. At the **boundary** between two of them you have five options:

- **Continue**: stay put. Costs nothing, loses nothing.
- **`/clear`**: empty the window when nothing here matters to what's next.
- **Handoff**: `/handoff` ([SKILL.md](https://github.com/rsa16/skills/blob/main/skills/productivity/handoff/SKILL.md)) writes a portable markdown file for a new harness, a new directory, a colleague, or a mid-phase side task.
- **Subagent**: send a tightly-scoped task to its own window and get a report back.
- **`/compact`**: compress this context and seed a fresh session with it. The default, at the bottom of the tree rather than the first reach.

Read [PHASE-BOUNDARIES.md](PHASE-BOUNDARIES.md) for the ordered tree: the five questions, the reasoning behind each branch, and why the primary-source cost makes **Continue** the one to rule out first.

## Standalone

Off the main flow entirely.

- `/grill-me` ([SKILL.md](https://github.com/rsa16/skills/blob/main/skills/productivity/grill-me/SKILL.md)): the same interview, statelessly, when there is no working directory to leave docs in.
- `/grilling` ([SKILL.md](https://github.com/rsa16/skills/blob/main/skills/productivity/grilling/SKILL.md)): the interview primitive itself, with rounds, a frontier, facts for the agent, and decisions for you.
- `/research` ([SKILL.md](https://github.com/rsa16/skills/blob/main/skills/engineering/research/SKILL.md)): delegate cited reading legwork to a background agent that leaves a Markdown file in the repo.
- `/to-questionnaire` ([SKILL.md](https://github.com/rsa16/skills/blob/main/skills/productivity/to-questionnaire/SKILL.md)): get the missing answer from someone else with a questionnaire aimed at the gap.
- `/wizard` ([SKILL.md](https://github.com/rsa16/skills/blob/main/skills/engineering/wizard/SKILL.md)): generate an interactive bash wizard for steps only a human can take, such as credentials, dashboards, or a cutover.
- `/wait-what` ([SKILL.md](https://github.com/rsa16/skills/blob/main/skills/productivity/wait-what/SKILL.md)): re-pitch a message that did not land, in plain English, using `GLOSSARY.md` vocabulary.
- `/teach` ([SKILL.md](https://github.com/rsa16/skills/blob/main/skills/productivity/teach/SKILL.md)): learn a concept over multiple sessions in a stateful workspace.
- `/writing-for-agents` ([SKILL.md](https://github.com/rsa16/skills/blob/main/skills/productivity/writing-for-agents/SKILL.md)): the reference for writing skills, `AGENTS.md`, and docs an agent reaches by pointer.

## Off the map: one-off tools

Kept here, but no flow routes to them. Reach for one directly when the job is specifically setup work.

- `/setup-pre-commit` ([SKILL.md](https://github.com/rsa16/skills/blob/main/skills/misc/setup-pre-commit/SKILL.md)): fast staged-file format, lint, and typecheck, with full tests, secret scanning, and dependency audit in CI or pre-push.
- `/git-guardrails-claude-code` ([SKILL.md](https://github.com/rsa16/skills/blob/main/skills/misc/git-guardrails-claude-code/SKILL.md)): hooks that block destructive git commands before they run.
- `/scaffold-exercises` ([SKILL.md](https://github.com/rsa16/skills/blob/main/skills/misc/scaffold-exercises/SKILL.md)): scaffold course exercises that pass the repo's linting.
- `/migrate-to-shoehorn` ([SKILL.md](https://github.com/rsa16/skills/blob/main/skills/misc/migrate-to-shoehorn/SKILL.md)): replace `as` assertions in tests with @total-typescript/shoehorn.

## Precondition

- `/setup-skills` ([SKILL.md](https://github.com/rsa16/skills/blob/main/skills/engineering/setup-skills/SKILL.md)): configure the issue tracker, triage labels, and domain docs before your first engineering flow.
- `/setup-harness` ([SKILL.md](https://github.com/rsa16/skills/blob/main/skills/engineering/setup-harness/SKILL.md)): establish the engineering harness (install and check commands, CI, hooks, secret scanning, dependency audit, branch protection guidance, `AGENTS.md`, and verification docs) once per repo, after `/setup-skills`.

## Skill inventory

The full list, generated from each skill's frontmatter. **Invocation** says whether you run it (`user-invoked`) or the agent reaches for it on its own (`model-invoked`). This table is an index, not a source of truth: each skill's `SKILL.md` wins. After adding, renaming, or removing a skill, run `./scripts/build-router.sh`; `./scripts/check-skills.sh` fails when this block is stale.

<!-- BEGIN GENERATED SKILL INVENTORY -->

| Skill | Invocation | Description |
| --- | --- | --- |
| `ask-skills` | user-invoked | Ask which skill or flow fits your situation. |
| `codebase-design` | model-invoked | Shared vocabulary for designing deep modules. |
| `code-review` | model-invoked | Review a change along two axes: Standards (does the code follow this repo's documented coding standards?) and Spec (does the code match the originating issue/spec, or its ticket acceptance criteria?). |
| `diagnosing-bugs` | model-invoked | Diagnosis loop for hard bugs and performance regressions. |
| `domain-modeling` | model-invoked | Build and sharpen a project's domain model. |
| `git-guardrails-claude-code` | model-invoked | Set up Claude Code hooks to block dangerous git commands (push, reset --hard, clean, branch -D, etc.) before they execute. |
| `grilling` | model-invoked | Grill the user relentlessly about a plan, decision, or idea. |
| `grill-me` | user-invoked | A relentless interview to sharpen a plan or design. |
| `grill-with-docs` | user-invoked | A relentless interview to sharpen a plan or design, which also creates docs (ADR's and glossary) as we go. |
| `handoff` | user-invoked | Write a durable handoff document another agent can continue from. |
| `implement` | user-invoked | Implement a bounded change from a spec or tickets, then stage it and return a review packet with a commit message. |
| `implement-spec` | user-invoked | Implement the result of /to-spec and /to-tickets in code. |
| `improve-codebase-architecture` | user-invoked | Scan a codebase for deepening opportunities, present them as a visual HTML report, then grill through whichever one you pick. |
| `migrate-to-shoehorn` | model-invoked | Migrate test files from `as` type assertions to @total-typescript/shoehorn. |
| `minimal-change` | user-invoked | Audit a change or plan element by element, prove each one is needed, and cut what is not. |
| `plan-change` | model-invoked | Produce a read-only, code-grounded implementation plan for a change whose what and why are already settled by a ticket, spec, or conversation. |
| `pr` | model-invoked | Use when writing a PR body, or when a pull request needs its summary, evidence, checks, review route, rollback, security surface, scope, or merge danger made reviewable. |
| `prototype` | model-invoked | Build a throwaway prototype to answer a design question. |
| `research` | model-invoked | Investigate a question against high-trust primary sources and capture the findings as a Markdown file in the repo. |
| `retro` | user-invoked | Conduct a retrospective on a coding session. |
| `scaffold-exercises` | model-invoked | Create exercise directory structures with sections, problems, solutions, and explainers that pass linting. |
| `security-review` | model-invoked | Security pass over a change, separate from a general code review. |
| `setup-harness` | user-invoked | Set up a repo's engineering harness: one install command, one check command, CI, hooks, secret scanning, dependency audit, branch protection, and an AGENTS.md operating manual. |
| `setup-pre-commit` | model-invoked | Set up a fast, staged-file pre-commit hook that formats and lints only staged files and runs a quick typecheck, with full tests, secret scanning, and dependency audit in CI or pre-push. |
| `setup-skills` | user-invoked | Configure this repo's context for the engineering skills: issue tracker, triage label vocabulary, and domain doc layout. |
| `tdd` | model-invoked | Test-driven development. |
| `teach` | user-invoked | Teach the user a new skill or concept, within this workspace. |
| `to-questionnaire` | user-invoked | Turn a decision you can't fully answer into a questionnaire for someone else to fill in. |
| `to-spec` | user-invoked | Turn the current conversation into a spec and publish it to the project issue tracker: no interview, just synthesis of what you've already discussed. |
| `to-tickets` | user-invoked | Break a plan, spec, or the current conversation into a set of tracer-bullet tickets, each declaring its blocking edges, published to the configured tracker (edges as text in one file per ticket locally, or native blocking links on a real tracker). |
| `triage` | user-invoked | Move issues and external PRs through a state machine of triage roles, categorise, verify, grill if needed, and write agent-ready briefs. |
| `verify-change` | model-invoked | Verify a change with static checks, focused tests, integration, runtime proof, and a diff audit, recording command and observed result. |
| `wait-what` | user-invoked | Stop. |
| `wayfinder` | user-invoked | Plan a huge chunk of work (more than one agent session can hold) as a shared map of decision tickets on your issue tracker, and resolve them one at a time until the way to the destination is clear. |
| `wizard` | model-invoked | Generate an interactive bash wizard that walks a human through steps only they can perform. |
| `writing-for-agents` | model-invoked | Writing documents for agents. |

<!-- END GENERATED SKILL INVENTORY -->
