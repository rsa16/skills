# Skills

My agent skills: a working library I edit, not a curated product.

Started as a copy of [Matt Pocock's skills](https://github.com/mattpocock/skills) (MIT, see [LICENSE](./LICENSE)), reworked for how I actually work. Skills here are prose instructions for coding agents, so they work with any harness that reads `SKILL.md`: OpenCode, Claude Code, Codex, and anything else on the [Agent Skills](https://agentskills.io) standard.

## Install

Link every skill into the local directories your harnesses read:

```bash
./scripts/link-skills.sh
```

That creates one symlink per skill into `~/.config/opencode/skills` and `~/.agents/skills`, so `git pull` is the only update step. Re-run it after adding, renaming, or deleting a skill. It replaces real directories of the same name, leaves skills from other sources alone, and prunes links left behind by renames.

There is a Claude Code / Codex plugin manifest in [`.claude-plugin/plugin.json`](./.claude-plugin/plugin.json) if you would rather install this repo on another machine than symlink it. Bump `version` there to ship an update.

## Layout

| Bucket | Contents |
| --- | --- |
| [`skills/engineering/`](./skills/engineering/README.md) | Daily code work: grilling, specs, tickets, TDD, review, architecture. |
| [`skills/productivity/`](./skills/productivity/README.md) | Non-code workflow: handoff, teaching, writing for agents. |
| [`skills/in-progress/`](./skills/in-progress/README.md) | Beta. Works, not yet trusted, can change without warning. |
| [`skills/misc/`](./skills/misc/README.md) | One-off setup tools that don't earn a daily slot. |

Start with [`ask-skills`](./skills/engineering/ask-skills/SKILL.md) if you don't know which one fits: it maps the flows.

## Adding a skill

1. Create `skills/<bucket>/<name>/SKILL.md` with `name` and `description` frontmatter.
2. Decide who can reach it. User-invoked means only the human can type it: add `disable-model-invocation: true` and `policy.allow_implicit_invocation: false` in `agents/openai.yaml`. Model-invoked is the default, and its `description` carries the trigger phrasing. See [`.agents/invocation.md`](./.agents/invocation.md).
3. Add it to the bucket's `README.md`, and to `ask-skills` if it is user-reachable.
4. Run `./scripts/link-skills.sh`.

## Keeping up with upstream

Everything here came from one commit of `mattpocock/skills`. [UPSTREAM.md](./UPSTREAM.md) records what is still vendored, what has forked, and how to sync without clobbering local edits.

```bash
./scripts/sync-upstream.sh
```
