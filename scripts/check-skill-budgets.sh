#!/bin/sh
set -eu

# Enforce the skill-body budgets described in the context-economy spec.
# Dependency-free: POSIX shell and coreutils only (plus awk, as in
# check-skills.sh). Run from anywhere; paths resolve from this script.
#
# Checks:
#   - body words after the closing frontmatter fence, printed per skill
#   - the nine target skills are capped at 1,200 body words and 40
#     description words while they have no `.budget-exempt` file
#   - the nine target skills total at most 10,553 body words once every
#     exemption is gone (the ratchet closes when the last exemption is deleted)
#   - no paragraph of 60 words or more appears verbatim in two SKILL.md files
#   - the retired tracking phrase "Open a todo list before" appears nowhere
#   - every relative link in a SKILL.md or references/*.md resolves to an
#     existing file; absolute URLs, anchors, mailto, and template placeholders
#     are ignored
#
# A `.budget-exempt` file defers both budgets for that skill, so the prefactor
# can land before the content tickets shrink the body. Nothing else is skipped.

REPO="$(cd "$(dirname "$0")/.." && pwd)"
. "$REPO/scripts/lib/frontmatter.sh"
BODY_CEILING=1200
TOTAL_CEILING=10553
DESCRIPTION_CEILING=40
DUPLICATE_WORDS=60

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT HUP INT TERM

errors=0
target_count=0
target_total=0
target_exempt=0
targets="ask-skills code-review wayfinder verify-change implement minimal-change codebase-design pr setup-harness"

fail() {
  printf 'error: %s\n' "$*" >&2
  errors=$((errors + 1))
}

# Print the text after the closing frontmatter fence. Files without
# frontmatter are treated as all body.
read_body() {
  awk '
    NR == 1 && $0 == "---" { frontmatter = 1; next }
    frontmatter == 1 && $0 == "---" { frontmatter = 2; next }
    frontmatter != 1 { print }
  ' "$1"
}

# Print the frontmatter `description` value. A block scalar yields its
# non-empty indented continuation lines, matching check-skills.sh.
read_description() {
  _fm_frontmatter="$(read_frontmatter "$1")" || return 0
  frontmatter_value "$_fm_frontmatter" description
}

is_target() {
  for target in $targets; do
    [ "$target" = "$1" ] && return 0
  done
  return 1
}

# --- Per-skill table and budget gates ---------------------------------------

printf '%-30s %10s  %-7s %10s\n' 'skill' 'body' 'exempt' 'desc'
printf '%-30s %10s  %-7s %10s\n' '-----' '----' '------' '----'

for skill_md in "$REPO"/skills/*/*/SKILL.md; do
  [ -f "$skill_md" ] || continue
  skill_dir="$(dirname "$skill_md")"
  name="$(basename "$skill_dir")"

  body_words="$(read_body "$skill_md" | wc -w | tr -d '[:space:]')"
  description="$(unquote "$(read_description "$skill_md")")"
  description_words="$(printf '%s' "$description" | wc -w | tr -d '[:space:]')"

  if [ -f "$skill_dir/.budget-exempt" ]; then
    exempt='yes'
  else
    exempt='no'
  fi

  if is_target "$name"; then
    target_count=$((target_count + 1))
    target_total=$((target_total + body_words))
    if [ "$exempt" = 'yes' ]; then
      target_exempt=$((target_exempt + 1))
    fi
  fi

  printf '%-30s %10s  %-7s %10s\n' "$name" "$body_words" "$exempt" "$description_words"

  if is_target "$name" && [ "$exempt" = 'no' ]; then
    if [ "$body_words" -gt "$BODY_CEILING" ]; then
      fail "skill '$name': body is $body_words words, over the $BODY_CEILING ceiling"
    fi
    if [ "$description_words" -gt "$DESCRIPTION_CEILING" ]; then
      fail "skill '$name': description is $description_words words, over the $DESCRIPTION_CEILING ceiling"
    fi
  fi
done

printf '\ntarget skills: %d/9  exempt: %d  body total: %d words (ceiling %d)\n' \
  "$target_count" "$target_exempt" "$target_total" "$TOTAL_CEILING"

if [ "$target_count" -ne 9 ]; then
  fail "expected 9 target skills, found $target_count"
