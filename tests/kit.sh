#!/usr/bin/env bash
# tests/kit.sh: tests for devkit's agents, the /devkit:feature skill and the
# formats in docs/feature-flow.md. Plain bash, no model needed.
#
#   tests/kit.sh
#
# The checks take the kit's root as their first argument, so the last tests
# can run them on a broken copy and see them fail.

kit_root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd) || exit 1

tmp_root=$(mktemp -d "${TMPDIR:-/tmp}/devkit-kit-tests.XXXXXX") || exit 1
trap 'rm -rf "$tmp_root"' EXIT

agents="architect planner reviewer security"
flow_doc=docs/feature-flow.md
skill=skills/feature/SKILL.md

fail=0 # set to 1 by a failed check

oops() {
  printf '    FAIL: %s\n' "$1"
  fail=1
}

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

# frontmatter <file>: prints the lines between the opening and closing ---.
# Returns 1 when the file does not start with --- or the block is not closed.
frontmatter() {
  [ "$(head -n 1 "$1" 2>/dev/null)" = "---" ] || return 1
  awk 'NR == 1 { next } /^---$/ { closed = 1; exit } { print } END { exit !closed }' "$1"
}

# fm_value <file> <key>: the value of "key: value" in the frontmatter.
fm_value() {
  frontmatter "$1" | sed -n "s/^$2:[[:space:]]*//p" | head -n 1
}

# block <file> <name>: prints the fenced block right after the line
# "<!-- devkit:<name> -->", fences included. Empty when there is none.
block() {
  awk -v marker="<!-- devkit:$2 -->" '
    found == 0 && $0 == marker { found = 1; next }
    found == 1 { if ($0 !~ /^```/) exit; found = 2; print; next }
    found == 2 { print; if ($0 ~ /^```/) exit }
  ' "$1" 2>/dev/null
}

# same_block <root> <name> <file>: <file> holds the same block as the doc.
same_block() {
  want=$(block "$1/$flow_doc" "$2")
  got=$(block "$1/$3" "$2")
  if [ -z "$got" ]; then
    oops "$3 has no devkit:$2 block"
  elif [ "$got" != "$want" ]; then
    oops "$3: the devkit:$2 block differs from $flow_doc"
  fi
}

# levels <root>: the finding levels from the doc's level table, one per line.
levels() {
  sed -n 's/^| `\([A-Z][A-Z ]*\)` |.*/\1/p' "$1/$flow_doc"
}

# ---------------------------------------------------------------------------
# Checks
# ---------------------------------------------------------------------------

# check_agent <root> <name>: frontmatter, name, description, tools, no model.
check_agent() {
  f="$1/agents/$2.md"
  [ -f "$f" ] || {
    oops "missing agents/$2.md"
    return
  }
  frontmatter "$f" >/dev/null || {
    oops "agents/$2.md has no closed --- frontmatter at the top"
    return
  }
  [ "$(fm_value "$f" name)" = "$2" ] || oops "agents/$2.md: name is not '$2'"
  [ -n "$(fm_value "$f" description)" ] || oops "agents/$2.md has no description"
  tools=$(fm_value "$f" tools | tr ',' '\n' | sed 's/^[[:space:]]*//; s/[[:space:]]*$//' |
    grep -v '^$' | LC_ALL=C sort | tr '\n' ' ')
  [ "$tools" = "Glob Grep Read " ] ||
    oops "agents/$2.md: tools must be exactly Read, Grep, Glob (got '$tools')"
  if frontmatter "$f" | grep -q '^model:'; then
    oops "agents/$2.md sets a model; agents run on the builder's model"
  fi
}

