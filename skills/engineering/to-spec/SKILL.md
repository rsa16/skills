---
name: to-spec
description: "Turn the current conversation into a spec and publish it to the project issue tracker: no interview, just synthesis of what you've already discussed."
disable-model-invocation: true
---

This skill takes the current conversation context and codebase understanding and produces a spec. Do NOT interview the user; just synthesize what you already know.

The issue tracker and triage label vocabulary should have been provided to you. If not, tell the user to run `/setup-skills`.

## Track the work

Open a todo list before step 1 with one item per step below, using the harness's todo tool (OpenCode: `todowrite`; Claude Code: `TodoWrite`; Codex: `update_plan`). Keep exactly one item `in_progress`, and mark a step `completed` only when its output exists (the seams, the written spec, the published issue), not when you start it. Add steps discovered while exploring and mark abandoned ones `cancelled`.

The list is a session aid: the published spec is the deliverable, and a `completed` item is not a published artifact.

## Process

1. Explore the repo to understand the current state of the codebase, if you haven't already. Use the project's domain glossary vocabulary throughout the spec, and respect any ADRs in the area you're touching.

2. Sketch out the seams at which you're going to test the feature. Existing seams should be preferred to new ones. Use the highest seam possible. If new seams are needed, propose them at the highest point you can. The fewer seams across the codebase, the better - the ideal number is one.

Check with the user that these seams match their expectations.

3. Write the spec using the template below. Prefer the smallest set of prioritised outcomes that makes the change decidable. Length is not a quality signal. For every acceptance criterion, state the evidence that would prove it, and make sure an independent reviewer could check it without trusting the author or reading the implementation. Record assumptions, risks, and deferrals with the conditions that would trigger them.

4. Check the spec against the template before publishing: every acceptance criterion is independently verifiable, every deferral has a trigger, and verification and rollback are present. If a section does not apply, say so rather than padding it. Then publish the spec to the project issue tracker. Apply the `ready-for-agent` triage label - no need for additional triage.

<spec-template>

## Problem Statement

The problem that the user is facing, from the user's perspective.

## Solution

The solution to the problem, from the user's perspective.

## Prioritised Outcomes

A short, prioritised list of observable outcomes, highest priority first. Each outcome describes a change for a user or system that can be seen or measured, not an implementation task. Use user story form only when it makes the actor or benefit clearer:

1. As an <actor>, I want <feature>, so that <benefit>

<user-story-example>
1. As a mobile bank customer, I want to see balance on my accounts, so that I can make better informed decisions about my spending
</user-story-example>

State how each outcome can be observed. Stop when the change is decidable; omit low-value variants and repetitions.

## Acceptance Criteria

A prioritised list, highest priority first. Every criterion must be independently verifiable: a reviewer can confirm it from the stated evidence without trusting the author or reading the implementation. State the observable result, not the implementation step.

- [ ] <criterion>, verified by <command, test, or observation>

If a criterion cannot be checked independently, rewrite it or remove it. The criteria are the contract; implementation decisions explain how the change meets them.

## Non-Functional Requirements

The measurable constraints that matter for this change: performance, reliability, accessibility, observability, compatibility, and operability. State limits and the conditions under which they apply. If there are none beyond the existing baseline, say so.

## Security and Authorization Boundaries

Who may perform which actions, on which resources, and under which conditions. Cover trust boundaries, authentication and authorization, secrets, sensitive data, dependencies, and irreversible operations. State what is explicitly out of bounds.

## Data and Migration Notes

Data created, read, changed, retained, or deleted; schema and event changes; backfill and migration order; compatibility during rollout; and data-loss risk. State whether the migration is reversible. If there are no data changes, say so.

## Implementation Decisions

A list of implementation decisions that were made. This can include:

- The modules that will be built/modified
- The interfaces of those modules that will be modified
- Technical clarifications from the developer
- Architectural decisions
- Schema changes
- API contracts
- Specific interactions

Do NOT include specific file paths or code snippets. They may end up being outdated very quickly.

Exception: if a prototype produced a snippet that encodes a decision more precisely than prose can (state machine, reducer, schema, type shape), inline it within the relevant decision and note briefly that it came from a prototype. Trim to the decision-rich parts, not a working demo, just the important bits.

## Assumptions and Risks

Assumptions the spec relies on, with the evidence that supports them, and the risk if each is wrong. Name the condition that would invalidate the spec and what to do then. Record open questions only when they block a decision.

## Verification Plan

How each acceptance criterion will be proven, and at which level: static check, focused test, integration, runtime, or manual inspection. Use the highest existing seam. Describe what makes a good test (external behavior, not implementation details), which modules will be tested, and prior art for those tests.

| Acceptance criterion | Verification and evidence |
| --- | --- |
| <criterion> | <exact command, test, or observation and the result it must show> |

State what cannot be verified and why. A failing or skipped check blocks completion unless the spec explains why it cannot run.

## Rollback

How to undo or disable the change if it fails: revert, feature flag, migration down, restore, or data repair. State what rollback cannot recover and whether it is safe after data has been written. If rollback is impossible, say so.

## Out of Scope and Deferrals

What this spec does not cover. For each deferred item, record the condition that would trigger it, for example "Defer X until Y" or "Revisit when Z". A deferral without a trigger is an open risk, not a decision.

## Further Notes

Any further notes about the feature.

</spec-template>
