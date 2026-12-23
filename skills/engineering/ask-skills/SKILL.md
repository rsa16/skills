---
name: ask-skills
description: Ask which skill or flow fits your situation.
disable-model-invocation: true
---

# Ask Skills

Ask-skills maps flows to skill files.

**Source of truth:** each entry is a summary. The linked `SKILL.md` wins; read it before stating what a skill does or recommending a skip.

Most work runs along the **main flow**; on-ramps merge onto it.

## Main flow: idea → ship

1. **Sharpen the idea.** `/grill-with-docs` grills and records `GLOSSARY.md` and ADRs; without one, `/grill-me`.

2. **Prototype the unclear.** `/prototype` answers one design question; `/handoff` carries it out and the answer back.

3. **Shape the build.** Multi-session: `/to-spec` then `/to-tickets`; `/plan-change` plans a settled ticket. Then `/implement` (one ticket, fresh context) or `/implement-spec` (whole spec, one branch).

4. **Prove and review.** `/tdd` one red-green slice at a time. `/verify-change` records exact commands and results. `/code-review` reviews Standards and Spec with severity, evidence, and a merge recommendation. `/code-readability` refactors for readability and maintainability. `/minimal-change` audits a diff bigger than the problem. `/pr` shapes the PR body: checks, review order, rollback, security, scope.

   - `/security-review` is the security pass beside code review; `/triage` lists the minimum security-sensitive routing surface, and `security-review` goes broader.

5. **Close the loop.** `/retro` proposes measurable changes to the agent's environment.

### Context hygiene

Keep steps 1 to 3 in **one unbroken context window**; each `/implement` starts fresh from the ticket. Boundary: see [PHASE-BOUNDARIES.md](PHASE-BOUNDARIES.md).

## On-ramps

- **Bugs piling up** → `/triage`: triage roles and agent-ready briefs; don't triage `to-tickets` output.
- **Something's broken** → `/diagnosing-bugs`: tight red loop, diagnose, fix with a regression test, then `/retro`.
- **A huge, foggy effort** → `/wayfinder`: map decision tickets, resolve until clear; hands off to `/to-spec`, not `/implement`.

## Upkeep and vocabulary

- `/improve-codebase-architecture` surfaces deepening opportunities.
- `/domain-modeling` records invariants and hard-to-reverse decisions.
- `/codebase-design` is the deep-module vocabulary for interfaces, seams, and dependencies.

## Standalone

Off the main flow: `/grilling`, `/research`, `/to-questionnaire`, `/wizard`, `/wait-what`, `/teach`, `/writing-for-agents`.

## Setup

- `/setup-skills`: issue tracker, triage labels, domain docs.
- `/setup-harness`: establish the harness once per repo, after `/setup-skills`.

## One-off tools

No flow routes here: `/setup-pre-commit`, `/git-guardrails-claude-code`, `/scaffold-exercises`, `/migrate-to-shoehorn`.

## Skill inventory

Generated from each skill's frontmatter. **Invocation** is `user-invoked` or `model-invoked`. This table is an index, not a source of truth. Run `./scripts/build-router.sh` after any skill change.

<!-- BEGIN GENERATED SKILL INVENTORY -->

| Skill | Invocation | Description |
| --- | --- | --- |
| `ask-skills` | user-invoked | Ask which skill or flow fits your situation. |
| `code-readability` | model-invoked | Refactor existing code for human readability and maintainability without changing behavior. |
| `code-review` | model-invoked | Two-axis review: Standards (repo coding standards) and Spec (the originating issue, spec, or ticket criteria), run as parallel sub-agents with severity, evidence, and a merge recommendation. |
| `codebase-design` | model-invoked | Shared vocabulary for designing deep modules. |
| `diagnosing-bugs` | model-invoked | Diagnosis loop for hard bugs and performance regressions. |
| `domain-modeling` | model-invoked | Build and sharpen a project's domain model. |
| `git-guardrails-claude-code` | model-invoked | Set up Claude Code hooks to block dangerous git commands (push, reset --hard, clean, branch -D, etc.) before they execute. |
| `grill-me` | user-invoked | A relentless interview to sharpen a plan or design. |
| `grill-with-docs` | user-invoked | A relentless interview to sharpen a plan or design, which also creates docs (ADR's and glossary) as we go. |
| `grilling` | model-invoked | Grill the user relentlessly about a plan, decision, or idea. |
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
