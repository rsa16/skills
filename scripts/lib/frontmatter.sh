#!/bin/sh
# Shared YAML frontmatter helpers for the skill scripts. POSIX shell, awk,
# and coreutils only. Source this file after resolving the repo path; it
# defines read_frontmatter, frontmatter_value, and unquote.
#
# Usage:
#   . "$REPO/scripts/lib/frontmatter.sh"

# Print the YAML frontmatter body, excluding the `---` fences. Non-zero if the
# file does not start with `---` or never closes it.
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
# indented continuation lines, so a present but empty block reads as empty.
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
  _fm_value="$1"
  case "$_fm_value" in
    \"*\") _fm_value="${_fm_value#\"}"; _fm_value="${_fm_value%\"}" ;;
    \'*\') _fm_value="${_fm_value#\'}"; _fm_value="${_fm_value%\'}" ;;
  esac
  printf '%s\n' "$_fm_value"
}