# check_agent_set <root>: exactly the four agents, each one valid.
check_agent_set() {
  for a in $agents; do check_agent "$1" "$a"; done
  grep -qF "find every place that sets or documents" "$1/agents/reviewer.md" 2>/dev/null ||
    oops "agents/reviewer.md does not check new settings against the values already set"
  for f in "$1"/agents/*.md; do
    [ -e "$f" ] || continue
    n=$(basename "$f" .md)
    case " $agents " in
      *" $n "*) ;;
      *) oops "agents/$n.md is not one of: $agents" ;;
    esac
  done
}

# check_skill <root>: the skill's frontmatter and its use of the ask.
check_skill() {
  f="$1/$skill"
  [ -f "$f" ] || {
    oops "missing $skill"
    return
  }
  frontmatter "$f" >/dev/null || {
    oops "$skill has no closed --- frontmatter at the top"
    return
  }
  [ "$(fm_value "$f" name)" = feature ] || oops "$skill: name is not 'feature'"
  [ -n "$(fm_value "$f" description)" ] || oops "$skill has no description"
  [ -n "$(fm_value "$f" argument-hint)" ] || oops "$skill has no argument-hint"
  [ "$(fm_value "$f" disable-model-invocation)" = true ] ||
    oops "$skill must set disable-model-invocation: true (user-started only)"
  # shellcheck disable=SC2016 # a literal $ARGUMENTS is meant
  grep -qF '$ARGUMENTS' "$f" || oops "$skill never reads \$ARGUMENTS"
  for a in planner reviewer security; do
    grep -qF "devkit:$a" "$f" || oops "$skill never runs devkit:$a"
  done
  grep -qF "Check the lane again" "$f" && grep -qF "Never lower the lane" "$f" ||
    oops "$skill does not check the lane again after the spec"
  grep -qF 'start "Risks" with `Risky:`' "$1/agents/planner.md" && grep -qF '"Risks" starts with `Risky:`' "$f" ||
    oops "the planner's Risky: line and the skill's lane check do not match"
  grep -qF 'proven by hand, marked "not verified"' "$f" ||
    oops "$skill does not report checks proven by hand as not verified"
  grep -qF "Never write, guess or summarize" "$f" ||
    oops "$skill does not forbid making up an agent's answer"
  [ "$(grep -c 'in the foreground' "$f")" -ge 3 ] ||
    oops "$skill does not run the planner and both review agents in the foreground"
  grep -qF '`scripts/check.sh --since <base>` instead to see them fail and pass' "$f" ||
    oops "$skill has no fallback when the command for one test is denied"
}

# check_result_lines <root> <file> <prefix...>: the file has each doc result
# line for its prefixes, and every "<prefix>: RESULT" in it is a valid form.
check_result_lines() {
  root=$1
  file=$2
  shift 2
  lines=$(block "$root/$flow_doc" result-lines | grep -v '^```')
  [ -n "$lines" ] || {
    oops "$flow_doc has no devkit:result-lines block"
    return
  }
  for p in "$@"; do
    printf '%s\n' "$lines" | grep "^$p: " | while IFS= read -r l; do
      grep -qxF -- "$l" "$root/$file" || printf '%s\n' "$l"
    done >"$tmp_root/missing"
    while IFS= read -r l; do oops "$file has no line '$l'"; done <"$tmp_root/missing"
  done
  grep -oE '(review|security): RESULT[^`]*' "$root/$file" | while IFS= read -r used; do
    p=${used%%:*}
    case " $* " in
      *" $p "*) ;;
      *) printf 'wrong prefix: %s\n' "$used" && continue ;;
    esac
    printf '%s\n' "$used" | grep -qE '^(review|security): RESULT (PASS|BLOCKED \((<n>|[0-9]+) blockers\))$' ||
      printf 'bad form: %s\n' "$used"
  done >"$tmp_root/bad"
  while IFS= read -r l; do oops "$file: result line $l"; done <"$tmp_root/bad"
}

# check_formats <root>: every copy of a format matches docs/feature-flow.md.
check_formats() {
  for b in spec-format spec-limits spec-tests risky-rule finding-format level-rule result-lines; do
    [ -n "$(block "$1/$flow_doc" "$b")" ] || oops "$flow_doc has no devkit:$b block"
  done
  same_block "$1" spec-format agents/planner.md
  same_block "$1" spec-format "$skill"
  same_block "$1" spec-limits agents/planner.md
  same_block "$1" spec-tests agents/planner.md
  same_block "$1" spec-tests "$skill"
  same_block "$1" risky-rule agents/planner.md
  same_block "$1" risky-rule "$skill"
  same_block "$1" spec-limits "$skill"
  same_block "$1" finding-format agents/reviewer.md
  same_block "$1" finding-format agents/security.md
  same_block "$1" level-rule agents/reviewer.md
  same_block "$1" level-rule agents/security.md
  same_block "$1" level-rule "$skill"
  same_block "$1" result-lines "$skill"

  check_result_lines "$1" agents/reviewer.md review
  check_result_lines "$1" agents/security.md security
  check_result_lines "$1" "$skill" review security

  lv=$(levels "$1")
  [ "$(printf '%s\n' "$lv" | tr '\n' ',')" = "BLOCKER,SHOULD FIX,NOTE," ] ||
    oops "$flow_doc must list the levels BLOCKER, SHOULD FIX, NOTE (got '$(printf '%s' "$lv" | tr '\n' ',')')"
  for f in agents/reviewer.md agents/security.md "$skill"; do
    printf '%s\n' "$lv" | while IFS= read -r l; do
      grep -qF -- "\`$l\`" "$1/$f" || printf '%s\n' "$l"
    done >"$tmp_root/levels"
    while IFS= read -r l; do oops "$f never names the level '$l'"; done <"$tmp_root/levels"
  done

  for f in "$flow_doc" "$skill"; do
    grep -qF 'docs/specs/<YYYY-MM-DD>-<slug>.md' "$1/$f" ||
      oops "$f does not name the spec path docs/specs/<YYYY-MM-DD>-<slug>.md"
  done
}

# check_no_dashes <root>: no em dash or en dash in the flow files.
check_no_dashes() {
  for f in "$1/$flow_doc" "$1"/agents/*.md "$1/$skill"; do
    [ -e "$f" ] || continue
    if LC_ALL=C grep -qE $'\xe2\x80[\x93\x94]' "$f"; then
      oops "${f#"$1"/} has an em dash or en dash"
    fi
  done
}

# ---------------------------------------------------------------------------
# Tests on the kit itself
# ---------------------------------------------------------------------------

test_review_diff_saves_every_change_since_the_base() {
  (
    export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null
    export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@example.com
    export GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@example.com
    cd "$1" || exit 1
    git init -q && mkdir sub &&
      printf 'a\n' >a.txt && printf 'b\n' >b.txt && printf 'c\n' >c.txt &&
      printf '*.log\n' >.gitignore && git add -A && git commit -q -m base
  ) || {
    oops "could not set up the repo"
    return
  }
  base=$(git -C "$1" rev-parse HEAD)
  (
    cd "$1" || exit 1
    export GIT_CONFIG_GLOBAL=/dev/null GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@example.com
    export GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@example.com
    printf 'committed\n' >>a.txt && git commit -q -am "change a"
    printf 'staged\n' >>b.txt && git add b.txt
    printf 'unstaged\n' >>c.txt
    mkdir -p "new dir" && printf 'untracked\n' >"new dir/n.txt"
    printf 'ignored\n' >x.log
  )
  out=$(cd "$1/sub" && bash "$kit_root/skills/feature/review-diff.sh" "$base")
  code=$?
  [ "$code" -eq 0 ] || oops "review-diff.sh exited $code"
  want="$(cd "$1" && git rev-parse --absolute-git-dir)/devkit/review.diff"
  [ "$out" = "$want" ] || oops "review-diff.sh printed '$out', wanted '$want'"
  for line in '+committed' '+staged' '+unstaged' '+untracked'; do
    grep -qxF -- "$line" "$want" 2>/dev/null || oops "the review diff has no line '$line'"
  done
  # git ends a path with a space in it with a tab on this line.
  grep -q '^+++ b/new dir/n.txt' "$want" 2>/dev/null || oops "the review diff misses the untracked file's path"
  if grep -qF 'ignored' "$want" 2>/dev/null; then oops "the review diff holds an ignored file"; fi
  [ -z "$(git -C "$1" status --porcelain --ignored | grep devkit)" ] ||
    oops "the review diff shows up in git status"
  (cd "$1" && bash "$kit_root/skills/feature/review-diff.sh" no-such-ref >/dev/null 2>&1)
  [ $? -eq 2 ] || oops "a bad base did not exit 2"
}

test_review_diff_leaves_out_untracked_files_from_the_start() {
  rd="$kit_root/skills/feature/review-diff.sh"
  (
    export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null
    export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@example.com
    export GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@example.com
    cd "$1" || exit 1
    git init -q && printf 'a\n' >a.txt && git add -A && git commit -q -m base
    mkdir -p "other session" && printf 'noise\n' >"other session/notes.md"
    printf 'old\n' >draft.txt
  ) || {
    oops "could not set up the repo"
    return
  }
  head=$(git -C "$1" rev-parse HEAD)
  base=$(cd "$1" && bash "$rd" --start)
  [ $? -eq 0 ] || oops "review-diff.sh --start failed"
  [ "$base" = "$head" ] || oops "--start printed '$base', wanted the current commit '$head'"
  (
    cd "$1" || exit 1
    printf 'mine\n' >new.txt      # new during the run: kept
    printf 'edited\n' >>draft.txt # there at the start, then changed: kept
    printf 'change\n' >>a.txt     # tracked change: kept
  )
  out=$(cd "$1" && bash "$rd" "$base")
  [ $? -eq 0 ] || oops "review-diff.sh <base> failed"
  diff_file=$(printf '%s\n' "$out" | head -n 1)
  [ "$(printf '%s\n' "$out" | sed -n 2,\$p)" = "left out: other session/notes.md" ] ||
    oops "review-diff.sh did not report exactly the left-out file (got: $(printf '%s' "$out" | tr '\n' '|'))"
  for line in '+mine' '+edited' '+change'; do
    grep -qxF -- "$line" "$diff_file" 2>/dev/null || oops "the review diff has no line '$line'"
  done
  if grep -qF 'noise' "$diff_file" 2>/dev/null; then
    oops "the review diff holds an untracked file that was there at the start"
  fi
  # A start list for another base does not apply.
  # The other session's file stays untracked and unchanged.
  (cd "$1" && GIT_CONFIG_GLOBAL=/dev/null git -c user.name=t -c user.email=t@e commit -q -am more)
  out=$(cd "$1" && bash "$rd" "$(git -C "$1" rev-parse HEAD)")
  [ "$(printf '%s\n' "$out" | wc -l | tr -d ' ')" = 1 ] || oops "a start list for another base was used"
  grep -qxF '+noise' "$(printf '%s\n' "$out" | head -n 1)" 2>/dev/null ||
    oops "with no start list for the base, an untracked file was left out"
  (cd "$1" && bash "$rd" --start extra >/dev/null 2>&1)
  [ $? -eq 2 ] || oops "two arguments did not exit 2"
}

# shellcheck disable=SC2016 # the literal ${CLAUDE_SKILL_DIR} is meant
test_skill_saves_the_diff_with_the_script() {
  # One plain command, so a narrow permission rule can allow it.
  grep -qF '"${CLAUDE_SKILL_DIR}/review-diff.sh" <base>' "$kit_root/$skill" ||
    oops "$skill does not save the diff with review-diff.sh"
  grep -qF '"${CLAUDE_SKILL_DIR}/review-diff.sh" --start' "$kit_root/$skill" ||
    oops "$skill does not note the base and the untracked files with review-diff.sh --start"
  grep -qF 'The files the review diff left out' "$kit_root/$skill" ||
    oops "$skill does not report the files the review diff left out"
  # The rule a user adds must match the command as written, quotes included.
  grep -qF 'Bash(bash "${CLAUDE_SKILL_DIR}/review-diff.sh":*)' "$kit_root/$skill" ||
    oops "$skill does not give the permission rule for review-diff.sh"
  if grep -qF 'git ls-files --others' "$kit_root/$skill"; then
    oops "$skill still spells out the diff commands"
  fi
}

test_agents_have_valid_frontmatter_and_read_only_tools() { check_agent_set "$kit_root"; }
test_skill_has_frontmatter_and_argument_hint() { check_skill "$kit_root"; }
test_formats_match_the_flow_doc() { check_formats "$kit_root"; }
test_flow_files_have_no_dashes() { check_no_dashes "$kit_root"; }

# ---------------------------------------------------------------------------
# Tests that the checks catch a broken kit
# ---------------------------------------------------------------------------

# broken_copy <dir>: a copy of the files the checks read.
broken_copy() {
  mkdir -p "$1/docs" "$1/skills"
  cp -R "$kit_root/agents" "$1/agents"
  cp -R "$kit_root/skills/feature" "$1/skills/feature"
  cp "$kit_root/$flow_doc" "$1/$flow_doc"
}

# edit <file> <sed expression>: change a file in place, the same on macOS and Linux.
edit() {
  sed "$2" "$1" >"$1.new" && mv "$1.new" "$1"
}

# expect_caught <what> <check> <root>: the check must fail on the copy.
expect_caught() {
  if (
    fail=0
    "$2" "$3" >/dev/null
    [ "$fail" -eq 0 ]
  ); then
    oops "not caught: $1"
  fi
}

test_an_unbroken_copy_passes() {
  broken_copy "$1"
  check_agent_set "$1"
  check_skill "$1"
  check_formats "$1"
}

test_catches_an_agent_with_a_shell() {
  broken_copy "$1"
  edit "$1/agents/reviewer.md" 's/^tools: .*/tools: Read, Grep, Glob, Bash/'
  expect_caught "reviewer with Bash" check_agent_set "$1"
}

