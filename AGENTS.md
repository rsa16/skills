# Working in this repo

A personal library of agent skills, forked from `mattpocock/skills`. The skills are prose: edits to them change agent behaviour directly, so treat a `SKILL.md` change like a code change with no tests.

## Layout

Skills live in bucket folders under `skills/`:

- `engineering/`: daily code work
- `productivity/`: daily non-code workflow tools
- `misc/`: one-off tools, not daily drivers

Every skill is a directory containing `SKILL.md`, and usually `agents/openai.yaml` for Codex UI metadata. Supporting reference files live inside the skill that owns them.

## Invariants

- Every `SKILL.md` has `name` (matching its directory name) and `description` frontmatter.
- Every skill is either **user-invoked** (`disable-model-invocation: true` plus `policy.allow_implicit_invocation: false` in `agents/openai.yaml`) or **model-invoked** (neither). A skill must be consistent across harnesses. Rationale and phrasing rules: [.agents/invocation.md](./.agents/invocation.md).
- `description` differs by class. User-invoked: a one-line summary for a human reading a slash-command list, no trigger lists. Model-invoked: rich trigger phrasing ("Use when the user wants..., mentions..., asks...") so auto-invocation fires.
- Every skill appears in its bucket `README.md` and in [`ask-skills`](./skills/engineering/ask-skills/SKILL.md). When you add, rename, or remove one, update both: a router that never mentions a skill, or still routes to a dead one, is worse than no router.
- Cross-skill dependencies are an instruction to call the Skill tool by name (`Call the Skill tool with "grilling"`), not a path-style link. A user-invoked skill cannot be called that way, so point the human at it instead.
- Multi-phase skills carry the one sentence `Track the phases with your harness's todo tool; a todo is not evidence.` near the top. To authors that means the harness tool names (OpenCode `todowrite`, Claude Code `TodoWrite`, Codex `update_plan`), with exactly one item in progress and an item completed only when its output exists. A todo is never a substitute for the skill's report, matrix, or progress record.
- Run `./scripts/link-skills.sh` after adding, renaming, or removing a skill.
- No em-dashes in prose. Upstream files already follow this, so it keeps upstream diffs honest about what actually changed.
- `docs/agents/` holds repo-level agent configuration written by `setup-skills`. There is no per-skill `docs/` tree: upstream keeps one hand-written page per skill, this repo does not, so don't invent skill pages or add doc-sync steps.

## Checks

Run `./scripts/check-skills.sh` after adding, renaming, or removing a skill. It validates frontmatter, name-to-directory matching, invocation parity, `agents/openai.yaml` presence, bucket README coverage, `ask-skills` coverage, and duplicate names. It also enforces the skill budgets: 1,200 body words per target skill, 40 description words, a 10,000 aggregate total, and a `.budget-exempt` ratchet that defers a target's budget until its exemption file is deleted. It fails on any exact paragraph of 60 words or more shared by two `SKILL.md` files, on a relative link that does not resolve, and on generated router drift via `./scripts/build-router.sh --check`. CI runs the same check on every push and pull request.

## Agent skills

### Issue tracker

Issues and specs live in GitHub Issues on `rsa16/skills`. See `docs/agents/issue-tracker.md`.

### Triage labels

The five canonical triage roles map directly to labels of the same name. See `docs/agents/triage-labels.md`.

### Domain docs

Single-context: `GLOSSARY.md`, `docs/domain.md`, and `docs/adr/` at the repo root, created lazily. See `docs/agents/domain.md`.

## Upstream

[UPSTREAM.md](./UPSTREAM.md) is the source of truth for what came from upstream.

- Do not edit a path marked **vendored** except to take a newer upstream copy.
- After taking upstream files, run `./scripts/upstream-ids.sh` to re-apply the local skill renames.
- If you change a vendored skill in a way you want to keep, move it to the **forked** table in the same commit.
- Keep the MIT notice in `LICENSE` and keep the attribution line in `README.md`.
