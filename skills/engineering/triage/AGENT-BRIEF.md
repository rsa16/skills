# Writing Agent Briefs

An agent brief is a structured comment posted on a GitHub issue or PR when it moves to `ready-for-agent`. It is the authoritative specification that an AFK agent will work from. The original body and discussion are context: the agent brief is the contract.

The brief states **what the agent should do**, which stretches to both surfaces: for an issue, that's building the change from nothing; for a PR, it's what's left to do *to the existing diff*: finish it, close gaps, address review points. Same principles either way; the PR example below shows the difference.

## Principles

### Durability over precision

The issue may sit in `ready-for-agent` for days or weeks. The codebase will change in the meantime. Write the brief so it stays useful even as files are renamed, moved, or refactored.

- **Do** describe interfaces, types, and behavioral contracts
- **Do** name specific types, function signatures, or config shapes that the agent should look for or modify
- **Don't** put file paths or line numbers in the summary or current behavior:
  they go stale
- **Do** name modules, types, and durable behavior instead of files when
  describing what must change
- **Don't** assume the current implementation structure will remain the same

The Constraints field is the exception: naming a file or module that the change
must not touch is durable enough to survive refactors, so keep that boundary
specific.

### Behavioral, not procedural

Describe **what** the system should do, not **how** to implement it. The agent will explore the codebase fresh and make its own implementation decisions.

- **Good:** "The `SkillConfig` type should accept an optional `schedule` field of type `CronExpression`"
- **Bad:** "Open src/types/skill.ts and add a schedule field on line 42"
- **Good:** "When a user runs `/triage` with no arguments, they should see a summary of issues needing attention"
- **Bad:** "Add a switch statement in the main handler function"

### Complete acceptance criteria

The agent needs to know when it's done. Every agent brief must have concrete, testable acceptance criteria. Each criterion should be independently verifiable.

- **Good:** "Running `gh issue list --label needs-triage` returns issues that have been through initial classification"
- **Bad:** "Triage should work correctly"

### Explicit scope boundaries

State what is out of scope. This prevents the agent from gold-plating or making assumptions about adjacent features.

### Verifiable and bounded

A brief an agent cannot verify is not ready. Every brief names the exact commands that prove the work and the expected result of each, states the constraints the agent must stay inside, says what to report back, and says when to stop rather than expand scope. If those sections cannot be filled, the issue is not `ready-for-agent`; take it back to triage.

### Redact before writing

A brief, note, or issue comment is posted to the issue tracker and may be visible to collaborators. Never paste secrets, credentials, tokens, customer identifiers, or personal data into a brief, note, or issue comment. Cite the location only, such as the file, environment variable, or secret manager entry, and use a placeholder such as `$TOKEN` or `[redacted: kind]`. If the agent needs the real value, it reads it from the named location, never from the brief.

## Template

```markdown
## Agent Brief

**Category:** bug / enhancement
**Severity:** critical / high / medium / low
**Priority:** P0 / P1 / P2 / P3
**Security-sensitive:** yes / no, with reason
**Redactions:** none, or the values replaced with a placeholder and where the real value is held
**Summary:** one-line description of what needs to happen

**Current behavior:**
Describe what happens now. For bugs, this is the broken behavior.
For enhancements, this is the status quo the feature builds on.

**Desired behavior:**
Describe what should happen after the agent's work is complete.
Be specific about edge cases and error conditions.

**Key interfaces:**
- `TypeName`: what needs to change and why
- `functionName()` return type: what it currently returns vs what it should return
- Config shape: any new configuration options needed

**Acceptance criteria:**
- [ ] Specific, testable criterion 1
- [ ] Specific, testable criterion 2
- [ ] Specific, testable criterion 3

**How to verify:**
- `exact command` -> expected output or exit code
- Manual step -> what to observe

Name the command, not "run the tests". Include the expected result for each.

**Constraints:**
- Dependencies: none, or the one approved addition and why
- Public contracts: API, CLI, event, config, or exported type that must not change
- Migrations: none, or the forward and back path
- Do not touch: files, modules, or behaviors outside this change (name the
  file or module boundary that must hold)

**Report back:**
- Files changed, with a one-line purpose for each
- Every check run, its exact command, and the observed result, including anything not run and why
- Remaining risks and anything left unverified

**Stop and report:**
Stop and report instead of proceeding when the work expands past this brief:
a new behavior, a new dependency, a schema or data migration, a public
contract change, a security-sensitive change, crossing the named security
boundary in this brief, an architectural change, or a problem larger than the
brief. State what was found, why it crosses the line, the options, and what
has been done so far.

**Out of scope:**
- Thing that should NOT be changed or addressed in this issue
- Adjacent feature that might seem related but is separate
```

