#!/usr/bin/env bash
set -euo pipefail

# Validate the shape of every skill in this repo. Dependency-free: bash and
# coreutils only. Run from anywhere; paths resolve from this script's location.
#
# Checks:
#   - YAML frontmatter has a non-empty `name` and `description`
#   - `name` matches the skill's directory name
#   - `agents/openai.yaml` exists for every skill
#   - invocation parity: `disable-model-invocation: true` in frontmatter implies
#     `policy.allow_implicit_invocation: false` in `agents/openai.yaml`, and the
#     reverse (a model-invoked skill must not disable implicit invocation)
#   - every skill is linked from its bucket README
#   - every skill is mentioned in the `ask-skills` router
#   - the generated inventory block in the `ask-skills` router is current
#   - no two skills share a name

REPO="$(cd "$(dirname "$0")/.." && pwd)"
ROUTER="$REPO/skills/engineering/ask-skills/SKILL.md"
errors=0
count=0

fail() {
  printf 'error: %s\n' "$*" >&2
  errors=$((errors + 1))
}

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
  local value="$1"
  case "$value" in
    \"*\") value="${value#\"}"; value="${value%\"}" ;;
    \'*\') value="${value#\'}"; value="${value%\'}" ;;
  esac
  printf '%s\n' "$value"
}

declare -a seen_names=()
declare -a seen_paths=()

for skill_md in "$REPO"/skills/*/*/SKILL.md; do
  [ -e "$skill_md" ] || continue
  count=$((count + 1))

  skill_dir="$(dirname "$skill_md")"
  dir_name="$(basename "$skill_dir")"
  bucket="$(basename "$(dirname "$skill_dir")")"
  rel_md="${skill_md#"$REPO"/}"

  if ! frontmatter="$(read_frontmatter "$skill_md")"; then
    fail "skill '$dir_name': missing or unterminated YAML frontmatter in $rel_md"
    continue
  fi

  name="$(unquote "$(frontmatter_value "$frontmatter" name)")"
  description="$(unquote "$(frontmatter_value "$frontmatter" description)")"
  user_invoked=0
  if printf '%s\n' "$frontmatter" | grep -qE '^disable-model-invocation:[[:space:]]*true[[:space:]]*$'; then
    user_invoked=1
  fi

  if [ -z "$name" ]; then
    fail "skill '$dir_name': missing name in YAML frontmatter"
  elif [ "$name" != "$dir_name" ]; then
    fail "skill '$dir_name': frontmatter name '$name' does not match directory name '$dir_name'"
  else
    previous=""
    if [ "${#seen_names[@]}" -gt 0 ]; then
      for i in "${!seen_names[@]}"; do
        if [ "${seen_names[$i]}" = "$name" ]; then
          previous="${seen_paths[$i]}"
          break
        fi
      done
    fi
    if [ -n "$previous" ]; then
      fail "duplicate skill name '$name': $previous and $rel_md"
    else
      seen_names+=("$name")
      seen_paths+=("$rel_md")
    fi
  fi

  case "$description" in
    ""|"|"|">"|"|-"|">-")
      fail "skill '$dir_name': missing description in YAML frontmatter"
      ;;
  esac

  openai_yaml="$skill_dir/agents/openai.yaml"
  if [ ! -f "$openai_yaml" ]; then
    fail "skill '$dir_name': missing agents/openai.yaml"
  elif grep -qE '^[[:space:]]*allow_implicit_invocation:[[:space:]]*false[[:space:]]*$' "$openai_yaml"; then
    if [ "$user_invoked" -eq 0 ]; then
      fail "skill '$dir_name': agents/openai.yaml sets policy.allow_implicit_invocation: false but SKILL.md lacks disable-model-invocation: true"
    fi
  elif [ "$user_invoked" -eq 1 ]; then
    fail "skill '$dir_name': disable-model-invocation: true but agents/openai.yaml does not set policy.allow_implicit_invocation: false"
  fi

  bucket_readme="$REPO/skills/$bucket/README.md"
  if [ ! -f "$bucket_readme" ]; then
    fail "skill '$dir_name': missing bucket README skills/$bucket/README.md"
  elif ! grep -qE "[(]([^()]*/)?${dir_name}/SKILL[.]md[[:space:]]*[)]" "$bucket_readme"; then
    fail "skill '$dir_name': not listed in skills/$bucket/README.md"
  fi

  if [ ! -f "$ROUTER" ]; then
    fail "skill '$dir_name': missing router skills/engineering/ask-skills/SKILL.md"
  elif ! grep -qE "(^|[^[:alnum:]_-])${dir_name}([^[:alnum:]_-]|$)" "$ROUTER"; then
    fail "skill '$dir_name': not mentioned in skills/engineering/ask-skills/SKILL.md"
  fi
done

if [ "$count" -eq 0 ]; then
  fail "no skills found under $REPO/skills/*/*/SKILL.md"
fi

printf '\n'
if ! "$REPO/scripts/check-skill-budgets.sh"; then
  errors=$((errors + 1))
fi

printf '\n'
if ! "$REPO/scripts/build-router.sh" --check; then
  errors=$((errors + 1))
fi

if [ "$errors" -ne 0 ]; then
  printf '\ncheck-skills: %d problem(s) found\n' "$errors" >&2
  exit 1
fi

printf 'check-skills: %d skill(s) OK\n' "$count"
