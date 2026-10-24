---
name: implement-spec
description: "Implement the result of /to-spec and /to-tickets in code."
disable-model-invocation: true
---

You have been provided a spec. This spec should have tickets associated with it, describing how to implement the spec.

The issue tracker should have been provided to you. If not, tell the user to run `/setup-skills`.

The goal is the entire spec implemented on a single **integration branch**, with every ticket resolved the way the issue tracker closes work.

The tickets are not a list of steps. They are a **task graph** with blocking relationships between them. This means there is always a **frontier** of tickets which are ready to be grabbed.

## Track the work

Keep a todo list for this session, using the harness's todo tool (OpenCode: `todowrite`; Claude Code: `TodoWrite`; Codex: `update_plan`): one item per step below, plus one item per ticket currently in flight, kept in sync with the frontier. Keep exactly one item `in_progress` per agent, and mark an item `completed` only when its evidence exists, not when it is dispatched. Add tickets as the frontier grows and mark abandoned work `cancelled`.

The list is per-session and dies with the context window. The durable progress record is still the source of truth for resuming, so update it before every dispatch and after every merge.

## Safe concurrency

Work the frontier with **safe concurrency**. Parallelism is safe only when the tickets in flight have **disjoint touch sets**: no shared module, file, or public contract. Shared modules, shared files, and public contracts are serialised, even when the tickets look behaviourally independent. If two touch sets overlap and you cannot tell how much, treat them as shared and serialise.

Do not rewrite the tickets to express this order. Record the serialisation in the **progress record**. If the ticket graph itself is wrong, stop and ask the human to amend it.

## The touch-set map

Before dispatching any implementer, build a **touch-set map** from the tickets:

- For each ticket, record the modules, files, named symbols, and public contracts it changes. A missing or vague touch set counts as shared.
- Mark every pair whose touch sets overlap.
- The dispatchable frontier is the ready tickets whose touch sets are disjoint from every ticket already in flight. Start only those; queue the rest.

The map lives in the progress record and is revised when a ticket is split, merged, or found to touch more than its ticket said. A ticket that grows into another ticket's touch set is a stop condition: pause one of them and report it.

## The progress record

Maintain a durable progress record that a fresh session can resume from, in the place the tracker configures for long builds: an issue comment on the spec, or `PROGRESS.md` beside the local tickets. Update it after every merge and before every dispatch. It captures:

- per-ticket status: pending, in flight, merged, or blocked;
- verification evidence for each finished ticket: the command and the observed result;
- open risks, including unresolved conflicts and unverified criteria;
- the next frontier: the tickets that are ready and disjoint, in the order they should run.

On resume, read the record first, then reconcile it against the tracker and the branches. Reconcile, do not assume.

Communication to and from subagents should be sparse. Communicate primarily through **context pointers**: to the spec, tickets, the progress record, research notes, and previous commits. Don't duplicate information already available via pointers.

**Implementer subagents** should be run in the background where their touch sets are disjoint. Keep only the safe frontier in flight.

## The merger brief

The **merger subagent** has a narrow brief: review the diff, run the checks, resolve conflicts, and make no feature changes. It does not refactor, rename, add tests, delete debug output, or fix the ticket beyond keeping the merge coherent. If a check is red or the diff does not match the ticket, it returns the ticket to its implementer instead of fixing it.

Conflicts are resolved by keeping both sides: the integration branch's merged work and the ticket's changes. A conflict that needs a decision about behaviour, scope, or an acceptance criterion is a stop condition, not a merge judgement. The merger records every resolution and its re-run checks in the progress record.

## Steps

1. Read the spec, tickets, and progress record. Build the touch-set map and write the first dispatchable frontier into the progress record.

2. (optional) Use an **exploration subagent** to conduct any exploration required by the tickets - relevant codebase files or external documentation. Ensure the exploration subagent can save files - it should save its markdown notes in a directory outside the repo, accessible by all future subagents. This lets **implementer subagents** focus on implementation rather than exploration.

3. Create the integration branch and record it in the progress record. If the issue tracker closes work through PRs, or the user asks for one, open a draft PR after the first merge in step 5 (a branch with no commits ahead of main can't open one), marked as closing the spec and tickets.

4. Use **implementer subagents** to implement the dispatchable frontier, each in its own worktree on its own branch. Each implementer subagent:
   - confirms its worktree is based on the integration branch before starting, and resets onto it if not;
   - reads its ticket's acceptance criteria and implements them as written. Implementers cannot edit the spec, tickets, or acceptance criteria. If a criterion is wrong, ambiguous, or impossible, stop and report it; never change it to match the code;
   - calls the Skill tool with `tdd` to build the ticket;
   - runs the ticket's verification commands and records the exact command and observed result;
   - merges the integration branch tip into its own branch before reporting done;
   - reports its verification evidence and open risks for the progress record.

5. Gate every finished ticket before merge. An implementer's completion is a claim, not evidence. A **merger subagent** reviews the ticket diff against its acceptance criteria and touch set, prepares the candidate integration state with the ticket merged, and re-runs the relevant checks on the integration branch. Only a fully green candidate advances the integration branch. If any check is red, the merge is blocked, the integration branch is left untouched, the ticket goes back to its implementer, and the failure is recorded. Record each ticket's command and observed result in the progress record.

6. If this changes the **frontier** of available tickets, kick off more **implementer subagents** for the new tickets, but only those with disjoint touch sets. Update the progress record with the new frontier and keep overlapping tickets queued. This is safe concurrency: more work in flight only when the touch sets allow it.

7. Once all tickets are merged, call the Skill tool with `verify-change` on the integration branch. Fix any red or missing check before continuing, then call the Skill tool with `code-review`. Fix all issues raised by the code review in a single **implementer subagent**, and re-run `verify-change` if those fixes changed code.

8. Before the PR is marked ready, check the merged tickets and diff for high-risk change: authentication, authorization, payments, data migration, destructive operations, or a public API break. If any is present, stop and ask the human for explicit approval, and record who approved and what they approved in the progress record. Without that approval, leave the PR in draft.

9. If a draft PR exists, call the Skill tool with `verify-change` on the current integration tip before marking the PR ready. A run from step 7 counts only if nothing has changed since; after any fix, conflict resolution, or approval condition, run it again. Then mark the PR ready for review. Otherwise, resolve each ticket the way the issue tracker closes work, and report the integration branch. Report the progress record location so the next session can resume.

10. Clean up all **implementer subagent** worktrees.