## Examples

### Good agent brief (bug)

```markdown
## Agent Brief

**Category:** bug
**Severity:** low
**Priority:** P2
**Security-sensitive:** no: docs-only truncation fix; no request path or data touched
**Redactions:** none; synthetic descriptions and fixture text only
**Summary:** Skill description truncation drops mid-word, producing broken output

**Current behavior:**
When a skill description exceeds 1024 characters, it is truncated at exactly
1024 characters regardless of word boundaries. This produces descriptions
that end mid-word (e.g. "Use when the user wants to confi").

**Desired behavior:**
Truncation should break at the last word boundary before 1024 characters
and append "..." to indicate truncation.

**Key interfaces:**
- The `SkillMetadata` type's `description` field: no type change needed,
  but the validation/processing logic that populates it needs to respect
  word boundaries
- Any function that reads SKILL.md frontmatter and extracts the description

**Acceptance criteria:**
- [ ] Descriptions under 1024 chars are unchanged
- [ ] Descriptions over 1024 chars are truncated at the last word boundary
      before 1024 chars
- [ ] Truncated descriptions end with "..."
- [ ] The total length including "..." does not exceed 1024 chars

**How to verify:**
- `npm test -- skill-description` -> all description cases pass, exit code 0
- `npm test -- skill-description --truncation` -> the new boundary cases pass
- Render a fixture description of 1030 chars -> output ends with "..."
  and is at most 1024 chars

**Constraints:**
- Dependencies: none; no new packages
- Public contracts: `SkillMetadata` keeps its current shape
- Migrations: none
- Do not touch: the 1024 character limit, multi-line descriptions, or any
  other frontmatter field

**Report back:**
- Files changed, with a one-line purpose for each
- The test commands above with their observed results
- Any description shape that still truncates awkwardly, and the risk it carries

**Stop and report:**
Stop and report if the fix needs a new dependency, a change to
`SkillMetadata`, or a different truncation limit.

**Out of scope:**
- Changing the 1024 char limit itself
- Multi-line description support
```

### Good agent brief (enhancement)

```markdown
## Agent Brief

**Category:** enhancement
**Severity:** medium
**Priority:** P2
**Security-sensitive:** no: local markdown files and triage notes only; no auth, data, or integration surface
**Redactions:** none; synthetic concept names and issue links only
**Summary:** Add `.out-of-scope/` directory support for tracking rejected feature requests

**Current behavior:**
When a feature request is rejected, the issue is closed with a `wontfix` label
and a comment. There is no persistent record of the decision or reasoning.
Future similar requests require the maintainer to recall or search for the
prior discussion.

**Desired behavior:**
Rejected feature requests should be documented in `.out-of-scope/<concept>.md`
files that capture the decision, reasoning, and links to all issues that
requested the feature. When triaging new issues, these files should be
checked for matches.

**Key interfaces:**
- Markdown file format in `.out-of-scope/`: each file should have a
  `# Concept Name` heading, a `**Decision:**` line, a `**Reason:**` line,
  and a `**Prior requests:**` list with issue links
- The triage workflow should read all `.out-of-scope/*.md` files early
  and match incoming issues against them by concept similarity

**Acceptance criteria:**
- [ ] Closing a feature as wontfix creates/updates a file in `.out-of-scope/`
- [ ] The file includes the decision, reasoning, and link to the closed issue
- [ ] If a matching `.out-of-scope/` file already exists, the new issue is
      appended to its "Prior requests" list rather than creating a duplicate
