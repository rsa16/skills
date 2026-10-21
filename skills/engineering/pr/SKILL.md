---
name: pr
description: "Use when writing a PR body."
metadata:
  credits:
    skill: show-me
    author: Dex Horthy
    organisation: Humanlayer
    url: "https://github.com/humanlayer/skills/blob/main/plugins/show-me/skills/show-me/SKILL.md"
---

# Pull Requests

A PR body is the change's evidence packet. A reviewer should be able to judge the change without reconstructing what you ran, how to read it, or how to undo it.

Use this template for writing the PR body:

```markdown
## Summary

<diagram, diff-sketch, or tree>

## Evidence

- **Before:** <screenshot/output/failing test run>
  **After:** <screenshot/output/passing test run>

## Checks

| Command | Observed result |
| --- | --- |
| `<exact command>` | <exit code and the line that proves it> |
| `<command>` | not run: <reason> |

## How to review

1. `<path>`: <what to read for>
2. `<path>`: <what to read for>

**Highest risk:** <area>, because <failure it could cause>.

## Rollback

**Path:** <revert, feature flag, migration down, restore, or data repair>

<exact step or command>

## Security

- **Authentication and authorization:** <change, or not applicable: reason>
- **Data exposure:** <change, or not applicable: reason>
- **Input handling and request paths:** <change, or not applicable: reason>
- **Secrets:** <change, or not applicable: reason>
- **Dependencies:** <change, or not applicable: reason>

## Scope

- <deliberately not in this PR, with an issue link or a reason>

## Merge Danger

**Door:** <one-way or two-way>

<optional: description>

**Blast Radius:** <one-word description>

<optional: potential ramifications of merge>
```

## Sections

Skip all preambles and keep prose brief. Use the user's domain language from `GLOSSARY.md`. Missing evidence is worse than a short section: write "not run" or "not applicable" with a reason rather than leaving a gap or guessing.

### Summary

Pick the smallest view that makes the key point clear.

- Show logic or an algorithm as pseudocode:

```text
on(save)
  if content is unchanged
    return cached result
  write new content
  return fresh result
```

- Show runtime control flow as a call tree:

```text
submitForm
  createSession
    persistPrompt
    launchAgent
  navigateToSession
```

- Show UI structure as a component tree, including state and module boundaries that matter:

```text
<SessionPage> (apps/example/src/routes/session.tsx)
  useSessionEvents()
  <SessionToolbar>
    <RunSkillButton> (packages/ui)
```

- Show file responsibility or a broad refactor as a shallow file tree:

```text
src/
├── commands/       # parses user actions
├── sessions/       # owns session state
└── transport/      # sends API requests
```

- Show component interaction, control flow, or data flow with Mermaid:

```mermaid
sequenceDiagram
    participant User
    participant UI
    participant Daemon
    User->>UI: choose command
    UI->>Daemon: send expanded prompt
    Daemon-->>UI: stream result
```

- Use `diff` when the point is what changes and the surrounding shape already exists. Match the diff shape to the topic.

For a component change:

```diff
 <SessionPage>
   useSessionEvents()
   <SessionToolbar>
+    <RunSkillButton />
   <SessionTimeline>
+    <SkillResultCard />
```

For a file-layout change:

```diff
 src/
 ├── commands/
+│   └── show-me.ts       # expands the slash command
 ├── sessions/
-└── transport.ts
+└── transport/
+    ├── client.ts
+    └── stream.ts
```

For a call-tree or call-stack change:

```diff
 submitForm
   createSession
     persistPrompt
+    expandSkillMention
     launchAgent
-  navigateToSession
+  navigateToSession
+    subscribeToEvents
```

For a state or control-flow change:

```diff
 on(save)
-  write content
+  if content is unchanged
+    return cached result
+  write new content
+  invalidate cache
```

- Show the whole block when most of it is new, when omitted context would hide ownership or order, or when the user needs a copyable target shape:

```ts
function expandSkill(command: string): string {
  const skillName = command.slice(1);
  return `use the ${skillName} skill`;
}
```

