#!/usr/bin/env bash
set -euo pipefail

# Upstream calls two skills ask-matt and setup-matt-pocock-skills. Here they are
# ask-skills and setup-skills. This re-applies the rename after pulling an
# upstream file, so mechanically-renamed skills can still be synced wholesale.
# Safe to run any time: it is a no-op when the old ids are already gone.

cd "$(dirname "$0")/.."

files="$(grep -rlE 'setup-matt-pocock-skills|ask-matt' skills .agents 2>/dev/null || true)"
if [ -z "$files" ]; then
  echo "no upstream skill ids left to rewrite"
  exit 0
fi

printf '%s\n' "$files" | xargs sed -i \
  -e 's/setup-matt-pocock-skills/setup-skills/g' \
  -e 's/ask-matt/ask-skills/g'

printf 'rewrote upstream ids in:\n%s\n' "$files"