test_catches_a_wrong_name_or_a_model() {
  broken_copy "$1"
  edit "$1/agents/planner.md" 's/^name: planner$/name: plan/'
  expect_caught "planner named plan" check_agent_set "$1"
  broken_copy "$1/b"
  edit "$1/b/agents/security.md" 's/^tools: \(.*\)/tools: \1\
model: opus/'
  expect_caught "security with a model" check_agent_set "$1/b"
}

test_catches_a_skill_without_argument_hint() {
  broken_copy "$1"
  edit "$1/$skill" '/^argument-hint:/d'
  expect_caught "skill without argument-hint" check_skill "$1"
}

test_catches_a_spec_field_that_drifted() {
  broken_copy "$1"
  edit "$1/agents/planner.md" 's/^Risks: /Risk: /'
  expect_caught "planner spec with 'Risk:'" check_formats "$1"
  broken_copy "$1/b"
  edit "$1/b/$flow_doc" 's/^Missing test: /Has a test: /'
  expect_caught "doc finding format changed alone" check_formats "$1/b"
}

test_catches_spec_limits_that_drifted() {
  broken_copy "$1"
  edit "$1/agents/planner.md" 's/at most 8 checks/at most 12 checks/'
  expect_caught "planner with 12 checks" check_formats "$1"
}

