#!/usr/bin/env bash
set -euo pipefail

# Generate the skill inventory in the `ask-skills` router from every
# `skills/*/*/SKILL.md` frontmatter. Dependency-free: bash, awk, sed, sort,
# and coreutils only, matching `check-skills.sh`. Runs offline and never
# executes skill content.
#
# Usage:
#   scripts/build-router.sh           rewrite the marked block in place
#   scripts/build-router.sh --check   exit 1 when the block is stale
#
# The block is the table between the two markers below. The flow narrative
# above it is handwritten and is never edited by this script.

REPO="$(cd "$(dirname "$0")/.." && pwd)"
ROUTER="$REPO/skills/engineering/ask-skills/SKILL.md"
BEGIN_MARKER="<!-- BEGIN GENERATED SKILL INVENTORY -->"
END_MARKER="<!-- END GENERATED SKILL INVENTORY -->"

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT HUP INT TERM

usage() {
  printf 'usage: %s [--check]\n' "$(basename "$0")" >&2
}

# Print the YAML frontmatter body, excluding the `---` fences. Non-zero if the
# file does not start with `---` or never closes it. Same parser as
# `check-skills.sh`.
read_frontmatter() {
  awk '
    NR == 1 {
      if ($0 != "---") exit 1
      next
    }
    $0 == "---" { closed = 1; exit }
    { print }
    END { if (!closed) exit 2 }
  ' "$1"
}

# Print the value of a top-level frontmatter key. Only the first match is used.
# A block scalar (`|`, `|-`, `|+`, `>`, `>-`, `>+`) yields its non-empty
# indented continuation lines. Same parser as `check-skills.sh`.
frontmatter_value() {
  printf '%s\n' "$1" | awk -v key="$2" '
    index($0, key ":") == 1 {
      value = substr($0, length(key) + 2)
      sub(/^[[:space:]]+/, "", value)
      sub(/[[:space:]]+$/, "", value)
      if (value ~ /^[|>][-+]?$/) {
        block = 1
        next
      }
      print value
      exit
    }
    block {
      if ($0 ~ /^[[:space:]]*$/) next
      if ($0 ~ /^[[:space:]]+[^[:space:]]/) {
        print $0
        next
      }
      exit
    }
  '
}

# Remove matching single or double quotes around a scalar value.
unquote() {
  local value="$1"
  case "$value" in
    \"*\") value="${value#\"}"; value="${value%\"}" ;;
    \'*\') value="${value#\'}"; value="${value%\'}" ;;
  esac
  printf '%s\n' "$value"
}

# Print the first sentence of a single-line description. A sentence ends at
# `.`, `?`, or `!` followed by whitespace or the end of the line, so an
# abbreviation inside parentheses (`(..., etc.`) does not split the cell.
first_sentence() {
  awk '
    {
      if (match($0, /[.?!]([[:space:]]|$)/)) print substr($0, 1, RSTART)
      else print
      exit
    }
  '
}

# Make a value safe for one markdown table cell: collapse whitespace and
# escape pipes.
table_cell() {
  printf '%s\n' "$1" | tr '\n' ' ' | sed -e 's/[[:space:]]\{1,\}/ /g' -e 's/^ //' -e 's/ $//' -e 's/|/\\|/g'
}

# Print the block body: a blank line, the table, a blank line.
generate_block() {
  printf '\n'
  printf '| Skill | Invocation | Description |\n'
  printf '| --- | --- | --- |\n'

  tab="$(printf '\t')"
  {
    for skill_md in "$REPO"/skills/*/*/SKILL.md; do
      [ -e "$skill_md" ] || continue
      rel_md="${skill_md#"$REPO"/}"

      if ! frontmatter="$(read_frontmatter "$skill_md")"; then
        printf 'error: skill %s: missing or unterminated YAML frontmatter\n' "$rel_md" >&2
        exit 1
      fi

      name="$(unquote "$(frontmatter_value "$frontmatter" name)")"
      description="$(unquote "$(frontmatter_value "$frontmatter" description)")"

      if [ -z "$name" ] || [ -z "$description" ]; then
        printf 'error: skill %s: name and description are required to build the router\n' "$rel_md" >&2
        exit 1
      fi

      if printf '%s\n' "$frontmatter" | grep -qE '^disable-model-invocation:[[:space:]]*true[[:space:]]*$'; then
        invocation='user-invoked'
      else
        invocation='model-invoked'
      fi

      sentence="$(printf '%s\n' "$description" | first_sentence)"
      printf '%s\t| `%s` | %s | %s |\n' \
        "$name" "$(table_cell "$name")" "$invocation" "$(table_cell "$sentence")"
    done
  } | sort -t "$tab" -k1,1 | cut -f2-
  printf '\n'
}

# Fail unless the router contains exactly one begin and one end marker.
require_markers() {
  if [ ! -f "$ROUTER" ]; then
    printf 'error: missing router %s\n' "${ROUTER#"$REPO"/}" >&2
    exit 1
  fi
  local begin_count end_count
  begin_count="$(grep -cxF "$BEGIN_MARKER" "$ROUTER" || true)"
  end_count="$(grep -cxF "$END_MARKER" "$ROUTER" || true)"
  if [ "$begin_count" -ne 1 ] || [ "$end_count" -ne 1 ]; then
    printf 'error: %s must contain exactly one %s and one %s\n' \
      "${ROUTER#"$REPO"/}" "$BEGIN_MARKER" "$END_MARKER" >&2
    exit 1
  fi
}

# Print the current block body, excluding the marker lines.
extract_block() {
  awk -v begin="$BEGIN_MARKER" -v end="$END_MARKER" '
    $0 == begin { in_block = 1; next }
    $0 == end { in_block = 0; next }
    in_block { print }
  ' "$ROUTER"
}

case "${1:-}" in
  '')
    ;;
  --check)
    ;;
  *)
    usage
    exit 2
    ;;
esac

require_markers
generate_block > "$TMP/generated"

if [ "${1:-}" = '--check' ]; then
  extract_block > "$TMP/current"
  if ! diff -u -L 'router (current)' -L 'router (generated)' "$TMP/current" "$TMP/generated" >&2; then
    printf 'error: %s is stale; run ./scripts/build-router.sh\n' "${ROUTER#"$REPO"/}" >&2
    exit 1
  fi
  printf 'build-router: inventory current\n'
  exit 0
fi

awk -v begin="$BEGIN_MARKER" -v end="$END_MARKER" -v block="$TMP/generated" '
  $0 == begin {
    print
    while ((getline line < block) > 0) print line
    close(block)
    in_block = 1
    next
  }
  $0 == end { in_block = 0; print; next }
  in_block { next }
  { print }
' "$ROUTER" > "$TMP/router"

mv "$TMP/router" "$ROUTER"
printf 'build-router: inventory written to %s\n' "${ROUTER#"$REPO"/}"
