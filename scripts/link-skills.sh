#!/usr/bin/env bash
set -euo pipefail

# Link every skill in this repo into the local skill directories used by each
# agent harness:
#   - ~/.config/opencode/skills: OpenCode
#   - ~/.agents/skills: Codex and other Agent Skills-compatible harnesses
#   - add ~/.claude/skills to DESTS if you install Claude Code
#
# Each entry is a symlink into this repo, so a `git pull` is all that's needed
# to keep installed skills current. Re-run after adding, removing, or renaming
# a skill. `deprecated/` is skipped: retired skills should not load.

REPO="$(cd "$(dirname "$0")/.." && pwd)"
DESTS=("$HOME/.config/opencode/skills" "$HOME/.agents/skills")

names=()
srcs=()
while IFS= read -r -d '' skill_md; do
  src="$(dirname "$skill_md")"
  names+=("$(basename "$src")")
  srcs+=("$src")
done < <(find "$REPO/skills" -name SKILL.md -not -path '*/node_modules/*' -not -path '*/deprecated/*' -print0 | sort -z)

for DEST in "${DESTS[@]}"; do
  # If $DEST is a symlink that resolves into this repo, we'd end up writing the
  # per-skill symlinks back into the repo's own skills/ tree. Detect and bail
  # out instead of polluting the working copy.
  if [ -L "$DEST" ]; then
    resolved="$(readlink -f "$DEST")"
    case "$resolved" in
      "$REPO"|"$REPO"/*)
        echo "error: $DEST is a symlink into this repo ($resolved)." >&2
        echo "Remove it (rm \"$DEST\") and re-run; the script will recreate it as a real dir." >&2
        exit 1
        ;;
    esac
  fi

  mkdir -p "$DEST"

  for i in "${!names[@]}"; do
    name="${names[$i]}"
    src="${srcs[$i]}"
    target="$DEST/$name"

    if [ -e "$target" ] && [ ! -L "$target" ]; then
      echo "replacing real directory $target" >&2
      rm -rf "$target"
    fi

    ln -sfn "$src" "$target"
    echo "linked $name -> $src ($DEST)"
  done

  # Drop symlinks left behind by a renamed or deleted skill. Only touches links
  # that point into this repo, so skills installed from other sources survive.
  while IFS= read -r -d '' link; do
    case "$(readlink "$link")" in
      "$REPO"/*) rm -f "$link"; echo "pruned stale link $link" ;;
    esac
  done < <(find "$DEST" -maxdepth 1 -xtype l -print0)
done
