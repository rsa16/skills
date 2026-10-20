#!/usr/bin/env bash
set -euo pipefail

# Show what upstream changed since the last sync, without touching the working
# tree. Review the list, then pull the paths recorded as `vendored` in
# UPSTREAM.md:
#
#   git checkout upstream/main -- skills/engineering/tdd
#
# Never pull a path recorded as `forked`: that overwrite would discard your edits.

REPO="$(cd "$(dirname "$0")/.." && pwd)"
cd "$REPO"

git fetch --no-tags --quiet upstream main:refs/remotes/upstream/main

echo "upstream: $(git rev-parse --short upstream/main)"
echo
echo "changed under skills/, upstream vs here:"
git diff --stat "$(git rev-parse HEAD:skills)" "$(git rev-parse upstream/main:skills)" || true
echo
echo "new or removed skill directories upstream:"
comm -13 \
  <(git ls-tree -r --name-only HEAD:skills | grep '/SKILL.md$' | sed 's|/SKILL.md$||' | sort) \
  <(git ls-tree -r --name-only upstream/main:skills | grep '/SKILL.md$' | sed 's|/SKILL.md$||' | sort) \
  | sed 's/^/  added:   /' || true
comm -23 \
  <(git ls-tree -r --name-only HEAD:skills | grep '/SKILL.md$' | sed 's|/SKILL.md$||' | sort) \
  <(git ls-tree -r --name-only upstream/main:skills | grep '/SKILL.md$' | sed 's|/SKILL.md$||' | sort) \
  | sed 's/^/  removed: /' || true
