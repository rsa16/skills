---
name: security-review
description: "Security pass over a change, separate from a general code review. Use when the user asks for a security review, threat model, or risk assessment of a diff, branch, PR, or uncommitted work; when a change touches authentication, authorization, sessions, payments, PII or other sensitive data, file uploads, deserialization, raw SQL, shell or process execution, secrets and credentials, or third-party integrations and webhooks."
---

# Security Review

A dedicated security pass over a change. It reviews trust boundaries, identity, data, secrets, dependencies, and destructive operations, and reports only findings the reader can act on.

General correctness, naming, structure, readability, and style are out of scope. Call the Skill tool with "code-review" for those. This pass runs beside that review for security-sensitive changes, it does not replace it.

## Track the work

Open a todo list before mapping the attack surface, using the harness's todo tool (OpenCode: `todowrite`; Claude Code: `TodoWrite`; Codex: `update_plan`): one item per process step, plus one per checklist area you judge in scope. Keep exactly one item `in_progress`, and mark an area `completed` only after you have read its code and can state either a finding or why it does not apply. Add areas surfaced by the diff and mark ones you rule out `cancelled` with the reason.

The list is a session aid: the report with proven findings and severities is the deliverable, and a `completed` item is not a checked boundary.

## Inputs

Pin the change before reading code: a commit, branch, tag, merge-base, or the working tree. Prefer the same fixed point the user or the surrounding review uses. Record the command you reviewed, for example `git diff origin/main...HEAD`, and the changed files.

List the entry points the change touches: HTTP routes, message consumers, CLI commands, scheduled jobs, webhooks, file parsers, database queries, and anything that crosses a process, network, tenant, or privilege boundary. If you cannot name the entry point, you have not found the trust boundary yet.

**Redact every secret in quotes and notes.** Write `<REDACTED>` in its place. Do not copy tokens, keys, cookies, or personal data into the report.

## Process

1. **Map the attack surface.** For each entry point, name who can reach it, what they control, and what privilege the code runs with. Note where untrusted input enters and where it leaves the system.
2. **Walk the checklist** below against the changed code and the callers it relies on. Read the implementation, not the commit message or the author's summary.
3. **Prove each finding.** Build a concrete path from attacker-controlled input to a security consequence. If you cannot write the steps, it is not a finding yet.
4. **Rate severity** using impact and reachability together.
5. **Report** in the format below, worst first.

## Checklist

### Authentication and authorization boundaries

- Is every new entry point authenticated, including internal, admin, debug, and batch paths?
- Is authorization checked server side on each object and action, not only in the UI or client?
- Can a caller reach another user's or tenant's object by changing an identifier (IDOR), a header, or a claim?
- Are session, token, cookie, and API key lifetimes, scopes, revocation, and storage appropriate?
- Does the change trust a role, email, header, or token claim that the caller can influence?
- Are privilege changes and impersonation audited and restricted?

### Input validation and output encoding

- Is untrusted input validated at the boundary for type, shape, length, range, and allowed values?
- Are SQL and other queries parameterised, with no string-built query or identifier from input?
- Is shell or process execution avoided, and where present, is input passed as arguments without a shell, with an allowlist?
- Are file uploads checked for type, size, content, name, and storage path, then stored outside the web root or served with safe headers?
- Is deserialization of untrusted data avoided (pickle, `yaml.load`, Java serialization, `eval`, unsafe JSON revivers), or restricted to a safe format?
- Is output encoded for its context (HTML, attribute, URL, JavaScript, SQL, shell), with a trusted sanitizer where rich text is allowed?
- Are CSRF, SSRF, open redirect, path traversal, and prototype pollution addressed where the change exposes them?

### Secrets

- Are credentials, tokens, private keys, and connection strings kept out of source, fixtures, logs, errors, client bundles, and test snapshots?
- Are secrets read from the environment or a secret store, scoped narrowly, and rotated on exposure?
- Did the change add a secret to commit history or a public artifact, and is it already live?
- Are secrets compared in constant time where timing matters, and are they never placed in URLs?
- Do error messages and telemetry avoid echoing secret values?

### Data exposure

- Does a response, log, metric, trace, or error include PII, credentials, internal identifiers, or more fields than the caller needs?
- Is access to personal and regulated data minimised, justified, and covered by the change's purpose?
- Are new fields classified as sensitive, and are they encrypted in transit and at rest where required?
- Does a mass-assignment path let a caller set fields they should not control?
- Are deleted, exported, or cached copies of sensitive data handled as carefully as the primary store?

### Dependency and supply-chain risk

- Does the change add or upgrade a dependency, and is it necessary, maintained, and from the expected registry?
- Is the package name correct (typosquatting), and is the version pinned with a lockfile change reviewed?
- Does the dependency run install scripts or fetch code at build or runtime?
- Are known vulnerabilities in the changed dependency and its transitive tree checked, with the result recorded?
- Does a third-party integration use least-privilege scopes, verify webhook signatures, validate TLS, and receive only the data it needs?
- Can an upstream or third-party response cause code execution, SSRF, or unbounded resource use?

### Irreversible operations

- Does the change delete, overwrite, migrate, truncate, or otherwise destroy data, and is there a backup or reversal path?
- Are destructive operations gated by explicit confirmation, a dry run, or a bounded blast radius?
- Are retries idempotent, and can a partial failure leave inconsistent state or duplicate a payment or side effect?
- Can an attacker trigger the operation repeatedly, out of order, or with an elevated scope?
- Are migrations, feature flags, and rollbacks ordered so the system stays safe at every intermediate state?

## Findings

Every finding carries all five fields. No field, no finding.

```
Severity: Critical | High | Medium | Low
Location: path/to/file.ext:line (or tight range)
Exploit scenario: who can do what, with which input or request, and what they gain
Evidence: the code, config, or command output that shows the path, with secrets redacted
Correction: the focused change that closes the path, not a redesign
```

Rate severity from impact and reachability together:

- **Critical**: unauthenticated or low-privilege remote compromise, mass data exposure, payment or credential theft, or destructive action across tenants.
- **High**: authenticated privilege escalation, single-tenant sensitive data exposure, code execution behind a common role, or a live secret.
- **Medium**: exposure or bypass that needs unusual conditions, chained steps, or a narrow role, with real but limited impact.
- **Low**: defence in depth, hardening, or an information leak with little direct impact.

## Rules

- **No theoretical findings.** A finding needs a concrete exploit scenario and evidence from the code under review. "This could be risky" without a path is not a finding. Drop it or state it as uncertainty in the clean-review section.
- **Do not invent findings** to look thorough. A clean result is valid and useful.
- **Do not pad severity.** If the path needs admin access that already implies the impact, say so and rate it accordingly.
- **Inspect beyond the diff** where trust crosses it: callers, middleware, config, serializers, and the tests that are supposed to prove the boundary.
- **Do not fix silently.** This is a review. Report the correction; apply it only if the brief asks for a fix, and then re-run the relevant checks.
- **Route consequential findings to a human.** Confirmed Critical or High findings, live secrets, and decisions about accepting security risk go to the user before merge or deployment, unless the brief explicitly says otherwise.

## Clean review

When no finding survives, say so plainly and do not invent replacements. Record:

- **Checked:** the checklist sections walked, the entry points and trust boundaries inspected, and the commands or tests run.
- **Uncertain:** what you could not verify from the repository, such as deployed configuration, secret-store state, third-party dashboard settings, production data flows, runtime behaviour, or checks that were not run.
- **Residual risk:** the areas where a clean result depends on an assumption you could not test.

A clean review with named uncertainty is trustworthy. A clean review that claims more than was checked is not.
