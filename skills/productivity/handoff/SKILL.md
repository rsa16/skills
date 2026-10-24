---
name: handoff
description: Write a durable handoff document another agent can continue from.
argument-hint: "What will the next session be used for?"
disable-model-invocation: true
---

# Handoff

Write a handoff document that lets a fresh agent continue the work without the original conversation. The next agent has the document, the repository, and the artifacts it points to. It does not have your memory of what happened, what you rejected, or why.

A handoff is not a transcript and not a summary of the conversation. It is a working brief: what is true now, what was decided, what already failed, and what to do next. Use it when work moves to a new session, a new directory, a new harness, or a colleague, or when a side task forks away from the main thread.

## Track the work

Open a todo list before drafting, using the harness's todo tool (OpenCode: `todowrite`; Claude Code: `TodoWrite`; Codex: `update_plan`): one item per template section and one per redaction pass. Keep exactly one item `in_progress`, and mark a section `completed` only when its content is written and sourced, not when you start recalling it. Mark a section that does not bear on the focus `completed` only when it says "none" or "not applicable" with a reason.

The list is a session aid: the saved handoff file is the deliverable, and no section survives in the next session unless it is written down.

## Rules

1. **Save to the OS temporary directory, not the workspace.** Use `$TMPDIR` when set, otherwise `/tmp`, and `%TEMP%` on Windows. Never write the handoff into the repository, because it is session state, not project content, and it may carry sensitive context. Give the file a descriptive name, for example `handoff-<task>-<date>.md`. **Write it privately:** run `umask 077` before writing, use `install -m 600`, or create a private directory with `mktemp -d` and write inside it, so other local users cannot read the file. Tell the user the exact path you wrote. When the handoff is no longer needed, delete it; if it must stay, say that it remains and where.
2. **Reference artifacts, do not restate them.** Specs, plans, ADRs, issues, commits, PRs, diffs, and research notes already own their content. Point to each one by path or URL and say in one line why it matters to this task. Do not copy its body, its acceptance criteria, or its diff into the handoff. If a fact lives only in the conversation, the handoff is the only place it can live, so write it down.
3. **Redact before writing.** Remove secrets, tokens, credentials, connection strings, customer data, and other personally identifiable information (PII). Replace each value with `[redacted: kind]` and record it in the Redactions section. If the next session needs the real value, name where it is held, such as a secret manager entry or an environment variable, never the value itself.
4. **Tailor to the argument.** The argument describes what the next session will focus on. Lead with the state and decisions that matter for that focus, mark the next steps that serve it, and name the skills it will need. Keep every section, but write "none" or "not applicable" rather than padding a section that does not bear on the focus.
5. **Be brief enough to read in one sitting.** Each field is a checklist item, not an essay. Prefer a short list over paragraphs. If the document is growing past a few screens, move detail into an artifact and reference it.

## Template

Use this structure. Adapt the depth to the task, but do not drop a section: an empty section is a finding the next agent needs, and a missing one hides it.

````markdown
# Handoff: <task> for <next session focus>

## Goal and current state

- Goal: <the outcome this work is trying to reach>
- Current state: <what is true now, in one short paragraph or a few bullets>
- Branch, worktree, or directory: <where the work lives>
- Done when: <the observable condition that ends the task>

## Decisions and why

- <decision>: <reason, including the alternative rejected and the constraint that drove it>

## What was tried and failed

- <attempt>: <what happened, and why not to retry it as is>

## Open questions

- <question>: <who can answer it, or what evidence would settle it>

## Artifacts by reference

- <path or URL>: <what it is and why the next session needs it>
- <commit SHA>: <what it changed>

## Exact commands and last known results

```sh
<command as run, including the working directory if it matters>
```

- Last result: <exit code and the observed output, or "not run" with the reason>

## Verification status

- <check>: pass | fail | not run
- Evidence: <the observed result, or the reason the check did not run>
- Not yet verified: <the claim nobody has tested yet>

## Next steps

1. <the next concrete action, in order>
2. <the one after that>

## Suggested skills

- `<skill>`: <why the next session needs it>
- User-invoked skills must be started by the human; the next agent cannot call them.

## Redactions

- <kind of value>: removed from <where it appeared>; the real value lives in <secret manager or environment variable, if the next session needs it>

## Cleanup

- Exact path: <the file path written, for example `$TMPDIR/handoff-<task>-<date>.md`>
- When done: delete it with `rm -f <exact path>`; if it must stay, say where it remains and why
````

## Suggested skills

Name only the skills the next session will actually reach for, and say why. Model-invoked skills can be reached with the Skill tool by name. A user-invoked skill cannot: write it as an instruction to the human, such as "the human should run `/handoff` again before switching directories".

## Completion criterion

The handoff is done when a fresh agent, given only the document and the repository, can state the goal, the current state, the decisions it must not reopen, the attempts it must not repeat, the evidence that does or does not exist, and the next command to run. If any of those requires asking you, the document is not finished.
