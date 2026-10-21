---
name: retro
description: "Conduct a retrospective on a coding session."
disable-model-invocation: true
---

The user has asked for a **retrospective**. You are suggesting improvements to the coding agent's **environment** to improve future runs.

## Steps

1. Call the Skill tool with `writing-for-agents` for the writing style guide.

2. Read the primary sources for the session the user specifies. This may mean searching through session logs on this machine. If the user doesn't specify a session, default to the current one.

3. Measure the session before proposing changes. Pull these from the session log, the review history, and the diff. If the record does not contain a number, mark it **unknown** and say why. Never invent it, and never record it as zero by default.

- **Review time per change**: how long each change waited between the review request and the first review response?
- **Rework after review**: how many review rounds, and how many commits or edits landed after the first review? What did the first review miss?
- **Escaped defects**: what broke after merge, or after the check that should have caught it?
- **Time to accepted merge**: how long from first commit or pull request to a merge someone accepted?
- **Unnecessary diff size**: how many changed lines or files no acceptance criterion required, including files outside the agreed touch set?
- **Maintenance burden**: what does the change cost to keep green? A slow suite, a flaky check, a rule someone must keep updating?

Aimed at the next session, these numbers say whether the process is getting cheaper or just busier.

4. Look for candidates for improvement in these categories.

- **Navigation**: how easy was it for the agent to find the right files? Are there hidden dependencies between files? Would a **navigation pointer** make it easier? _Use when_ the session took a long time to find a piece of information.
- **Automated checks**: are there automated checks that could catch errors the agent made? Linting, typing, tests, filesystem linters? Read the repo's own check command first (its `package.json`/build-tool `lint`/`check` scripts, its CI workflow), so a check that already exists but sits unwired or silently broken is the finding, not a reinvention. A repo with no **guardrail** (no pre-commit hook and no CI job running its lint/typecheck/test command) is itself a finding: an un-linted repo is a standing missed opportunity, not a neutral default. _Use when_ the agent made a mistake an automated check could have caught, or the repo has no guardrail at all.
- **Coding standards**: should the **reviewer agent** be given a new rule to enforce? Should an existing rule be removed or clarified? Classify the violation first: a **mechanical** one (a fixed syntactic pattern, a banned API, an import shape, a file-location rule) gets a deterministic check, full stop: a custom rule in the repo's own linter, a new pre-commit hook, or a new CI job, whichever the repo's language and existing guardrail make cheapest. Default to building the check over writing the rule. Reserve `CODING_STANDARDS.md` for genuine **judgement calls** (cross-file consistency, "matches the surrounding style," anything no guardrail could ever substitute for). _Use when_ the reviewer agent failed to catch a mistake.
- **Global AGENTS.md**: are there any steering instructions that should be moved to coding standards (or automated checks) instead? _Use when_ the AGENTS.md file is particularly large - in the repo OR the user's global scope.
- **Tool economy**: did the agent make expensive tool calls that could be streamlined? Is there any custom tooling (CLI's, MCP's) that is particularly token-inefficient? _Use when_ the agent made an expensive tool call.
- **No-ops**: look for instructions in steering files that don't modify the agent's behavior. _Use when_ the steering files are large and unwieldy.
- **Information access**: look for opportunities to increase the agent's access to information. Teeing dev server logs, readonly access to third-party services. _Use when_ a crucial piece of information was not available to the agent.

5. Prove every proposed guardrail before you name it. Reconstruct the smallest version of the old mistake: the offending input, diff, or file. Run the proposed check against it and record the red result, including the command, the failure, and the message that names the mistake. Then run it against the current state and record green. A check that passes on the old mistake catches nothing, so it is not a guardrail and must not be presented as one. If the proof needs a harness or fixture the repo does not have, report that as the proposal's cost and stop; do not build the harness during the retro.

6. Prefer deleting a no-op rule to adding a new one. A rule that does not change agent behavior costs context on every run and buys nothing. Delete it first. If a new rule would overlap an existing one, sharpen or replace the existing rule instead of stacking a second. Add net-new prose only when nothing already present does the job.

7. Present these candidates to the user, in order of severity, each with its metric evidence, its proof or its unknown, and an action item.

## Action items

A retro ends with action items, not observations. Each one carries:

- **Owner**: a named person or a named agent role. "The team" and "someone" are not owners.
- **Date**: a concrete date by which it lands.
- **Change**: the exact file, check, or command that will differ.
- **Proof**: how the next session can tell it landed. Rerun the check that should now fail on the old mistake, read the rule that should be gone, or run the command that should now exist.

An action with no owner or no date is a wish. Drop it or ask the user to assign it.

## Follow-up

Open the next retro by checking the last one's action items. Rerun the named proof, read the named file, or run the named check, then record each item as **landed**, **not landed**, or **superseded**. A missed item is a finding about the action itself (too vague, no owner, too late), not just a line to carry forward. Fix the action, not only the symptom.

## Reference

### Implementation vs Review

Remember that all work goes through two stages: implementation and review. The implementation agent has the most **context pressure**. They are responsible for exploration, writing code, and debugging failures.

The review agent has the least context pressure - it receives a diff, so no exploration needed. It often does not need to write code or debug.

This means that the review agent should be responsible for imposing coding standards, not the implementation agent.

### Files

You have access to several files in the repo:

- `CLAUDE.md`/`AGENTS.md`: these files are pushed to the context window of any agent working in this repo. They should be used incredibly sparingly, usually only for **navigation pointers** to other files.
- `CODING_STANDARDS.md`: this file is read during review, not implementation. Add **navigation pointers** to docs folders if the standards file gets more than 1,000 lines long.
- Docs: use docs as references files, pointed to by other files. Look for existing docs before writing new ones.
- Skills: use skills for docs (since their description goes into the agent's context window), or for user-invoked commands. Follow the advice in the `writing-for-agents` skill.
