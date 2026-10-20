# Working in this repo

A personal library of agent skills, forked from `mattpocock/skills`. The skills are prose: edits to them change agent behaviour directly, so treat a `SKILL.md` change like a code change with no tests.

## Layout

Skills live in bucket folders under `skills/`:

- `engineering/`: daily code work
- `productivity/`: daily non-code workflow tools
- `in-progress/`: beta, may change or disappear
- `misc/`: one-off tools, not daily drivers

Every skill is a directory containing `SKILL.md`, and usually `agents/openai.yaml` for Codex UI metadata. Supporting reference files live inside the skill that owns them.

## Invariants

- Every `SKILL.md` has `name` (matching its directory name) and `description` frontmatter.
- Every skill is either **user-invoked** (`disable-model-invocation: true` plus `policy.allow_implicit_invocation: false` in `agents/openai.yaml`) or **model-invoked** (neither). A skill must be consistent across harnesses. Rationale and phrasing rules: [.agents/invocation.md](./.agents/invocation.md).
- `description` differs by class. User-invoked: a one-line summary for a human reading a slash-command list, no trigger lists. Model-invoked: rich trigger phrasing ("Use when the user wants..., mentions..., asks...") so auto-invocation fires.
- Every skill appears in its bucket `README.md`. User-reachable skills also appear in [`ask-skills`](./skills/engineering/ask-skills/SKILL.md). When you add, rename, or remove one, update both: a router that never mentions a skill, or still routes to a dead one, is worse than no router.
- Cross-skill dependencies are an instruction to call the Skill tool by name (`Call the Skill tool with "grilling"`), not a path-style link. A user-invoked skill cannot be called that way, so point the human at it instead.
- Run `./scripts/link-skills.sh` after adding, renaming, or removing a skill.
- No em-dashes in prose. Upstream files already follow this, so it keeps upstream diffs honest about what actually changed.
- There is no `docs/` tree here. Upstream keeps one hand-written page per skill; this repo does not, so don't invent pages or add doc-sync steps.

## Upstream

[UPSTREAM.md](./UPSTREAM.md) is the source of truth for what came from upstream.

- Do not edit a path marked **vendored** except to take a newer upstream copy.
- After taking upstream files, run `./scripts/upstream-ids.sh` to re-apply the local skill renames.
- If you change a vendored skill in a way you want to keep, move it to the **forked** table in the same commit.
- Keep the MIT notice in `LICENSE` and keep the attribution line in `README.md`.
