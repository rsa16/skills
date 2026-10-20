#!/usr/bin/env bash
set -euo pipefail

# Show what upstream changed since the last sync, without touching the working
# tree. Review the list, then pull the paths recorded as `vendored` in
# UPSTREAM.md:
#
#   git checkout upstream/main -- skills/engineering/tdd
#   ./scripts/upstream-ids.sh
#
# Never pull a path recorded as `forked`: that overwrite would discard your edits.

REPO="$(cd "$(dirname "$0")/.." && pwd)"
cd "$REPO"

BASE="$(sed -n 's/^.*Last synced from upstream:\*\* `\([0-9a-f]\{40\}\)`.*$/\1/p' UPSTREAM.md)"
if [ -z "$BASE" ]; then
  echo "error: could not read the last synced SHA from UPSTREAM.md" >&2
  exit 1
fi

git fetch --no-tags --quiet upstream main:refs/remotes/upstream/main
HEAD_SHA="$(git rev-parse upstream/main)"

if [ "$BASE" = "$HEAD_SHA" ]; then
  echo "up to date with upstream ($(git rev-parse --short "$HEAD_SHA"))"
  exit 0
fi

echo "last synced: $(git rev-parse --short "$BASE")"
echo "upstream:    $(git rev-parse --short "$HEAD_SHA")"
echo
echo "upstream changes since then:"
git diff --stat "$(git rev-parse "$BASE:skills")" "$(git rev-parse "$HEAD_SHA:skills")" || true
echo
echo "skill directories added or removed upstream:"
comm -13 \
  <(git ls-tree -r --name-only "$BASE:skills" | grep '/SKILL.md$' | sed 's|/SKILL.md$||' | sort) \
  <(git ls-tree -r --name-only "$HEAD_SHA:skills" | grep '/SKILL.md$' | sed 's|/SKILL.md$||' | sort) \
  | sed 's/^/  added:   /' || true
comm -23 \
  <(git ls-tree -r --name-only "$BASE:skills" | grep '/SKILL.md$' | sed 's|/SKILL.md$||' | sort) \
  <(git ls-tree -r --name-only "$HEAD_SHA:skills" | grep '/SKILL.md$' | sed 's|/SKILL.md$||' | sort) \
  | sed 's/^/  removed: /' || true