test_catches_a_wrong_result_line() {
  broken_copy "$1"
  edit "$1/agents/reviewer.md" 's/^review: RESULT PASS$/review: RESULT OK/'
  expect_caught "reviewer result 'OK'" check_formats "$1"
  broken_copy "$1/b"
  edit "$1/b/agents/security.md" 's/(1 blockers)/(1 blocker)/'
  expect_caught "security '(1 blocker)'" check_formats "$1/b"
}

test_catches_a_risky_rule_that_drifted() {
  broken_copy "$1"
  edit "$1/skills/feature/SKILL.md" 's/a new provider or a new log sink/a new provider/'
  expect_caught "skill risky rule changed" check_formats "$1"
}

test_catches_a_level_rule_that_drifted() {
  broken_copy "$1"
  edit "$1/agents/reviewer.md" 's/It never makes a shipped bug smaller./It lowers the level./'
  expect_caught "reviewer level rule changed" check_formats "$1"
}

test_catches_a_missing_level() {
  broken_copy "$1"
  edit "$1/agents/security.md" 's/`SHOULD FIX`/`MINOR`/g'
  expect_caught "security without SHOULD FIX" check_formats "$1"
}

# ---------------------------------------------------------------------------
# Runner
# ---------------------------------------------------------------------------

printf 'Testing the agents, the skill and the flow formats\n\n'

passed=0
failed=0
n=0
for t in $(declare -F | awk '{print $3}' | grep '^test_'); do
  n=$((n + 1))
  dir="$tmp_root/$n"
  mkdir -p "$dir"
  report=$(
    fail=0
    "$t" "$dir"
    [ "$fail" -eq 0 ]
  )
  if [ $? -eq 0 ]; then
    passed=$((passed + 1))
    printf 'ok    %s\n' "$t"
  else
    failed=$((failed + 1))
    printf 'FAIL  %s\n%s\n' "$t" "$report"
  fi
done

printf '\n%d passed, %d failed\n' "$passed" "$failed"
[ "$failed" -eq 0 ]
