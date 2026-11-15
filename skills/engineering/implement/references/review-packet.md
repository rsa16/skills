# Review packet template

Write the packet at this shape. Start at the title: no preamble and no restating of the headings.

````markdown
# Review packet: <ticket title>

**Ticket:** #123 · <one-line intent>

## What changed

<2 to 4 sentences in the project's domain language: the behaviour that is different now.>

## Flow

<The smallest before and after visual that makes the change legible: a call tree, request sequence, state transition, data flow, or diff sketch. Derive it from the diff and the callers you read, not from memory. One visual, scaled to the change.>

## How it fits

- **Callers and consumers:** <who reaches this code and what they now get>
- **Contracts and boundaries:** <routes, events, exports, schemas, storage>
- **Left untouched:** <adjacent code and refactors deliberately not taken>

## Design choices

- Chose <X> over <Y> because <reason>. <Only consequential choices; omit the section when there are none.>

## Acceptance criteria

1. <criterion, quoted from the ticket>: met | unmet

## Evidence and checks

- **Before:** <one red per acceptance criterion: the test name and the failure text it produced; "no seam, stopped" or "non-code edit, untested" where no red applies>
- **After:** <the passing test or observed behaviour>

| Level | Command | Observed result |
| --- | --- | --- |
| Static | `<command>` | <observed result> |
| Focused | `<command>` | <observed result> |
| Integration | `<command>` | <observed result> |
| Runtime | `<command>` | <observed result> |
| Diff audit | `git diff HEAD` | <observed result> |

## How to review

1. `<path>`: <what to read for>

**Highest risk:** <area>, because <failure it could cause>.

## Staged

```text
<git diff --cached --stat output>
```

Not staged: <anything deliberately left in the working tree, or "nothing">

## Remaining risk and unverified

- <what could still break, and how it would be detected>
- <anything you could not prove, and the missing evidence or environment>

## Commit message

```text
<subject in the repository's log style>

<body: what changed and why, with the ticket reference>
```
````