#### Guidance

Place each visual next to the short text it supports. Keep only the calls, files, props, states, and boundaries needed to answer the user's current question or the options to resolve the current discussion point.

You may use one of these, you may use several, it is unlikely you will use all of them. Use your judgement and don't overwhelm the user.

### Evidence

Concrete evidence that the change works. Show a before and after.

Screenshots are S-tier - when the environment is set up for it and the change is visual.

Execution-based evidence is A-tier. Test results, console output. Show the exact test that now fails and passes, using pseudocode.

### Checks

List the commands you actually ran and what they printed. Copy the command as it was run, including the directory or working directory when it matters. Record the observed result, not the expected one: the exit code plus the line that proves it, for example `exit 0, 219 files checked`, `12 passed, 0 failed`, or `HTTP 201`.

A check that was not run is a row, never an omission. Write `not run` and the reason: a missing credential, a service you cannot reach, a suite that does not exist for this file. "Probably fine" is not a reason, and a green check from before your last edit is stale. Re-run the commands before marking the PR ready, or say that you did not.

Do not paste long logs. Keep the proving line and link the artifact if a reviewer needs the rest. When the evidence is thin, call the Skill tool with `verify-change` before writing this section.

### How to review

Give the reviewer a route, not a file inventory. Name the read order and why each stop matters:

```markdown
1. `src/orders/refund.ts`: the new decision path and the only behaviour change.
2. `src/orders/refund.test.ts`: the cases that pin it.
3. `src/api/refunds.ts`: the caller that now depends on it.
```

Then name the highest-risk area and the failure it could cause. Point at the exact file or function, and say what a reviewer should check there: an auth branch, a migration that rewrites a column, a retry that can double-submit. "Review carefully" is not a risk area.

### Rollback

Say how to undo the change if it goes wrong after merge. Pick the mechanism that applies and give the exact step:

- **Revert:** the commit or PR to revert, and whether the revert is clean or needs a follow-up.
- **Feature flag:** the flag name, its default, and who can turn it off.
- **Migration down:** the down command, plus what happens to data written under the new schema.
- **Restore:** the backup or snapshot to restore from, and the acceptable data loss window.
- **Data repair:** the script or query, whether it is idempotent, and how to confirm it worked.

If none of these can undo the change, say so and name the forward fix. That is a one-way door: call it out here as well as under Merge Danger.

### Security

State the security surface in five lines, even when the answer is boring:

- **Authentication and authorization:** new or changed access checks, roles, tokens, or session behaviour.
- **Data exposure:** PII, secrets, or internal detail that could now reach logs, errors, responses, exports, or a third party.
- **Input handling and request paths:** untrusted input validated at the boundary, and request forgery, SSRF, path traversal, and open redirect considered wherever a request, URL, or file path is built from input.
- **Secrets:** credentials added, removed, rotated, or moved, and whether anything sensitive appears in the diff or the fixtures.
- **Dependencies:** new, upgraded, or removed packages, lockfile changes, and the audit result.

When a line does not apply, write `not applicable` with a reason: "no request path is touched", "the change is a docs-only edit". Every claim here is tied to something you observed, such as the diff, a passing check, or a grep for the new log line. Do not assert a security property you did not check. If the PR needs a claim that cannot be observed, stop and ask a human instead of writing reassurance.

### Scope

Name what is deliberately not in this PR. Adjacent bugs, refactors, follow-up tickets, and known limitations belong here, each with an issue link or a reason. This stops a reviewer from reading a missing piece as an oversight, and stops the PR from growing to cover it. Also state the one thing the PR does, so the boundary is clear from both sides.

### Merge Danger

Describe whether it's a one-way or two-way door. You can walk back through two-way doors, but not one-way doors. A PR that is cheap to roll back is lower risk. Changes that involve destructive actions or hard-to-reverse decisions are one-way doors.

The blast radius is the potential impact or scope of the changes introduced by this PR. Consider all possibilities. Examples are layout shift, breakages for consumers, mobile responsiveness, etc.