elif [ "$target_exempt" -eq 0 ]; then
  if [ "$target_total" -gt "$TOTAL_CEILING" ]; then
    fail "target skills total $target_total body words, over the $TOTAL_CEILING aggregate ceiling"
  fi
else
  printf 'aggregate ceiling deferred while %d target skill(s) carry .budget-exempt\n' "$target_exempt"
fi

# --- Duplicate paragraphs across SKILL.md files ----------------------------

# Emit one line per paragraph of 60+ words as `normalized-text<TAB>file`, then
# group by text and report any group that spans two or more files.
for skill_md in "$REPO"/skills/*/*/SKILL.md; do
  [ -f "$skill_md" ] || continue
  awk -v min="$DUPLICATE_WORDS" -v repo="$REPO/" '
    function flush() {
      if (buffer == "") return
      gsub(/[[:space:]]+/, " ", buffer)
      sub(/^ /, "", buffer)
      sub(/ $/, "", buffer)
      words = split(buffer, parts, " ")
      if (words >= min) print buffer "\t" current_file
      buffer = ""
    }
    FNR == 1 {
      flush()
      current_file = FILENAME
      if (index(current_file, repo) == 1) current_file = substr(current_file, length(repo) + 1)
      frontmatter = 0
    }
    FNR == 1 && $0 == "---" { frontmatter = 1; next }
    frontmatter == 1 && $0 == "---" { frontmatter = 2; next }
    frontmatter == 1 { next }
    NF == 0 { flush(); next }
    { buffer = (buffer == "" ? $0 : buffer " " $0) }
    END { flush() }
  ' "$skill_md"
done > "$TMP/paragraphs"

tab="$(printf '\t')"
sort -t "$tab" -k1,1 -k2,2 "$TMP/paragraphs" | awk -F'\t' '
  function report() {
    if (paragraph != "" && files_seen >= 2) {
      print files_seen "\t" file_list "\t" substr(paragraph, 1, 90)
    }
    files_seen = 0
    file_list = ""
    last_file = ""
  }
  $1 != paragraph { report(); paragraph = $1 }
  $2 != last_file {
    files_seen++
    last_file = $2
    file_list = (file_list == "" ? $2 : file_list ", " $2)
  }
  END { report() }
' > "$TMP/duplicates"

while IFS="$tab" read -r files_seen file_list snippet; do
  fail "duplicate paragraph (${files_seen} files: $file_list): $snippet"
done < "$TMP/duplicates"

# --- Retired tracking phrase -----------------------------------------------

# The long "Track the work" block was replaced by one sentence. The retired
# opening phrase must not come back in any skill body.
retired_count=0
for skill_md in "$REPO"/skills/*/*/SKILL.md; do
  [ -f "$skill_md" ] || continue
  if grep -qF 'Open a todo list before' "$skill_md"; then
    fail "${skill_md#"$REPO"/}: contains the retired tracking phrase 'Open a todo list before'"
    retired_count=$((retired_count + 1))
  fi
done
printf 'retired tracking phrase: %d occurrence(s)\n' "$retired_count"

# --- Relative links resolve ------------------------------------------------

for skill_md in "$REPO"/skills/*/*/SKILL.md "$REPO"/skills/*/*/references/*.md; do
  [ -f "$skill_md" ] || continue
  file_dir="$(dirname "$skill_md")"
  rel_file="${skill_md#"$REPO"/}"

  grep -oE '\[[^]]*\]\([^)]*\)' "$skill_md" > "$TMP/links" || true
  while IFS= read -r link; do
    [ -n "$link" ] || continue
    target="${link##*](}"
    target="${target%)}"
    path="${target%%#*}"

    # Ignore absolute URLs, mailto, anchors, and template placeholders such as
    # `[source](link)` in a shape example.
    case "$target" in
      *'://'*|mailto:*) continue ;;
    esac
    case "$path" in
      ''|link|/*|*'<'*|*'>'*|*' '*) continue ;;
    esac

    if [ ! -e "$file_dir/$path" ]; then
      fail "$rel_file: relative link does not resolve: $target"
    fi
  done < "$TMP/links"
done

if [ "$errors" -ne 0 ]; then
  printf '\ncheck-skill-budgets: %d problem(s) found\n' "$errors" >&2
  exit 1
fi

printf 'check-skill-budgets: budgets OK\n'