- [ ] During triage, existing `.out-of-scope/` files are checked and surfaced
      when a new issue matches a prior rejection

**How to verify:**
- `npm test -- out-of-scope` -> all cases pass, exit code 0
- Close a test enhancement as wontfix -> `.out-of-scope/<concept>.md` exists
  with the decision, reason, and issue link
- Re-run triage on a matching issue -> the prior rejection is surfaced

**Constraints:**
- Dependencies: none; use the existing parser and file helpers
- Public contracts: the triage role names and label strings do not change
- Migrations: none; new files are additive
- Do not touch: `.out-of-scope/` files that already exist for other concepts,
  or the issue tracker configuration

**Report back:**
- Files changed, with a one-line purpose for each
- The test and manual commands above with their observed results
- Any concept that matched two prior rejections, and how the ambiguity was handled

**Stop and report:**
Stop and report if the work needs a new dependency, a tracker permission, or
a change to the role names.

**Out of scope:**
- Automated matching (human confirms the match)
- Reopening previously rejected features
- Bug reports (only enhancement rejections go to `.out-of-scope/`)
```

### Good agent brief (PR)

For a PR, "Current behavior" describes the state of the diff, and the brief asks the agent to finish or fix it rather than build from scratch.

```markdown
## Agent Brief

**Category:** enhancement
**Severity:** medium
**Priority:** P1
**Security-sensitive:** no: output formatting only; no auth, storage, or third-party surface touched
**Redactions:** none; synthetic command output only
**Summary:** Finish the contributor's `--json` output flag for `triage list`

**Current behavior:**
The PR adds a `--json` flag that serializes the issue list to JSON. The happy
path works and the diff matches the project's command structure. Two gaps
remain: errors are still printed as human text (not JSON), and the new flag has
no test coverage.

**Desired behavior:**
With `--json`, all output (including errors) is well-formed JSON on stdout,
and the command's exit codes are unchanged. The existing human-readable output
is untouched when the flag is absent.

**Key interfaces:**
- The command's error path should emit `{ "error": string }` under `--json`
  instead of the plain-text error
- Reuse the existing serializer the PR already added; don't introduce a second

**Acceptance criteria:**
- [ ] `triage list --json` emits valid JSON for both success and error cases
- [ ] Exit codes match the non-JSON command
- [ ] A test covers the `--json` success output and one error case
- [ ] Default (non-JSON) output is byte-for-byte unchanged

**How to verify:**
- `triage list --json` -> valid JSON on stdout, exit code 0
- `triage list --json --bad-flag` -> `{ "error": string }` on stdout, same
  exit code as the non-JSON command
- `triage list --json | jq .` -> parses without error
- `npm test -- triage-list` -> all cases pass, exit code 0

**Constraints:**
- Dependencies: none; use the serializer already in the diff
- Public contracts: the JSON success shape stays as the PR defined it; other
  commands keep their current output
- Migrations: none
- Do not touch: the non-JSON output path, other commands, or the exit-code map

**Report back:**
- Files changed, with a one-line purpose for each
- The commands above with their observed results
- Anything the contributor left unverified, and the risk it carries

**Stop and report:**
Stop and report if the work needs a second serializer, a change to the JSON
success shape, or a change to another command.

**Out of scope:**
- Adding `--json` to any other command
- Changing the JSON shape of the success payload the PR already defined
```

### Bad agent brief

```markdown
## Agent Brief

**Summary:** Fix the triage bug

**What to do:**
The triage thing is broken. Look at the main file and fix it.
The function around line 150 has the issue.

**Files to change:**
- src/triage/handler.ts (line 150)
- src/types.ts (line 42)
```

This is bad because:
- No category, severity, or priority
- Vague description ("the triage thing is broken")
- References file paths and line numbers that will go stale
- No acceptance criteria
- No verification commands or expected results
- No constraints on dependencies, contracts, migrations, or files to leave alone
- No report-back shape and no stop condition
- No scope boundaries
- No description of current vs desired behavior
