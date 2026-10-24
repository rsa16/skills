---
name: research
description: Investigate a question against high-trust primary sources and capture the findings as a Markdown file in the repo. Use when the user wants a topic researched, docs or API facts gathered, or reading legwork delegated to a background agent.
---

# Research

Research answers a decision, it does not build an archive. Spin up a **background agent** to read while you keep working, and give it this contract: it comes back with claims tied to sources, stated confidence, and a clear statement of what would change the answer.

## Track the work

Open a todo list before searching, using the harness's todo tool (OpenCode: `todowrite`; Claude Code: `TodoWrite`; Codex: `update_plan`): one item per question the answer must settle, and one per source tier you intend to consult. Keep exactly one item `in_progress`, and mark a question `completed` only when it has a cited answer or an explicit negative finding, not when you start reading. Add questions that surface mid-research and mark dead ends `cancelled`.

The background agent gets the same instruction in its brief. The list is a session aid: the cited Markdown file is the deliverable.

## Source hierarchy

Before searching, decide what kind of source owns the answer. Prefer, in order:

1. Official documentation and reference manuals for the product or standard.
2. Source code of the version in use, including tests that show intended behaviour.
3. Specifications, RFCs, schemas, and changelogs that define the contract.
4. First-party APIs, CLI help, and release notes.
5. High-quality secondary sources: maintainer write-ups, conference talks, well-sourced books and articles.

A secondary source can point you at a primary one, but it never replaces it when the primary source is available. Record the source type next to each citation so the reader can see how close it is to the thing that owns the fact. If only a secondary source exists, say so.

## Citation rule

Every claim cites the source that owns it. A citation is a link, the source type from the hierarchy above, and, where the fact can drift, the version or date it applies to. For example: "README at v2.3.0" or "RFC 9110, section 9.3.1". If you cannot cite it, it is not a finding: drop it or mark it explicitly as unverified.

Prefer a link a fresh agent can open without the original conversation. Quote the smallest passage that supports the claim when the source is long. Do not cite a search results page, an aggregator, or model memory as the owner of a fact.

## Conflicting sources and confidence

When sources disagree, surface the disagreement instead of averaging it. State each position, the preferred source, and the reason. The preferred source is usually the one closer to the top of the hierarchy, newer, or authoritative for the version in use. If the conflict cannot be resolved from evidence, mark it unresolved and say what evidence would settle it.

For each answer, record confidence with the evidence behind it:

- **confirmed**: a primary source states it directly, or you reproduced it against the code or API.
- **likely**: primary sources imply it, or a strong secondary source says it and no primary source contradicts it.
- **unclear**: sources are missing, stale, ambiguous, or in conflict.

Confidence applies to the answer as a whole and to any individual claim that carries risk. Do not promote a claim to confirmed because several secondary sources repeat it.

## Negative findings

Record what you looked for and did not find, because absence is evidence. Say what would have been there if the answer were different, and which sources you checked. State what would change the answer: a newer version, a different configuration, a source you could not access, or a decision the user has not made. This is also where you record a positive result that rests on an assumption.

## Redaction

Research notes can leak. Before writing, remove secrets, credentials, tokens, private keys, customer identifiers, and personal data. Cite the location of a secret, never its value. If the answer depends on a secret or a private system, describe the shape of the dependency and redact the value. When in doubt, redact and say that you did.

## Stop condition

Stop when the decision that prompted the research is answerable. That means the answer, its confidence, and the conditions that would overturn it are clear enough for the reader to act. Do not keep reading to exhaust every tangent. If a tangent could change the decision, name it as an open question rather than chasing it. If the question itself is too broad to answer in one sitting, narrow it with the user before continuing.

## Output

Write one Markdown file. Save it where the repo already keeps such notes; match the existing convention, and if there is none, put it somewhere sensible and say where. Use this template:

```markdown
# <question>

## Question

The decision this research unblocks, and any scope boundary.

## Answer

The direct answer first. One confidence label (confirmed, likely, or unclear) and the evidence that justifies it.

## Evidence

Numbered claims, each with its source type, link, and the version or date where it matters.

1. Claim. ([source](link), official docs, v2.3.0)
2. ...

## Caveats

What limits the answer: unavailable sources, assumptions, version drift, and any conflicting source with the preferred source and the reason.

## What would change the answer

The evidence, version, configuration, or decision that would overturn the answer. Include negative findings here: what was looked for and not found, and where.

## Open questions

Questions the research could not settle, each with the evidence that would settle it. Say "none" rather than omitting the section.
```

Keep the note readable in one sitting. The reader should be able to act on it without opening the sources; the citations are there to check the work, not to replace the answer.
