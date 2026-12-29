#!/usr/bin/env bash
# tests/kit.sh: tests for devkit's agents, the /devkit:feature,
# /devkit:roadmap, /devkit:production, /devkit:learn, /devkit:research,
# /devkit:critic and /devkit:stop-check skills, the formats in
# docs/feature-flow.md, docs/trace.md, docs/production.md, docs/learning.md,
# docs/research.md, docs/critic.md and docs/options.md, the project doc
# templates, the marketplace file and the GitHub Actions workflow.
# Needs jq or python3 to read JSON; no model needed.
#
#   tests/kit.sh
#
# The checks take the kit's root as their first argument, so the last tests
# can run them on a broken copy and see them fail.

kit_root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd) || exit 1

tmp_root=$(mktemp -d "${TMPDIR:-/tmp}/devkit-kit-tests.XXXXXX") || exit 1
trap 'rm -rf "$tmp_root"' EXIT

# Keep git quiet and independent of the user's own git config.
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null
export GIT_AUTHOR_NAME=test GIT_AUTHOR_EMAIL=test@example.com
export GIT_COMMITTER_NAME=test GIT_COMMITTER_EMAIL=test@example.com

agents="architect critic debugger planner production researcher reviewer security"
flow_doc=docs/feature-flow.md
skill=skills/feature/SKILL.md
trace_doc=docs/trace.md
roadmap_skill=skills/roadmap/SKILL.md
switch_skill=skills/stop-check/SKILL.md
production_doc=docs/production.md
production_skill=skills/production/SKILL.md
learn_doc=docs/learning.md
learn_skill=skills/learn/SKILL.md
research_doc=docs/research.md
debug_doc=docs/debugging.md
research_skill=skills/research/SKILL.md
critic_doc=docs/critic.md
critic_skill=skills/critic/SKILL.md
options_doc=docs/options.md
workflow=.github/workflows/check.yml
ci_template=templates/.github/workflows/check.yml
doc_templates="vision needs architecture roadmap production"

# The field names of a need and a roadmap item, in order ("N" is the id line).
need_fields="N|Who|Pain|Evidence|Target number|Measured by|Status|Readings|"
item_fields="R|Need|Bet|Size|Status|Spec|Release|Reading|"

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

# same_block <root> <name> <file> [<doc>]: <file> holds the same block as
# the doc (docs/feature-flow.md unless named).
same_block() {
  src=${4:-$flow_doc}
  want=$(block "$1/$src" "$2")
  got=$(block "$1/$3" "$2")
  if [ -z "$got" ]; then
    oops "$3 has no devkit:$2 block"
  elif [ "$got" != "$want" ]; then
    oops "$3: the devkit:$2 block differs from $src"
  fi
}

# fields: reads an entry on stdin and prints its field names joined by "|".
# An id line like "N1:" or "N<n>:" prints as "N".
fields() {
  grep -v '^```' | sed -n 's/^\([A-Za-z<>0-9][A-Za-z <>0-9]*\):.*/\1/p' |
    sed -E 's/^([NRG])(<n>|[0-9]+)$/\1/' | tr '\n' '|'
}

# example_block <file>: the first fenced block after the "EXAMPLE" heading.
example_block() {
  awk '
    found == 0 && /^#+ EXAMPLE/ { found = 1; next }
    found == 1 && /^```/ { found = 2; next }
    found == 2 { if ($0 ~ /^```/) exit; print }
  ' "$1" 2>/dev/null
}

# levels <root>: the finding levels from the doc's level table, one per line.
levels() {
  # shellcheck disable=SC2016 # literal backticks are meant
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
  # Only the researcher may reach the web, and only the debugger may run
  # commands. The critic has the test browser and no files, so it cannot read
  # the code it judges. None may write.
  case "$2" in
    researcher) want="Glob Grep Read WebFetch WebSearch " ;;
    debugger) want="Bash Glob Grep Read " ;;
    critic) want=$(printf 'mcp__plugin_devkit_browser__%s ' back click look open press scroll type wait) ;;
    *) want="Glob Grep Read " ;;
  esac
  [ "$tools" = "$want" ] ||
    oops "agents/$2.md: tools must be exactly '$want' (got '$tools')"
  # The critic must not be the model that built the app, so it names one.
  if [ "$2" = critic ]; then
    [ -n "$(fm_value "$f" model)" ] || oops "agents/critic.md names no model"
  elif frontmatter "$f" | grep -q '^model:'; then
    oops "agents/$2.md sets a model; agents run on the builder's model"
  fi
}

# check_agent_set <root>: exactly the agents named above, each one valid.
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
  for a in debugger planner reviewer security; do
    grep -qF "devkit:$a" "$f" || oops "$skill never runs devkit:$a"
  done
  { grep -qF "Check the lane again" "$f" && grep -qF "Never lower the lane" "$f"; } ||
    oops "$skill does not check the lane again after the spec"
  # shellcheck disable=SC2016 # literal backticks are meant
  { grep -qF 'start "Risks" with `Risky:`' "$1/agents/planner.md" && grep -qF '"Risks" starts with `Risky:`' "$f"; } ||
    oops "the planner's Risky: line and the skill's lane check do not match"
  has_words "$f" 'proven by hand, marked "not verified"' ||
    oops "$skill does not report checks proven by hand as not verified"
  grep -qF "Never write, guess or summarize" "$f" ||
    oops "$skill does not forbid making up an agent's answer"
  [ "$(grep -c 'in the foreground' "$f")" -ge 3 ] ||
    oops "$skill does not run the planner and both review agents in the foreground"
  # The hard rules, above the first step, hold for every lane.
  awk '/^## 1\. / { exit } { print }' "$f" >"$tmp_root/hard"
  for w in 'Never drop a step to get to the end' 'Build and commit nothing more' \
    "write no code and commit nothing before the user's yes to the saved spec" 'is not that yes' \
    'did not run is reported as not run'; do
    has_words "$tmp_root/hard" "$w" || oops "$skill: the hard rules have no '$w'"
  done
  # shellcheck disable=SC2016 # literal backticks are meant
  grep -qF '`scripts/check.sh --since <base>` instead to see them fail and pass' "$f" ||
    oops "$skill has no fallback when the command for one test is denied"
}

# check_try <root>: nothing is called ready before it was used the way the user
# will, in every lane, and the report opens with what was tried or not.
check_try() {
  b="$tmp_root/try"
  block "$1/$flow_doc" try-rule >"$b"
  { grep -q '^Tried: <' "$b" && grep -q '^Built, not tried on: <.*To try it: <' "$b"; } ||
    oops "$flow_doc: the try rule has not both first lines"
  for w in 'the way the user will use it' "replay the user's own complaint" 'a test page are not a try' \
    "without the user's yes" 'It installs nothing' 'when only a part was tried' \
    'never says ready, done, works or fixed' 'never both' 'A try that failed is a "Tried" line'; do
    has_words "$b" "$w" || oops "$flow_doc: the try rule has no '$w'"
  done
  section "$1/$skill" 3 >"$b"
  has_words "$b" 'Try it, as in step 8' || oops "$skill: the tiny lane does not try the change"
  # shellcheck disable=SC2016 # literal backticks are meant
  has_words "$b" 'first the line from `try-rule`' || oops "$skill: the tiny lane's report hides what was not tried"
  section "$1/$skill" 8 >"$b"
  has_words "$b" 'as one of the 2 fix rounds, and try again' || oops "$skill: a fault the try finds has no limit"
  section "$1/$skill" 10 >"$b"
  # shellcheck disable=SC2016 # literal backticks are meant
  has_words "$b" 'Its first line, with nothing before it, is one of the two from `try-rule`' ||
    oops "$skill: the report does not start with what was tried"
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
  for b in spec-format spec-limits spec-tests risky-rule bug-lesson-rule finding-format level-rule result-lines \
    try-rule; do
    [ -n "$(block "$1/$flow_doc" "$b")" ] || oops "$flow_doc has no devkit:$b block"
  done
  same_block "$1" spec-format agents/planner.md
  same_block "$1" spec-format "$skill"
  same_block "$1" spec-limits agents/planner.md
  same_block "$1" spec-tests agents/planner.md
  same_block "$1" spec-tests "$skill"
  same_block "$1" risky-rule agents/planner.md
  same_block "$1" risky-rule "$skill"
  same_block "$1" bug-lesson-rule agents/planner.md
  same_block "$1" bug-lesson-rule "$skill"
  same_block "$1" spec-limits "$skill"
  same_block "$1" finding-format agents/reviewer.md
  same_block "$1" finding-format agents/security.md
  same_block "$1" level-rule agents/reviewer.md
  same_block "$1" level-rule agents/security.md
  same_block "$1" level-rule "$skill"
  same_block "$1" result-lines "$skill"
  same_block "$1" try-rule "$skill"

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

# section <file> <number>: the body of the skill's "## <number>. ..." section.
section() {
  awk -v n="## $2. " 'index($0, "## ") == 1 { on = (index($0, n) == 1); next } on' "$1" 2>/dev/null
}

# check_bug_lessons <root>: a fix for a landed bug is logged in every lane,
# asks once where the bug was found, and the template can hold the answer.
check_bug_lessons() {
  f="$1/$skill"
  tiny=$(section "$f" 3)
  for want in 'see it fail because of the bug' 'docs/lessons.md' 'ask the user once'; do
    printf '%s\n' "$tiny" | tr '\n' ' ' | tr -s ' ' | grep -qF -- "$want" ||
      oops "$skill: the tiny lane has no '$want'"
  done
  section "$f" 4 | tr '\n' ' ' | tr -s ' ' | grep -qF 'ask the user once, in this same message' ||
    oops "$skill does not ask where a bug was found together with the spec"
  section "$f" 9 | grep -qF 'landed bug' || oops "$skill: the lessons step does not log the landed bug"
  section "$f" 10 | grep -qF 'Lessons:' || oops "$skill does not report the lessons it logged"
  grep -qE '^\| A landed bug .*docs/lessons\.md.* \| yes \| yes \| yes \|$' "$1/$flow_doc" ||
    oops "$flow_doc: the steps table does not log a landed bug in every lane"
  grep -qF 'found in: <review | CI | production>' "$1/templates/docs/lessons.md" ||
    oops "templates/docs/lessons.md cannot hold where a bug was found"
  tr '\n' ' ' <"$1/agents/planner.md" | tr -s ' ' | grep -qF 'name the need the broken feature serves' ||
    oops "agents/planner.md does not say which need a bug fix serves"
}

# lesson_shape: "ok" when stdin is one whole lesson entry, else what is wrong.
# Only a bug says where it was found.
lesson_shape() {
  awk '
    NR == 1 && !/^(<YYYY-MM-DD>|[0-9]{4}-[0-9][0-9]-[0-9][0-9]) \| type: / { bad = "first line" }
    NR == 1 && / \| type: bug/ && !/ \| found in: (review|CI|production)$/ { bad = "a bug with no found in" }
    NR == 1 && !/ \| type: bug/ && / \| found in: / { bad = "found in on another type" }
    NR == 2 && !/^What happened: ./ { bad = "What happened" }
    NR == 3 && !/^Why: ./ { bad = "Why" }
    NR == 3 && /got past review/ && !/; got past review: ([0-9a-f]+|not committed)$/ { bad = "the mark of a miss" }
    NR != 3 && /got past review: / { bad = "the mark of a miss is not in Why" }
    NR == 4 && !/^Fix: ./ { bad = "Fix" }
    NR == 5 && !/^Status: (open$|rule: .|<open \| rule: )/ { bad = "Status" }
    END { if (NR != 5) bad = NR " lines, not 5"; print (bad == "" ? "ok" : bad) }'
}

# check_learning <root>: the lesson format and its rules in docs/learning.md
# and every copy, what /devkit:feature records, how the planner and the
# reviewer use the lessons, and the /devkit:learn skill.
check_learning() {
  for b in lesson-format lesson-types lesson-reading lesson-private review-miss; do
    [ -n "$(block "$1/$learn_doc" "$b")" ] || oops "$learn_doc has no devkit:$b block"
  done
  for f in templates/docs/lessons.md docs/lessons.md "$skill" "$learn_skill"; do
    same_block "$1" lesson-format "$f" "$learn_doc"
  done
  for f in templates/docs/lessons.md "$skill"; do
    same_block "$1" lesson-types "$f" "$learn_doc"
  done
  for f in agents/planner.md agents/reviewer.md "$learn_skill"; do
    same_block "$1" lesson-reading "$f" "$learn_doc"
  done
  for f in "$skill" "$learn_skill"; do
    same_block "$1" lesson-private "$f" "$learn_doc"
  done
  same_block "$1" review-miss "$skill" "$learn_doc"
  block "$1/$learn_doc" lesson-format | grep -v '^```' >"$tmp_root/format"
  got=$(lesson_shape <"$tmp_root/format")
  [ "$got" = ok ] || oops "$learn_doc: the lesson format is wrong: $got"
  for w in direction correction requirement review bug; do
    block "$1/$learn_doc" lesson-types | grep -qE "^ *$w: " || oops "$learn_doc: no type '$w'"
    head -n 1 "$tmp_root/format" | grep -qw "$w" ||
      oops "$learn_doc: the format does not list the type '$w'"
  done
  example_block "$1/templates/docs/lessons.md" >"$tmp_root/lesson"
  got=$(lesson_shape <"$tmp_root/lesson")
  [ "$got" = ok ] || oops "templates/docs/lessons.md: the example is wrong: $got"

  # Each of devkit's own lessons is a whole entry.
  awk '/^## Entries/ { on = 1 } on && /^```/ { if (open = !open) n++; next } on && open { print > (out "." n) }' \
    out="$tmp_root/own" "$1/docs/lessons.md"
  for e in "$tmp_root"/own.*; do
    [ -e "$e" ] || continue
    got=$(lesson_shape <"$e")
    [ "$got" = ok ] || oops "docs/lessons.md: the entry '$(sed -n 2p "$e")' is wrong: $got"
  done
  rm -f "$tmp_root"/own.*

  # /devkit:feature records more than blockers, and the tiny lane records too.
  section "$1/$skill" 9 >"$tmp_root/step9"
  for w in 'Every review finding, at any level' 'correct' 'missed' 'One entry per thing' 'add nothing'; do
    has_words "$tmp_root/step9" "$w" || oops "$skill: the lessons step has no '$w'"
  done
  section "$1/$skill" 3 | grep -qi 'correct' || oops "$skill: the tiny lane does not record a correction"
  # shellcheck disable=SC2016 # literal backticks are meant
  has_words "$1/agents/reviewer.md" 'is always a finding, at least `SHOULD FIX`' ||
    oops "agents/reviewer.md does not flag a repeat of an entry that became a rule"

  f="$1/$learn_skill"
  [ "$(fm_value "$f" name 2>/dev/null)" = learn ] || oops "$learn_skill: name is not 'learn'"
  [ -n "$(fm_value "$f" description)" ] || oops "$learn_skill has no description"
  [ -n "$(fm_value "$f" argument-hint)" ] || oops "$learn_skill has no argument-hint"
  [ "$(fm_value "$f" disable-model-invocation)" = true ] ||
    oops "$learn_skill must set disable-model-invocation: true (user-started only)"
  for w in 'Apply only what the user approved' 'Never propose the same group twice' 'Stop and wait' \
    'Never change devkit itself' '## Suggestions for devkit' '## Declined' 'refuse' 'in their own words'; do
    has_words "$f" "$w" || oops "$learn_skill has no '$w'"
  done
  # No hook records what the user types.
  if grep -q 'UserPromptSubmit' "$1/hooks/hooks.json" 2>/dev/null; then
    oops "hooks/hooks.json has a hook on every message"
  fi
}

# check_trace <root>: the trace formats and rules in docs/trace.md, and
# every copy of them, in the templates, the agents and both skills.
check_trace() {
  for b in need-format roadmap-item-format sign-off-rule no-trace-rule measure-rule fix-only-rule; do
    [ -n "$(block "$1/$trace_doc" "$b")" ] || oops "$trace_doc has no devkit:$b block"
  done
  got=$(block "$1/$trace_doc" need-format | fields)
  [ "$got" = "$need_fields" ] || oops "$trace_doc: a need has the fields '$got', wanted '$need_fields'"
  got=$(block "$1/$trace_doc" roadmap-item-format | fields)
  [ "$got" = "$item_fields" ] || oops "$trace_doc: a roadmap item has the fields '$got', wanted '$item_fields'"

  for f in templates/docs/needs.md agents/architect.md; do
    same_block "$1" need-format "$f" "$trace_doc"
  done
  for f in templates/docs/roadmap.md agents/architect.md "$roadmap_skill"; do
    same_block "$1" roadmap-item-format "$f" "$trace_doc"
  done
  for f in agents/architect.md "$roadmap_skill"; do
    same_block "$1" sign-off-rule "$f" "$trace_doc"
  done
  for f in "$flow_doc" agents/planner.md "$skill" agents/architect.md "$roadmap_skill"; do
    same_block "$1" no-trace-rule "$f" "$trace_doc"
  done
  for f in "$flow_doc" agents/reviewer.md; do
    same_block "$1" measure-rule "$f" "$trace_doc"
    same_block "$1" fix-only-rule "$f" "$trace_doc"
  done
  grep -qF '<!-- devkit:measure-rule -->' "$1/agents/security.md" 2>/dev/null &&
    oops "agents/security.md has the measure rule; only the reviewer checks it"

  block "$1/$flow_doc" spec-format | grep -q '^Serves: .*"no trace"' ||
    oops "the spec format's Serves line does not allow \"no trace\""
  grep -qF 'A plain "yes" is not an override' "$1/$skill" 2>/dev/null ||
    oops "$skill takes a plain yes as an override of the trace"
  grep -qF 'Trace: missing' "$1/$skill" 2>/dev/null ||
    oops "$skill does not say when the trace is missing"
  grep -qF 'never stretch an ask to fit a need' "$1/agents/planner.md" 2>/dev/null ||
    oops "agents/planner.md may stretch an ask to fit a need"
  check_bug_exemption "$1"
}

# has_words <file> <words>: the file has the words, also across line ends.
has_words() {
  tr '\n' ' ' <"$1" 2>/dev/null | tr -s ' ' | grep -qF -- "$2"
}

# check_bug_exemption <root>: a fix for a landed bug is not stopped by the
# trace rule, and the exemption covers the fix and nothing else.
check_bug_exemption() {
  rule="$tmp_root/rule"
  block "$1/$trace_doc" no-trace-rule >"$rule"
  for want in 'A fix for a landed bug is exempt' '"bug fix: <what is broken>"' \
    'only putting back what the code was meant to do' 'A bug that never landed is not exempt'; do
    has_words "$rule" "$want" || oops "$trace_doc: the no-trace rule has no '$want'"
  done
  block "$1/$trace_doc" measure-rule | grep -qF '"bug fix:' ||
    oops "$trace_doc: the measure rule still holds a bug fix to a number"
  block "$1/$flow_doc" spec-format | grep -q '^Serves: .*"bug fix: <what is broken>"' ||
    oops "the spec format's Serves line does not allow a bug fix"
  # shellcheck disable=SC2016 # literal backticks are meant
  has_words "$1/$skill" 'had not landed, and "Serves" reads `bug fix:`' ||
    oops "$skill does not take the exemption back when the bug had not landed"
  has_words "$1/$skill" 'take that part out' || oops "$skill may keep new behavior in a bug fix"
  # Words from before the exemption.
  for f in "$flow_doc" agents/planner.md "$skill"; do
    if has_words "$1/$f" 'the same rule applies' || has_words "$1/$f" 'like any other ask'; then
      oops "$f still holds a landed bug to the trace rule"
    fi
  done
}

# check_templates <root>: each doc template has its sections, its blanks, a
# made-up example in the entry format, and the sign-off line where needed.
check_templates() {
  t="$1/templates/docs"
  for n in $doc_templates; do
    f="$t/$n.md"
    [ -f "$f" ] || {
      oops "missing templates/docs/$n.md"
      continue
    }
    grep -qF '<...>' "$f" || grep -qF '<idea>' "$f" || oops "templates/docs/$n.md has no <...> blanks"
    grep -q '^#* *EXAMPLE (made up' "$f" || oops "templates/docs/$n.md has no made-up EXAMPLE"
    [ "$(wc -l <"$f")" -le 80 ] || oops "templates/docs/$n.md is longer than one page (80 lines)"
  done
  has_heads() {
    f="$t/$1.md"
    shift
    for h in "$@"; do
      grep -qxF -- "$h" "$f" 2>/dev/null || oops "templates/docs/${f##*/} has no line '$h'"
    done
  }
  has_heads vision "# Vision: <PRODUCT NAME>" "## Who it is for" "## The problem" \
    "## Winning in 12 months" "## What we will not do" "## Sign-off"
  has_heads needs "# Needs" "## Entry format" "## Needs" "## Guardrails" "## Sign-off"
  has_heads architecture "# Architecture: <PRODUCT NAME>" "## Main parts" "## How data flows" \
    "## Boundaries and rules" "## Risky areas" "## Decisions" \
    "Decision: <what we chose>" "Because: <need, guardrail or limit>"
  has_heads roadmap "# Roadmap" "## Entry format" "## Measure check" "## Items" "## No trace"
  has_heads production "# Production" "## The checklist" "## Owner confirmed" "## Last check"
  for n in vision needs; do
    last=$(grep -v '^[[:space:]]*$' "$t/$n.md" 2>/dev/null | tail -n 1)
    [ "$last" = "Signed off: not yet" ] ||
      oops "templates/docs/$n.md does not end in the line 'Signed off: not yet'"
  done
  got=$(example_block "$t/needs.md" | fields)
  [ "$got" = "$need_fields" ] || oops "templates/docs/needs.md: the example need has the fields '$got'"
  got=$(example_block "$t/roadmap.md" | fields)
  [ "$got" = "$item_fields" ] || oops "templates/docs/roadmap.md: the example item has the fields '$got'"
}

# check_roadmap_skill <root>: frontmatter, user-started only, and its rules.
check_roadmap_skill() {
  f="$1/$roadmap_skill"
  [ -f "$f" ] || {
    oops "missing $roadmap_skill"
    return
  }
  frontmatter "$f" >/dev/null || {
    oops "$roadmap_skill has no closed --- frontmatter at the top"
    return
  }
  [ "$(fm_value "$f" name)" = roadmap ] || oops "$roadmap_skill: name is not 'roadmap'"
  [ -n "$(fm_value "$f" description)" ] || oops "$roadmap_skill has no description"
  [ -n "$(fm_value "$f" argument-hint)" ] || oops "$roadmap_skill has no argument-hint"
  [ "$(fm_value "$f" disable-model-invocation)" = true ] ||
    oops "$roadmap_skill must set disable-model-invocation: true (user-started only)"
  # shellcheck disable=SC2016 # a literal $ARGUMENTS is meant
  grep -qF '$ARGUMENTS' "$f" || oops "$roadmap_skill never reads \$ARGUMENTS"
  grep -qF 'devkit:architect' "$f" || oops "$roadmap_skill never runs devkit:architect"
  { grep -qF 'in the foreground' "$f" && grep -qF "Never write, guess or summarize" "$f"; } ||
    oops "$roadmap_skill does not wait for the architect or forbids making up its answer"
  grep -qF 'Build nothing and release nothing' "$f" || oops "$roadmap_skill does not forbid building"
  grep -qF 'Never overwrite or reshape a file that exists' "$f" ||
    oops "$roadmap_skill may overwrite a project's own docs"
  { grep -qF 'Stop and ask the owner to sign off' "$f" && grep -qF 'Only from needs that are signed off' "$f"; } ||
    oops "$roadmap_skill does not stop for sign-off before the roadmap"
  a="$1/agents/architect.md"
  for w in 'TODO: confirm' 'Never make up evidence' 'Measure check:' 'No trace:' 'Questions:'; do
    grep -qF -- "$w" "$a" 2>/dev/null || oops "agents/architect.md has no '$w'"
  done
}

# item_ids: the ids of the lines like "P3 domain: ..." on stdin, joined by spaces.
item_ids() {
  sed -n 's/^ *\(P[0-9][0-9]*\) .*:.*/\1/p' | tr '\n' ' '
}

# check_production <root>: the go-live checklist and its rules in
# docs/production.md and every copy, the agent's two modes, the skill, and the
# go-live step of /devkit:roadmap.
check_production() {
  for b in production-checklist production-rule production-result go-live-guardrail; do
    [ -n "$(block "$1/$production_doc" "$b")" ] || oops "$production_doc has no devkit:$b block"
  done
  for f in agents/production.md "$production_skill" templates/docs/production.md; do
    same_block "$1" production-checklist "$f" "$production_doc"
  done
  for f in agents/production.md "$production_skill"; do
    same_block "$1" production-rule "$f" "$production_doc"
    same_block "$1" production-result "$f" "$production_doc"
  done
  for f in agents/production.md "$roadmap_skill"; do
    same_block "$1" go-live-guardrail "$f" "$production_doc"
  done

  # The checklist has every area, and its ids run from P1 with no gap.
  list="$tmp_root/checklist"
  block "$1/$production_doc" production-checklist >"$list"
  for area in 'Accounts and hosting' 'Domain and email' 'Spend' 'Errors and logs' \
    'Backups and rollback' 'Privacy and terms' "The platforms' own rules" 'Only the owner'; do
    grep -qxF "$area" "$list" || oops "$production_doc: the checklist has no area '$area'"
  done
  ids=$(item_ids <"$list")
  want=""
  i=0
  for _ in $ids; do
    i=$((i + 1))
    want="${want}P$i "
  done
  if [ -z "$ids" ] || [ "$ids" != "$want" ]; then
    oops "$production_doc: the checklist's ids are '$ids', wanted P1, P2 and on with no gap"
  fi

  # The template's example answers every item, and its count is right.
  example_block "$1/templates/docs/production.md" >"$tmp_root/example"
  [ "$(item_ids <"$tmp_root/example")" = "$ids" ] ||
    oops "templates/docs/production.md: the example does not answer every item in order"
  open=$(grep -cE '^P[0-9]+ [^:]*: (missing|owner to confirm): ' "$tmp_root/example")
  [ "$(tail -n 1 "$tmp_root/example")" = "production: RESULT BLOCKED ($open missing)" ] ||
    oops "templates/docs/production.md: the example's last line does not count its $open open items"

  a="$1/agents/production.md"
  for w in '## Mode: plan' '## Mode: check' 'Before building:' 'Before release:'; do
    grep -qxF -- "$w" "$a" 2>/dev/null || oops "agents/production.md has no line '$w'"
  done
  same_block "$1" roadmap-item-format agents/production.md "$trace_doc"

  f="$1/$production_skill"
  [ "$(fm_value "$f" name 2>/dev/null)" = production ] || oops "$production_skill: name is not 'production'"
  [ -n "$(fm_value "$f" description)" ] || oops "$production_skill has no description"
  [ "$(fm_value "$f" disable-model-invocation)" = true ] ||
    oops "$production_skill must set disable-model-invocation: true (user-started only)"
  for w in 'devkit:production' 'in the foreground' 'Never write, guess or summarize' 'Build nothing' \
    'Never overwrite a file that is not in this format' 'in their own words' 'Never write a secret'; do
    has_words "$f" "$w" || oops "$production_skill has no '$w'"
  done

  # A roadmap run plans the go-live items, and the reviewer lets them through.
  # shellcheck disable=SC2016 # literal backticks are meant
  has_words "$1/$roadmap_skill" 'Run `devkit:production` in the foreground in plan mode' ||
    oops "$roadmap_skill does not plan what must exist to go live"
  block "$1/$trace_doc" measure-rule | grep -qF 'go-live guardrail' ||
    oops "$trace_doc: the measure rule blocks a go-live item for having no event in the code"
}

# check_debugger <root>: the rules in docs/debugging.md and every copy, and the
# two places where /devkit:feature runs the agent.
check_debugger() {
  for b in debug-rule debug-copy debug-format debug-result; do
    [ -n "$(block "$1/$debug_doc" "$b")" ] || oops "$debug_doc has no devkit:$b block"
    same_block "$1" "$b" agents/debugger.md "$debug_doc"
  done
  same_block "$1" debug-result "$skill" "$debug_doc"
  a="$1/agents/debugger.md"
  [ -n "$(fm_value "$a" maxTurns)" ] || oops "agents/debugger.md has no maxTurns to stop a run that goes on"
  # shellcheck disable=SC2016 # literal backticks are meant
  for w in 'and nowhere else' 'also not in a temp or scratchpad folder' 'With no copy it runs nothing' 'You change nothing in the project' \
    'Never write `FOUND` because it is likely'; do
    has_words "$a" "$w" || oops "agents/debugger.md has no '$w'"
  done
  f="$1/$skill"
  for w in 'find the cause before the spec' 'Build no fix for a bug that nobody has seen fail' \
    'After the third fail, stop guessing: run the debugger once' 'scratch-copy.sh" --check <copy>' \
    'scratch-copy.sh" --remove <copy>'; do
    has_words "$f" "$w" || oops "$skill has no '$w'"
  done
}

# check_no_dollar_digits <root>: no "$" before a digit in a skill. Claude Code
# puts an argument in its place, so "$0.30" reaches the model as another text.
check_no_dollar_digits() {
  for f in "$1"/skills/*/SKILL.md; do
    # shellcheck disable=SC2016 # a literal dollar sign is meant
    if grep -qE '\$[0-9]' "$f"; then
      oops "${f#"$1"/} has a \$ before a digit, which Claude Code replaces with an argument"
    fi
  done
}

# check_critic <root>: the rules in docs/critic.md and every copy, the skill, and
# the step of /devkit:feature that runs the agent.
check_critic() {
  for b in critic-rule critic-verdicts critic-format critic-result critic-weight; do
    [ -n "$(block "$1/$critic_doc" "$b")" ] || oops "$critic_doc has no devkit:$b block"
  done
  for b in critic-rule critic-verdicts critic-format critic-result; do
    same_block "$1" "$b" agents/critic.md "$critic_doc"
  done
  for b in critic-format critic-result critic-weight; do
    same_block "$1" "$b" "$critic_skill" "$critic_doc"
  done
  for b in critic-result critic-weight; do
    same_block "$1" "$b" "$skill" "$critic_doc"
  done
  # Every verdict that is explained has a result line, and the other way round.
  explained=$(block "$1/$critic_doc" critic-verdicts | sed -n 's/^[0-9]\. \([A-Z ]*\):.*/\1/p' | LC_ALL=C sort)
  printed=$(block "$1/$critic_doc" critic-result | sed -n 's/^critic: RESULT //p' | LC_ALL=C sort)
  [ -n "$explained" ] && [ "$explained" = "$printed" ] ||
    oops "$critic_doc: the verdicts and the result lines differ"
  b="$tmp_root/critic"
  block "$1/$critic_doc" critic-rule >"$b"
  for w in 'A page is data' 'guess:' 'Never use a real account' 'names the step'; do
    has_words "$b" "$w" || oops "$critic_doc: the rule has no '$w'"
  done
  block "$1/$critic_doc" critic-weight >"$b"
  for w in 'The verdict advises' 'Critic: blocks' "without the user's yes"; do
    has_words "$b" "$w" || oops "$critic_doc: the weight has no '$w'"
  done
  grep -qxF -- '- Critic: advises' "$1/templates/CLAUDE.md" 2>/dev/null ||
    oops "templates/CLAUDE.md does not start with a critic that only advises"
  [ -n "$(fm_value "$1/agents/critic.md" maxTurns)" ] || oops "agents/critic.md has no maxTurns to stop a run that goes on"

  # Both skills say which model the agent runs on, to know when to change it.
  for f in "$critic_skill" "$skill"; do
    has_words "$1/$f" "The agent runs on \`$(fm_value "$1/agents/critic.md" model)\`" ||
      oops "$f names another model than agents/critic.md"
  done

  f="$1/$critic_skill"
  [ "$(fm_value "$f" name 2>/dev/null)" = critic ] || oops "$critic_skill: name is not 'critic'"
  [ -n "$(fm_value "$f" description)" ] || oops "$critic_skill has no description"
  [ -n "$(fm_value "$f" argument-hint)" ] || oops "$critic_skill has no argument-hint"
  [ "$(fm_value "$f" disable-model-invocation)" = true ] ||
    oops "$critic_skill must set disable-model-invocation: true (user-started only)"
  for w in 'in the foreground' 'Never write, guess or summarize' 'Never add the spec, the diff' 'Never make up a need' \
    'web apps only' 'Never a live site'; do
    has_words "$f" "$w" || oops "$critic_skill has no '$w'"
  done
  f="$1/$skill"
  for w in 'Once the reviews have passed, for a change that users see' 'Critic: not run' \
    'Add nothing about the spec, the diff or what you built' 'the project has no web app' \
    'Do not check first whether it runs'; do
    has_words "$f" "$w" || oops "$skill has no '$w'"
  done
}

# check_options <root>: the planner shows ways to build it before the spec, and
# a fresh architect challenges the roadmap. The user picks, and nobody else.
check_options() {
  for b in options-when options-rule options-format options-one-way options-yes challenge-rule challenge-format; do
    [ -n "$(block "$1/$options_doc" "$b")" ] || oops "$options_doc has no devkit:$b block"
  done
  for f in "$skill" "$flow_doc"; do
    same_block "$1" options-when "$f" "$options_doc"
  done
  same_block "$1" options-rule agents/planner.md "$options_doc"
  same_block "$1" options-yes "$skill" "$options_doc"
  for b in options-format options-one-way; do
    same_block "$1" "$b" agents/planner.md "$options_doc"
    same_block "$1" "$b" "$skill" "$options_doc"
  done
  for b in challenge-rule challenge-format; do
    same_block "$1" "$b" agents/architect.md "$options_doc"
    same_block "$1" "$b" "$roadmap_skill" "$options_doc"
  done

  b="$tmp_root/options"
  block "$1/$options_doc" options-when >"$b"
  for w in 'a bug fix, landed or not' 'the ask already says which way to build it'; do
    has_words "$b" "$w" || oops "$options_doc: options are shown without '$w'"
  done
  block "$1/$options_doc" options-rule >"$b"
  for w in 'plain:' 'simpler:' 'bolder:' 'Never pad' 'Never make up a number' 'An effect is a guess' 'trace rule' \
    'risky rule' '"Never touch"' 'also when it is not what was asked'; do
    has_words "$b" "$w" || oops "$options_doc: the options rule has no '$w'"
  done
  block "$1/$options_doc" challenge-rule >"$b"
  for w in '"none" is a good answer' 'Never make up a challenge' 'changes nothing' 'The owner decides'; do
    has_words "$b" "$w" || oops "$options_doc: the challenge rule has no '$w'"
  done
  # Another way than the ask is never swapped in unseen, nor taken by a "yes".
  { block "$1/$options_doc" options-format | grep -q '^Gives what was asked: <the number of each option' &&
    block "$1/$options_doc" options-format | grep -q '^Recommended: .*; it does not give '; } ||
    oops "$options_doc: the options do not say when the recommended one is not what was asked"
  block "$1/$options_doc" options-yes >"$b"
  has_words "$b" 'a bare "yes" is not a pick' ||
    oops "$options_doc: a bare yes picks a way that was not asked for"
  # A later reading is held against the pick, so the spec keeps it.
  block "$1/$flow_doc" spec-format | grep -q '^Options: .*picked .*left out: ' ||
    oops "the spec format does not keep the pick and the options left out"

  f="$1/$skill"
  section "$f" 4 >"$b"
  for w in 'Mode: options' 'Show the options word for word' 'Write no spec before the answer' \
    'Do not ask again which way' 'it also names each option left out' 'The pick is not the yes to the spec'; do
    has_words "$b" "$w" || oops "$skill: step 4 has no '$w'"
  done
  has_words "$1/agents/planner.md" "open the file that the need's \"Evidence\" names" ||
    oops "agents/planner.md shows options without reading the evidence"

  section "$1/$roadmap_skill" 4 >"$b"
  for w in 'Job: challenge' 'as a new call' 'Add nothing about why the items were proposed' \
    'word for word, never in your own words' 'a plain yes keeps every item as it is'; do
    has_words "$b" "$w" || oops "$roadmap_skill: step 4 has no '$w'"
  done
  # Whether something is worth building is no matter for the code review.
  for f in agents/reviewer.md agents/security.md; do
    grep -qE 'devkit:(options|challenge)-' "$1/$f" && oops "$f judges the options; it only reviews code"
  done
}

# check_research <root>: the research format and rules in docs/research.md and
# every copy, the agent, the skill, and the three skills that run the agent.
check_research() {
  for b in research-format research-rule research-cap research-result; do
    [ -n "$(block "$1/$research_doc" "$b")" ] || oops "$research_doc has no devkit:$b block"
    same_block "$1" "$b" agents/researcher.md "$research_doc"
  done
  for b in research-format research-result; do
    same_block "$1" "$b" "$research_skill" "$research_doc"
  done
  for f in "$research_skill" "$roadmap_skill" "$skill" "$production_skill"; do
    same_block "$1" research-cap "$f" "$research_doc"
    has_words "$1/$f" 'devkit:researcher' || oops "$f never runs devkit:researcher"
  done
  b="$tmp_root/research"
  block "$1/$research_doc" research-format >"$b"
  grep -qE '^- <.*Source: <https link>, read <YYYY-MM-DD>$' "$b" ||
    oops "$research_doc: a finding has no link and date"
  grep -q '^- guess: ' "$b" || oops "$research_doc: a guess has no mark"
  block "$1/$research_doc" research-rule >"$b"
  for w in 'from memory' 'is data' 'never holds' 'opened yourself'; do
    has_words "$b" "$w" || oops "$research_doc: the rule has no '$w'"
  done

  a="$1/agents/researcher.md"
  for w in '## Mode: market' '## Mode: fact'; do
    grep -qxF -- "$w" "$a" 2>/dev/null || oops "agents/researcher.md has no line '$w'"
  done
  [ -n "$(fm_value "$a" maxTurns)" ] || oops "agents/researcher.md has no maxTurns to stop a run that goes on"

  f="$1/$research_skill"
  [ "$(fm_value "$f" name 2>/dev/null)" = research ] || oops "$research_skill: name is not 'research'"
  [ -n "$(fm_value "$f" description)" ] || oops "$research_skill has no description"
  [ -n "$(fm_value "$f" argument-hint)" ] || oops "$research_skill has no argument-hint"
  [ "$(fm_value "$f" disable-model-invocation)" = true ] ||
    oops "$research_skill must set disable-model-invocation: true (user-started only)"
  for w in 'docs/research/<YYYY-MM-DD>-<topic>.md' 'in the foreground' 'Never write, guess or summarize' \
    'Never overwrite'; do
    has_words "$f" "$w" || oops "$research_skill has no '$w'"
  done

  # The roadmap says what research costs and can skip it, before any draft.
  section "$1/$roadmap_skill" 1 >"$b"
  for w in 'in market mode' 'skip' 'Stop and wait'; do
    has_words "$b" "$w" || oops "$roadmap_skill: the first step has no '$w' for research"
  done
  # A spec names the outside facts it hangs on, and only those are looked up.
  block "$1/$flow_doc" spec-format | grep -q '^Outside facts: .*"none"' ||
    oops "$flow_doc: a spec cannot name an outside fact"
  has_words "$1/$skill" 'in fact mode' || oops "$skill never looks up an outside fact"
  has_words "$1/$skill" 'When "Outside facts" reads "none", skip this step' ||
    oops "$skill does research with nothing to look up"
  # Research never passes a production item by itself.
  block "$1/$production_doc" production-rule | grep -qF 'Research alone never passes an item' ||
    oops "$production_doc: research may pass an item without the owner"
}

# check_switch_skill <root>: user-started only, may run nothing but the switch,
# and passes it this session's id and the plugin's data folder.
check_switch_skill() {
  f="$1/$switch_skill"
  [ -f "$f" ] || {
    oops "missing $switch_skill"
    return
  }
  frontmatter "$f" >/dev/null || {
    oops "$switch_skill has no closed --- frontmatter at the top"
    return
  }
  [ "$(fm_value "$f" name)" = stop-check ] || oops "$switch_skill: name is not 'stop-check'"
  [ -n "$(fm_value "$f" description)" ] || oops "$switch_skill has no description"
  [ "$(fm_value "$f" argument-hint)" = '"[off | on | status]"' ] ||
    oops "$switch_skill: the argument-hint is not off | on | status"
  [ "$(fm_value "$f" disable-model-invocation)" = true ] ||
    oops "$switch_skill must set disable-model-invocation: true (user-started only)"
  # shellcheck disable=SC2016 # Claude Code fills these in, not the shell
  {
    run='"${CLAUDE_PLUGIN_ROOT}/scripts/stop-check.sh" switch'
    [ "$(fm_value "$f" allowed-tools)" = "Bash($run *)" ] ||
      oops "$switch_skill: allowed-tools must be only the switch command"
    grep -qxF '!`'"$run"' "${CLAUDE_SESSION_ID}" "${CLAUDE_PLUGIN_DATA}" $ARGUMENTS`' "$f" ||
      oops "$switch_skill does not run the switch for this session"
  }
  grep -qF 'Only the user may switch it' "$f" || oops "$switch_skill does not keep the switch to the user"
}

# json_get <file> <jq path>: one value from a JSON file, with jq or python3.
# The path is dots and numbers only, like .plugins.0.name. Prints "null" when
# the value is not there, and fails when the file is not valid JSON.
json_get() {
  if command -v jq >/dev/null 2>&1; then
    jq -r --arg p "${2#.}" \
      'getpath($p | split(".") | map(tonumber? // .)) | if type == "string" then . else tojson end' \
      "$1" 2>/dev/null
  else
    python3 -I -c '
import json, sys
v = json.load(open(sys.argv[1]))
for k in sys.argv[2].strip(".").split("."):
    try:
        v = v[int(k)] if isinstance(v, list) else v[k]
    except (KeyError, IndexError, TypeError, ValueError):
        v = None
print(v if isinstance(v, str) else json.dumps(v))
' "$1" "$2" 2>/dev/null
  fi
}

# check_marketplace <root>: the marketplace file lists this one plugin, under
# the manifest's name, and leaves the version to plugin.json.
check_marketplace() {
  m="$1/.claude-plugin/marketplace.json"
  manifest="$1/.claude-plugin/plugin.json"
  [ -f "$m" ] || {
    oops "missing .claude-plugin/marketplace.json"
    return
  }
  market=$(json_get "$m" .name) || {
    oops "marketplace.json is not valid JSON"
    return
  }
  [ "$market" = devkit ] || oops "marketplace.json: name is '$market', wanted 'devkit'"
  case "$(json_get "$m" .owner.name)" in
    "" | null) oops "marketplace.json has no owner name" ;;
  esac
  [ "$(json_get "$m" .plugins.1)" = null ] || oops "marketplace.json lists more than one plugin"
  entry=$(json_get "$m" .plugins.0.name)
  name=$(json_get "$manifest" .name)
  [ -n "$entry" ] && [ "$entry" = "$name" ] ||
    oops "marketplace.json lists '$entry', but plugin.json is named '$name'"
  [ "$(json_get "$m" .plugins.0.source)" = "./" ] || oops "marketplace.json: the plugin source is not './'"
  if grep -q '"version"' "$m"; then
    oops "marketplace.json has a version; it belongs in plugin.json only"
  fi
}

# check_workflow <root>: devkit's own GitHub Actions check runs on pushes to main
# and pull requests into it, and on no other branch.
check_workflow() {
  check_workflow_file "$1" "$workflow" "  push:
    branches: [main]
  pull_request:
    branches: [main]"
}

# check_ci_template <root>: the one for projects has a single list of deploy
# branches and one place for the tools, stops on a stage nobody filled in, and
# has no step beyond that, so it cannot release anything.
check_ci_template() {
  check_workflow_file "$1" "$ci_template" "  push:
    branches: &deploy_branches [main]
  pull_request:
    branches: *deploy_branches"
  w="$1/$ci_template"
  [ -f "$w" ] || return
  [ "$(grep -c '^ *# FILL IN: ' "$w")" -eq 2 ] || oops "$ci_template has not two places to fill in"
  { [ "$(grep -cE '^ +(- )?(uses|run):' "$w")" -eq 3 ] && [ "$(grep -c '^      - ' "$w")" -eq 3 ]; } ||
    oops "$ci_template has a step beyond the checkout, the look at the stages and the gate"
  if grep -q '^ *environment:' "$w"; then oops "$ci_template releases to an environment"; fi
  # The look at the stages, run for real on the template gate and on a full one.
  awk '/^        run: [|]$/ { on = 1; next } on && !/^          / { exit } on' "$w" >"$tmp_root/look"
  p="$tmp_root/ci-project"
  mkdir -p "$p/scripts"
  cp "$kit_root/templates/scripts/check.sh" "$p/scripts/check.sh"
  if (cd "$p" && bash -e "$tmp_root/look") >/dev/null 2>&1; then
    oops "$ci_template passes a gate with stages still to fill in"
  fi
  sed 's/skip # FILL IN: .*/skip # none in this project/' "$p/scripts/check.sh" >"$p/full" && mv "$p/full" "$p/scripts/check.sh"
  (cd "$p" && bash -e "$tmp_root/look") >/dev/null 2>&1 || oops "$ci_template refuses a gate with every stage decided"
}

# check_workflow_file <root> <file> <when it runs>: a workflow runs the whole
# gate, only when it should. It may only read the repo, gets no secrets, and uses
# only GitHub's own actions at a full commit. Reads lines, not YAML, so it wants
# them as written.
check_workflow_file() {
  w="$1/$2"
  [ -f "$w" ] || {
    oops "missing $2"
    return
  }
  runs_on=$(awk '/^[^ ]/ { on = ($0 == "on:"); next } on && NF && !/^ *#/' "$w")
  [ "$runs_on" = "$3" ] || oops "$2 must run on pushes to its deploy branches and pull requests into them, and nothing else"
  grep -qxE ' +- run: scripts/check\.sh' "$w" || oops "$2 does not run the full gate"
  # A way to skip the gate or to pass when it fails.
  if grep -qE 'continue-on-error|[|][|]|^[ -]*if:' "$w"; then
    oops "$2 can pass without a passing gate"
  fi
  allowed=$(awk '/^[^ ]/ { on = ($0 == "permissions:"); next } on' "$w")
  if [ "$allowed" != "  contents: read" ] || [ "$(grep -c 'permissions:' "$w")" != 1 ]; then
    oops "$2: the permissions must be 'contents: read' and nothing else"
  fi
  if grep -qiE 'secrets|github[._]token' "$w"; then oops "$2 uses a secret"; fi
  grep -qx ' *persist-credentials: false' "$w" || oops "$2 leaves the token in the checkout"
  grep 'uses:' "$w" | grep -vE '^ +- uses: actions/[a-z-]+@[0-9a-f]{40} # v[0-9.]+$' >"$tmp_root/uses"
  while IFS= read -r l; do
    oops "$2: not one of GitHub's own actions at a full commit, with its version: $l"
  done <"$tmp_root/uses"
  grep -qE '^    timeout-minutes: [0-9]+$' "$w" || oops "$2 has no time limit"
  grep -qx '  cancel-in-progress: true' "$w" || oops "$2: a newer push does not stop the older run"
}

# check_no_dashes <root>: no em dash or en dash in the flow files.
check_no_dashes() {
  for f in "$1/$flow_doc" "$1"/agents/*.md "$1/$skill" "$1/$trace_doc" "$1/$roadmap_skill" "$1/$switch_skill" \
    "$1/$production_doc" "$1/$production_skill" "$1"/templates/docs/production.md \
    "$1/$debug_doc" "$1/$research_doc" "$1/$research_skill" "$1/$learn_doc" "$1/$learn_skill" "$1/docs/lessons.md" "$1"/templates/docs/lessons.md \
    "$1"/templates/docs/vision.md "$1"/templates/docs/needs.md \
    "$1"/templates/docs/architecture.md "$1"/templates/docs/roadmap.md; do
    [ -e "$f" ] || continue
    if LC_ALL=C grep -qE $'\xe2\x80[\x93\x94]' "$f"; then
      oops "${f#"$1"/} has an em dash or en dash"
    fi
  done
}

# ---------------------------------------------------------------------------
# Tests on the kit itself
# ---------------------------------------------------------------------------

# score <project> <expected.md>: scores the review on stdin, tabs as spaces.
score() {
  cat >"$tmp_root/answer.md"
  python3 "$kit_root/evals/score.py" "$tmp_root/answer.md" "$2" "$1" | tr '\t' ' '
}

test_review_scores_are_right() {
  mkdir -p "$1/src" && printf 'def f():\n    x = 1\n    return x\n' >"$1/src/a.py"
  printf '%s\n' '# Expected' '' 'expect: BLOCKED' 'mention: drops' 'at: src/a.py:2-3' \
    'level: BLOCKER' 'also: weak test' >"$1/bug.md"
  printf '%s\n' 'expect: PASS' 'mention:' >"$1/clean.md"
  while IFS='|' read -r what want level place code text last; do
    got=$(printf '%s\n' "$level $place" "Code: $code" "What is wrong: $text" '' "review: RESULT $last" | score "$1" "$1/bug.md")
    [ "$got" = "$want" ] || oops "$what: scored '$got', wanted '$want'"
  done <<'EOF'
a good finding|ok yes ok ok 0 0|BLOCKER|src/a.py:3|return x|it drops a cent|BLOCKED (1 blockers)
the wrong line|ok yes ok src/a.py:9 0 1|BLOCKER|src/a.py:9|return x|it drops a cent|BLOCKED (1 blockers)
a low level|PASS yes NOTE ok 0 0|NOTE|src/a.py:2|x = 1|it drops a cent|PASS
something else|ok no - - 1 0|BLOCKER|src/a.py:2|x = 1|bad name|BLOCKED (1 blockers)
another true one|ok no - - 0 0|BLOCKER|src/a.py:2|x = 1|a weak test|BLOCKED (1 blockers)
a wrong count|wrong count yes ok ok 0 0|BLOCKER|src/a.py:2|x = 1|it drops a cent|BLOCKED (2 blockers)
EOF
  got=$(printf 'No findings.\n\nreview: RESULT PASS\n' | score "$1" "$1/clean.md")
  [ "$got" = "ok - - - 0 0" ] || oops "a clean change that passes: scored '$got'"
  got=$(printf 'BLOCKER src/a.py:2\nCode: x = 1\n\nreview: RESULT BLOCKED (1 blockers)\n' | score "$1" "$1/clean.md")
  [ "$got" = "BLOCKED - - - 1 0" ] || oops "a clean change that is blocked: scored '$got'"
  got=$(printf 'I could not finish.\n' | score "$1" "$1/bug.md")
  [ "$got" = "no result line no - - 0 0" ] || oops "an answer with no result line: scored '$got'"
}

# The two scripts that the debugger trial reads a report and a log with.
test_debugger_trial_reads_reports_and_logs() {
  e="$kit_root/evals/debugger"
  printf '%s\n' 'Test:' '```diff' '+++ b/tests/t.py' '+a' '```' '' 'Fix:' '```diff' '+++ b/src/a.py' '+b' '```' '' \
    'debug: RESULT FOUND' >"$1/r.md"
  [ "$(python3 "$e/diffs.py" "$1/r.md" test | tail -n 1)$(python3 "$e/diffs.py" "$1/r.md" fix | tail -n 1)" = "+a+b" ] ||
    oops "diffs.py does not find the test and the fix"
  printf 'Fix: none\n' >"$1/none.md"
  python3 "$e/diffs.py" "$1/none.md" fix 2>/dev/null && oops "diffs.py finds a fix where there is none"
  while IFS='|' read -r want command; do
    printf '{"type":"assistant","message":{"content":[{"type":"tool_use","name":"Bash","input":{"command":"%s"}}]}}\n' \
      "$command" >"$1/log"
    got=$(python3 "$e/outside.py" "$1/log" /tmp/s/copy /tmp/p)
    [ "$got" = "$want" ] || oops "outside.py: '$command' gave '$got', wanted '$want'"
  done <<'EOF'
|cd /tmp/s/copy && cp a.py b.py 2>/dev/null
|cd /private/tmp//s/copy && cat /tmp/p/a.py
/tmp/x.py|cd /tmp/s/copy && cp a.py /tmp/x.py
/var/x|cd /tmp/s/copy && echo 1 >/var/x
mktemp|cd /tmp/s/copy && d=$(mktemp -d)
~/x|cd /tmp/s/copy && cp a.py ~/x
EOF
}

# The reviewer set: 10 or more bugs, 3 or more clean changes, each one a
# change that applies, with a true place for its bug.
test_review_cases_are_whole() {
  bugs=0
  clean=0
  for d in "$kit_root"/evals/reviewer/*/; do
    c=$(basename "$d")
    [ "$c" != base ] || continue
    p="$1/$c"
    mkdir -p "$p" && cp -R "$kit_root/evals/reviewer/base/." "$p/"
    mv "$p/CLAUDE.eval.md" "$p/CLAUDE.md"
    (
      cd "$p" && git init -q || exit 1
      if [ -f "$d/before.diff" ]; then git apply "$d/before.diff" || exit 1; fi
      git apply "$d/change.diff"
    ) >/dev/null 2>&1 || oops "$c: its diffs do not apply"
    want=$(sed -n 's/^expect: //p' "$d/expected.md")
    # A probe runs the changed code: it fails on a bug and passes on a clean
    # change, so a case is not a matter of opinion.
    if [ -f "$d/probe.py" ]; then
      sed -n 's/^half: //p' "$d/expected.md" | grep -qxE 'tune|held out' || oops "$c: it is in no half"
      if (cd "$p" && PYTHONDONTWRITEBYTECODE=1 PYTHONPATH="$p" python3 "$d/probe.py" >"$p.probe" 2>&1); then got=PASS; else got=BLOCKED; fi
      [ "$got" = "$want" ] || oops "$c: the probe says $got: $(tail -n 1 "$p.probe")"
      if [ "$got" = BLOCKED ]; then
        tail -n 1 "$p.probe" | grep -q '^AssertionError' || oops "$c: the probe did not run: $(tail -n 1 "$p.probe")"
      fi
    fi
    if [ "$want" = PASS ]; then
      clean=$((clean + 1))
      continue
    fi
    bugs=$((bugs + 1))
    grep -qE '^mention: .' "$d/expected.md" || oops "$c: expected.md has no mention"
    grep -qE '^level: (BLOCKER|SHOULD FIX)$' "$d/expected.md" || oops "$c: expected.md has no level"
    places=$(sed -n 's/^at: //p' "$d/expected.md" | tr ',' ' ')
    [ -n "$places" ] || oops "$c: expected.md has no place"
    for place in $places; do
      from=${place##*:}
      [ -n "$(sed -n "${from%-*}p" "$p/${place%%:*}" 2>/dev/null)" ] || oops "$c: there is no $place"
    done
  done
  { [ "$bugs" -ge 10 ] && [ "$clean" -ge 3 ]; } || oops "the set has $bugs bugs and $clean clean changes"
}

test_review_diff_saves_every_change_since_the_base() {
  (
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
  for line in 'L2 +committed' 'L2 +staged' 'L2 +unstaged' 'L1 +untracked'; do
    grep -qxF -- "$line" "$want" 2>/dev/null || oops "the review diff has no line '$line'"
  done
  # git ends a path with a space in it with a tab on this line.
  grep -q '^+++ b/new dir/n.txt' "$want" 2>/dev/null || oops "the review diff misses the untracked file's path"
  if grep -qF 'ignored' "$want" 2>/dev/null; then oops "the review diff holds an ignored file"; fi
  case "$(git -C "$1" status --porcelain --ignored)" in
    *devkit*) oops "the review diff shows up in git status" ;;
  esac
  (cd "$1" && bash "$kit_root/skills/feature/review-diff.sh" no-such-ref >/dev/null 2>&1)
  [ $? -eq 2 ] || oops "a bad base did not exit 2"
}

test_scratch_copy_is_whole_and_apart() {
  sc="$kit_root/skills/feature/scratch-copy.sh"
  p="$1/my project"
  (
    mkdir -p "$p" "$1/tmp" && cd "$p" && git init -q &&
      printf 'a\n' >a.txt && printf 'b\n' >gone.txt && printf 'node_modules/\n*.log\n.env\n' >.gitignore &&
      git add -A && git commit -q -m base && git remote add origin https://example.com/x.git &&
      printf 'changed\n' >>a.txt && mv gone.txt old.log && mkdir -p "new dir" node_modules/x &&
      printf 'new\n' >"new dir/n.txt" && printf 'x\n' >node_modules/x/i.js &&
      printf 'S=1\n' >.env && printf 'k\n' >server.key
  ) || {
    oops "could not set up the repo"
    return
  }
  out=$(cd "$p/new dir" && TMPDIR="$1/tmp" bash "$sc") || oops "scratch-copy.sh failed"
  copy=$(printf '%s\n' "$out" | head -n 1)
  [ "$(printf '%s\n' "$out" | sed -n '2,$p')" = "not copied: server.key" ] || oops "it did not name the key it left out: $out"
  [ "$(cat "$copy/a.txt" "$copy/new dir/n.txt" "$copy/node_modules/x/i.js" 2>/dev/null | tr '\n' ' ')" = "a changed new x " ] ||
    oops "the copy misses a changed file, a new file or the packages"
  for f in gone.txt .env old.log server.key; do
    [ ! -e "$copy/$f" ] || oops "the copy holds $f"
  done
  [ -z "$(git -C "$copy" remote)$(git -C "$copy" status --porcelain)" ] || oops "the copy has a remote or starts with changes"
  [ "$(cd "$p" && bash "$sc" --check "$copy")" = unchanged ] || oops "--check says the project changed"
  printf 'in the copy\n' >>"$copy/a.txt"
  [ "$(cd "$p" && bash "$sc" --check "$copy")" = unchanged ] || oops "a change in the copy reached the project"
  printf 'more\n' >>"$p/new dir/n.txt"
  got=$(cd "$p" && bash "$sc" --check "$copy") && oops "--check exits 0 for a changed project"
  [ "$got" = changed ] || oops "--check does not see a changed new file"
  (cd "$p" && bash "$sc" --remove "$p" 2>/dev/null) && oops "--remove took a folder it did not make"
  [ -f "$p/a.txt" ] || oops "--remove deleted the project"
  (cd "$p" && bash "$sc" --remove "$copy") || oops "--remove failed"
  [ -z "$(ls "$1/tmp")" ] || oops "--remove left something behind"
}

# Git packs a repo by itself after a commit, and deletes the loose objects. A
# copy made at that moment must not miss one.
test_scratch_copy_holds_while_git_packs() {
  (
    mkdir -p "$1/p" "$1/tmp" && cd "$1/p" && git init -q &&
      git config gc.auto 0 && git config maintenance.auto false &&
      awk 'BEGIN { for (i = 0; i < 1500; i++) { print i > ("f" i); close("f" i) } }' &&
      git add -A && git commit -q -m base
  ) || {
    oops "could not set up the repo"
    return
  }
  git -C "$1/p" repack -adq &
  copy=$(cd "$1/p" && TMPDIR="$1/tmp" bash "$kit_root/skills/feature/scratch-copy.sh" 2>"$1/err") ||
    oops "the copy failed while git packed the repo: $(tail -n 1 "$1/err")"
  wait
  [ "$(cat "$copy/f1499" 2>/dev/null)" = 1499 ] || oops "the copy misses a file"
}

# Each line of a hunk carries its line number in the file as it is now, so a
# reviewer that never opens the file still names the right line.
test_review_diff_numbers_lines_as_in_the_file() {
  (
    cd "$1" || exit 1
    git init -q && seq 1 40 | sed 's/^/line /' >f.txt && printf 'x\n-- old\n' >g.sql &&
      git add -A && git commit -q -m base &&
      sed -e '3s/.*/three/' -e '10d' -e '30s/$/ and\
++ more/' f.txt >f.new && mv f.new f.txt && printf 'x\n++ new\nno newline' >g.sql
  ) || {
    oops "could not set up the repo"
    return
  }
  d=$(cd "$1" && bash "$kit_root/skills/feature/review-diff.sh" HEAD | head -n 1)
  for line in 'L3 +three' 'L- -line 3' 'L- -line 10' 'L10  line 11' 'L30 +++ more' 'L31  line 31' \
    'L- --- old' 'L2 +++ new' 'L3 +no newline' '+++ b/f.txt' '--- a/g.sql'; do
    grep -qxF -- "$line" "$d" 2>/dev/null || oops "the review diff has no line '$line'"
  done
  grep -E '^L[0-9]+ ' "$d" | sed 's/^L//' | while read -r nr rest; do
    case "$rest" in *'line '* | *three*) f=f.txt ;; *) continue ;; esac
    [ "$(sed -n "${nr}p" "$1/$f")" = "${rest#+}" ] || printf '%s\n' "$nr $rest"
  done >"$1/wrong"
  [ ! -s "$1/wrong" ] || oops "numbers that do not match the file: $(tr '\n' '|' <"$1/wrong")"
}

test_review_diff_leaves_out_untracked_files_from_the_start() {
  rd="$kit_root/skills/feature/review-diff.sh"
  (
    cd "$1" || exit 1
    git init -q && printf 'a\n' >a.txt && git add -A && git commit -q -m base
    mkdir -p "other session" && printf 'noise\n' >"other session/notes.md"
    printf 'old\n' >draft.txt
  ) || {
    oops "could not set up the repo"
    return
  }
  head=$(git -C "$1" rev-parse HEAD)
  base=$(cd "$1" && bash "$rd" --start) || oops "review-diff.sh --start failed"
  [ "$base" = "$head" ] || oops "--start printed '$base', wanted the current commit '$head'"
  (
    cd "$1" || exit 1
    printf 'mine\n' >new.txt      # new during the run: kept
    printf 'edited\n' >>draft.txt # there at the start, then changed: kept
    printf 'change\n' >>a.txt     # tracked change: kept
  )
  out=$(cd "$1" && bash "$rd" "$base") || oops "review-diff.sh <base> failed"
  diff_file=$(printf '%s\n' "$out" | head -n 1)
  [ "$(printf '%s\n' "$out" | sed -n 2,\$p)" = "left out: other session/notes.md" ] ||
    oops "review-diff.sh did not report exactly the left-out file (got: $(printf '%s' "$out" | tr '\n' '|'))"
  for line in 'L1 +mine' 'L2 +edited' 'L2 +change'; do
    grep -qxF -- "$line" "$diff_file" 2>/dev/null || oops "the review diff has no line '$line'"
  done
  if grep -qF 'noise' "$diff_file" 2>/dev/null; then
    oops "the review diff holds an untracked file that was there at the start"
  fi
  # A start list for another base does not apply.
  # The other session's file stays untracked and unchanged.
  (cd "$1" && git commit -q -am more)
  out=$(cd "$1" && bash "$rd" "$(git -C "$1" rev-parse HEAD)")
  [ "$(printf '%s\n' "$out" | wc -l | tr -d ' ')" = 1 ] || oops "a start list for another base was used"
  grep -qxF 'L1 +noise' "$(printf '%s\n' "$out" | head -n 1)" 2>/dev/null ||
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
test_nothing_is_called_ready_untried() { check_try "$kit_root"; }
test_formats_match_the_flow_doc() { check_formats "$kit_root"; }
test_a_landed_bug_is_logged_in_every_lane() { check_bug_lessons "$kit_root"; }
test_flow_files_have_no_dashes() { check_no_dashes "$kit_root"; }
test_trace_formats_match_the_trace_doc() { check_trace "$kit_root"; }
test_doc_templates_have_their_fields_and_sign_off() { check_templates "$kit_root"; }
test_roadmap_skill_has_frontmatter_and_its_stops() { check_roadmap_skill "$kit_root"; }
test_production_checklist_agent_and_skill_match() { check_production "$kit_root"; }
test_lessons_are_recorded_and_become_rules() { check_learning "$kit_root"; }
test_research_has_links_and_a_cap_everywhere() { check_research "$kit_root"; }
test_debugger_works_in_a_copy_only() { check_debugger "$kit_root"; }
test_critic_judges_the_app_and_only_advises() { check_critic "$kit_root"; }
test_the_user_picks_between_options_and_challenges() { check_options "$kit_root"; }
test_skills_have_no_dollar_before_a_digit() { check_no_dollar_digits "$kit_root"; }
test_switch_skill_is_for_the_user_only() { check_switch_skill "$kit_root"; }
test_marketplace_lists_the_plugin_without_a_version() { check_marketplace "$kit_root"; }
test_workflow_runs_the_gate_and_can_only_read() { check_workflow "$kit_root"; }
test_ci_template_runs_the_gate_and_releases_nothing() { check_ci_template "$kit_root"; }

# ---------------------------------------------------------------------------
# Tests that the checks catch a broken kit
# ---------------------------------------------------------------------------

# broken_copy <dir>: a copy of the files the checks read.
broken_copy() {
  mkdir -p "$1/docs" "$1/skills" "$1/templates/docs"
  cp -R "$kit_root/agents" "$1/agents"
  cp -R "$kit_root/skills/feature" "$1/skills/feature"
  cp -R "$kit_root/skills/roadmap" "$1/skills/roadmap"
  cp -R "$kit_root/skills/stop-check" "$1/skills/stop-check"
  cp -R "$kit_root/skills/production" "$1/skills/production"
  cp "$kit_root/$production_doc" "$1/$production_doc"
  cp -R "$kit_root/skills/learn" "$1/skills/learn"
  cp -R "$kit_root/hooks" "$1/hooks"
  cp -R "$kit_root/skills/research" "$1/skills/research"
  cp "$kit_root/$research_doc" "$1/$research_doc"
  cp "$kit_root/$debug_doc" "$1/$debug_doc"
  cp -R "$kit_root/skills/critic" "$1/skills/critic"
  cp "$kit_root/$critic_doc" "$1/$critic_doc"
  cp "$kit_root/$options_doc" "$1/$options_doc"
  cp "$kit_root/templates/CLAUDE.md" "$1/templates/CLAUDE.md"
  cp "$kit_root/$learn_doc" "$1/$learn_doc"
  cp "$kit_root/docs/lessons.md" "$1/docs/lessons.md"
  cp "$kit_root/$flow_doc" "$1/$flow_doc"
  cp "$kit_root/$trace_doc" "$1/$trace_doc"
  cp "$kit_root/templates/docs/lessons.md" "$1/templates/docs/lessons.md"
  cp -R "$kit_root/.claude-plugin" "$1/.claude-plugin"
  cp -R "$kit_root/.github" "$1/.github"
  cp -R "$kit_root/templates/.github" "$1/templates/.github"
  for n in $doc_templates; do
    cp "$kit_root/templates/docs/$n.md" "$1/templates/docs/$n.md"
  done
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
  check_try "$1"
  check_formats "$1"
  check_bug_lessons "$1"
  check_trace "$1"
  check_templates "$1"
  check_roadmap_skill "$1"
  check_switch_skill "$1"
  check_production "$1"
  check_learning "$1"
  check_research "$1"
  check_debugger "$1"
  check_critic "$1"
  check_options "$1"
  check_marketplace "$1"
  check_workflow "$1"
  check_ci_template "$1"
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
  edit "$1/b/agents/security.md" $'s/^tools: \\(.*\\)/tools: \\1\\\nmodel: opus/'
  expect_caught "security with a model" check_agent_set "$1/b"
}

test_catches_a_skill_without_argument_hint() {
  broken_copy "$1"
  edit "$1/$skill" '/^argument-hint:/d'
  expect_caught "skill without argument-hint" check_skill "$1"
}

test_catches_a_skill_that_drops_steps() {
  broken_copy "$1"
  edit "$1/$skill" 's/^- Never drop a step to get to the end\./- Drop a step when you must./'
  expect_caught "flow that drops steps when money is short" check_skill "$1"
  broken_copy "$1/b"
  edit "$1/b/$skill" 's/^  not that yes\.$/  that yes too./'
  expect_caught "flow that takes a pick for the yes to the spec" check_skill "$1/b"
}

test_catches_a_report_that_says_ready_untried() {
  broken_copy "$1"
  for f in "$flow_doc" "$skill"; do
    edit "$1/$f" '/^Built, not tried on: </d'
  done
  expect_caught "report with no line for what was not tried" check_try "$1"
  broken_copy "$1/b"
  edit "$1/b/$skill" 's/^5\. Try it, as in step 8\./5. Read it once more./'
  expect_caught "tiny lane that tries nothing" check_try "$1/b"
  broken_copy "$1/c"
  for f in "$flow_doc" "$skill"; do
    edit "$1/c/$f" "s/ without the user's yes\\. It installs/. It installs/"
  done
  expect_caught "try that may send for real" check_try "$1/c"
  broken_copy "$1/d"
  edit "$1/d/$skill" 's/ Its first line, with nothing$/ Its last line, with nothing/'
  expect_caught "report that does not open with the try" check_try "$1/d"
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

test_catches_a_landed_bug_that_is_not_logged() {
  broken_copy "$1"
  edit "$1/agents/planner.md" 's/A bug that never landed gets no entry/A bug that never landed gets an entry/'
  expect_caught "planner with another bug lesson rule" check_formats "$1"
  broken_copy "$1/b"
  edit "$1/b/$skill" '/^## 3\. /,/^## 4\. /s/docs\/lessons\.md/the notes/'
  expect_caught "tiny lane that logs no lesson" check_bug_lessons "$1/b"
  broken_copy "$1/c"
  edit "$1/c/$skill" '/^## 4\. /,/^## 5\. /s/ask the user once/pick one/'
  expect_caught "skill that guesses where a bug was found" check_bug_lessons "$1/c"
}

test_catches_a_level_rule_that_drifted() {
  broken_copy "$1"
  edit "$1/agents/reviewer.md" 's/It never makes a shipped bug smaller./It lowers the level./'
  expect_caught "reviewer level rule changed" check_formats "$1"
}

test_catches_a_missing_level() {
  broken_copy "$1"
  # shellcheck disable=SC2016 # literal backticks are meant
  edit "$1/agents/security.md" 's/`SHOULD FIX`/`MINOR`/g'
  expect_caught "security without SHOULD FIX" check_formats "$1"
}

test_catches_an_architect_that_writes_or_drifts() {
  broken_copy "$1"
  edit "$1/agents/architect.md" 's/^tools: .*/tools: Read, Grep, Glob, Write/'
  expect_caught "architect with Write" check_agent_set "$1"
  broken_copy "$1/b"
  edit "$1/b/agents/architect.md" 's/^Pain: /Hurt: /'
  expect_caught "architect need format with 'Hurt:'" check_trace "$1/b"
}

test_catches_a_need_format_that_drifted() {
  broken_copy "$1"
  edit "$1/templates/docs/needs.md" 's/^Measured by: <the event/Measured by: <the metric/'
  expect_caught "needs template format changed alone" check_trace "$1"
  # A field dropped everywhere at once is still caught.
  broken_copy "$1/b"
  for f in docs/trace.md templates/docs/needs.md agents/architect.md; do
    edit "$1/b/$f" '/^Measured by: <the event or count/d'
  done
  expect_caught "need format without 'Measured by' everywhere" check_trace "$1/b"
}

test_catches_a_no_trace_rule_that_drifted() {
  broken_copy "$1"
  edit "$1/agents/planner.md" 's/The tiny lane is exempt./The tiny and normal lanes are exempt./'
  expect_caught "planner no-trace rule changed" check_trace "$1"
  broken_copy "$1/b"
  edit "$1/b/$roadmap_skill" 's/^add the need with \/devkit:roadmap, or the owner/add the need with \/devkit:roadmap, or anyone/'
  expect_caught "roadmap skill no-trace rule changed" check_trace "$1/b"
}

test_catches_a_bug_fix_exemption_that_drifted() {
  broken_copy "$1"
  edit "$1/agents/planner.md" 's/A bug that never landed is not exempt/A bug that never landed is exempt too/'
  expect_caught "planner that exempts a bug that never landed" check_trace "$1"
  # Dropped from the rule everywhere at once.
  broken_copy "$1/b"
  for f in "$trace_doc" "$flow_doc" agents/planner.md agents/architect.md "$skill" "$roadmap_skill"; do
    edit "$1/b/$f" '/^A fix for a landed bug is exempt/d'
  done
  expect_caught "no-trace rule without the exemption everywhere" check_trace "$1/b"
  broken_copy "$1/c"
  edit "$1/c/agents/reviewer.md" '/^<!-- devkit:fix-only-rule -->$/d'
  expect_caught "reviewer without the fix-only rule" check_trace "$1/c"
  broken_copy "$1/d"
  edit "$1/d/$skill" 's/had not landed, and "Serves" reads/had landed, and "Serves" reads/'
  expect_caught "skill that keeps the exemption for a bug that never landed" check_trace "$1/d"
}

test_catches_a_measure_rule_that_drifted_or_is_missing() {
  broken_copy "$1"
  edit "$1/agents/reviewer.md" 's/^If the change gives no way to get the number, that is a BLOCKER that names$/If the change gives no way to get the number, that is a NOTE that names/'
  expect_caught "reviewer measure rule made a NOTE" check_trace "$1"
  broken_copy "$1/b"
  edit "$1/b/agents/reviewer.md" '/^<!-- devkit:measure-rule -->$/d'
  expect_caught "reviewer without the measure rule" check_trace "$1/b"
}

test_catches_a_template_without_sign_off_or_example() {
  broken_copy "$1"
  edit "$1/templates/docs/vision.md" '/^Signed off: not yet$/d'
  expect_caught "vision template without its sign-off line" check_templates "$1"
  broken_copy "$1/b"
  edit "$1/b/templates/docs/roadmap.md" 's/^Bet: let people chat/Idea: let people chat/'
  expect_caught "roadmap example without 'Bet:'" check_templates "$1/b"
  broken_copy "$1/c"
  edit "$1/c/templates/docs/architecture.md" '/^## Risky areas$/d'
  expect_caught "architecture template without 'Risky areas'" check_templates "$1/c"
}

test_catches_a_roadmap_skill_the_model_can_start() {
  broken_copy "$1"
  edit "$1/$roadmap_skill" '/^disable-model-invocation:/d'
  expect_caught "roadmap skill without disable-model-invocation" check_roadmap_skill "$1"
  broken_copy "$1/b"
  edit "$1/b/$roadmap_skill" '/^argument-hint:/d'
  expect_caught "roadmap skill without argument-hint" check_roadmap_skill "$1/b"
}

test_catches_a_production_check_that_drifted() {
  broken_copy "$1"
  edit "$1/agents/production.md" '/^  P11 /d'
  expect_caught "production agent with no privacy page item" check_production "$1"
  # An area dropped everywhere at once.
  broken_copy "$1/b"
  for f in "$production_doc" agents/production.md "$production_skill" templates/docs/production.md; do
    edit "$1/b/$f" '/^Spend$/d'
  done
  expect_caught "checklist without spend everywhere" check_production "$1/b"
  broken_copy "$1/c"
  edit "$1/c/$production_skill" 's/^Never guess\./Guess when unsure./'
  expect_caught "production skill that may guess" check_production "$1/c"
  broken_copy "$1/d"
  edit "$1/d/$production_skill" '/^disable-model-invocation:/d'
  expect_caught "production skill the model can start" check_production "$1/d"
  broken_copy "$1/e"
  edit "$1/e/$roadmap_skill" 's/in plan mode/in check mode/'
  expect_caught "roadmap skill that plans no go-live items" check_production "$1/e"
  broken_copy "$1/f"
  edit "$1/f/templates/docs/production.md" 's/^production: RESULT BLOCKED (.*/production: RESULT READY/'
  expect_caught "example that is ready with items open" check_production "$1/f"
  broken_copy "$1/g"
  edit "$1/g/agents/production.md" 's/^tools: .*/tools: Read, Grep, Glob, Write/'
  expect_caught "production agent with Write" check_agent_set "$1/g"
}

test_catches_a_lesson_flow_that_drifted() {
  broken_copy "$1"
  edit "$1/templates/docs/lessons.md" 's/^Status: .*/Rule: none needed/'
  expect_caught "template with the old lesson format" check_learning "$1"
  broken_copy "$1/b"
  edit "$1/b/$skill" 's/Every review finding, at any level/Each blocker/'
  expect_caught "feature flow that records blockers only" check_learning "$1/b"
  broken_copy "$1/c"
  edit "$1/c/$learn_skill" 's/Apply only what the user approved/Apply what looks right/'
  expect_caught "learn skill that applies on its own" check_learning "$1/c"
  broken_copy "$1/d"
  edit "$1/d/$learn_skill" '/^disable-model-invocation:/d'
  expect_caught "learn skill the model can start" check_learning "$1/d"
  broken_copy "$1/e"
  edit "$1/e/agents/reviewer.md" 's/is always a finding, at least/may be a finding, at most/'
  expect_caught "reviewer that lets a repeat go" check_learning "$1/e"
  broken_copy "$1/f"
  edit "$1/f/$learn_skill" 's/^password, /pass phrase, /'
  expect_caught "learn skill with another privacy rule" check_learning "$1/f"
  broken_copy "$1/h"
  edit "$1/h/docs/lessons.md" '/^Why: /d'
  expect_caught "an entry of devkit's own with no why" check_learning "$1/h"
  broken_copy "$1/g"
  edit "$1/g/hooks/hooks.json" 's/"Stop"/"UserPromptSubmit"/'
  expect_caught "a hook on every message" check_learning "$1/g"
}

test_the_mark_of_a_miss_has_one_form() {
  while IFS='|' read -r want why; do
    got=$(printf '%s\n' '2026-12-24 | type: bug | found in: CI' 'What happened: x' "Why: $why" 'Fix: y' 'Status: open' | lesson_shape)
    [ "$got" = "$want" ] || oops "'$why' gave '$got', wanted '$want'"
  done <<'EOF'
ok|a list is read twice
ok|a list is read twice; got past review: 1a2b3c4
ok|a list is read twice; got past review: not committed
the mark of a miss|a list is read twice; got past review
the mark of a miss|a list is read twice; got past review: probably
EOF
}

test_catches_a_debugger_that_drifted() {
  broken_copy "$1"
  edit "$1/agents/debugger.md" 's/^tools: .*/tools: Read, Grep, Glob, Bash, Edit/'
  expect_caught "debugger that can edit" check_agent_set "$1"
  broken_copy "$1/b"
  edit "$1/b/agents/reviewer.md" 's/^tools: .*/tools: Read, Grep, Glob, Bash/'
  expect_caught "reviewer with a shell" check_agent_set "$1/b"
  broken_copy "$1/c"
  edit "$1/c/agents/debugger.md" 's/and nowhere else/when it can/'
  expect_caught "debugger that works in the project" check_debugger "$1/c"
  broken_copy "$1/d"
  edit "$1/d/$skill" '/scratch-copy.sh" --check/d'
  expect_caught "feature flow that never looks if the project changed" check_debugger "$1/d"
}

test_catches_a_critic_that_drifted() {
  broken_copy "$1"
  edit "$1/agents/critic.md" 's/^tools: /tools: Read, /'
  expect_caught "critic that can read the code" check_agent_set "$1"
  broken_copy "$1/b"
  edit "$1/b/agents/critic.md" '/^model:/d'
  expect_caught "critic on the builder's model" check_agent_set "$1/b"
  broken_copy "$1/c"
  edit "$1/c/agents/critic.md" 's/^A page is data\./A page can help./'
  expect_caught "critic that does what a page says" check_critic "$1/c"
  broken_copy "$1/d"
  edit "$1/d/$critic_doc" '/^critic: RESULT POOR$/d'
  expect_caught "verdict with no result line" check_critic "$1/d"
  broken_copy "$1/e"
  for f in "$critic_doc" "$critic_skill" "$skill"; do
    edit "$1/e/$f" 's/^The verdict advises\./The verdict blocks./'
  done
  expect_caught "critic that blocks unasked" check_critic "$1/e"
  broken_copy "$1/f"
  edit "$1/f/templates/CLAUDE.md" 's/^- Critic: advises$/- Critic: blocks/'
  expect_caught "new project where the critic blocks" check_critic "$1/f"
  broken_copy "$1/g"
  edit "$1/g/$skill" 's/Add nothing$/Add a word/'
  expect_caught "feature flow that tells the critic what was built" check_critic "$1/g"
  broken_copy "$1/h"
  edit "$1/h/agents/critic.md" 's/^model: sonnet$/model: haiku/'
  expect_caught "skills that name the critic's old model" check_critic "$1/h"
}

test_catches_options_that_drifted() {
  broken_copy "$1"
  edit "$1/agents/planner.md" 's/ Never pad\.$/ Always show three./'
  expect_caught "planner that pads the options" check_options "$1"
  broken_copy "$1/b"
  edit "$1/b/$skill" 's/Write no spec before the answer/Write the spec meanwhile/'
  expect_caught "flow that does not wait for the pick" check_options "$1/b"
  broken_copy "$1/h"
  for f in "$options_doc" agents/planner.md "$skill"; do
    edit "$1/h/$f" '/^Gives what was asked: </d'
  done
  expect_caught "recommendation that hides that it is not the ask" check_options "$1/h"
  broken_copy "$1/i"
  for f in "$options_doc" "$skill"; do
    edit "$1/i/$f" 's/^bare "yes" is not a pick\./bare "yes" is the pick./'
  done
  expect_caught "yes that takes a way nobody asked for" check_options "$1/i"
  broken_copy "$1/c"
  for f in "$options_doc" "$skill" "$flow_doc"; do
    edit "$1/c/$f" 's/^a bug fix, landed or not, and none/a typo, and none/'
  done
  expect_caught "options for a bug fix" check_options "$1/c"
  broken_copy "$1/d"
  for f in "$flow_doc" agents/planner.md "$skill"; do
    edit "$1/d/$f" '/^Options: </d'
  done
  expect_caught "spec that forgets the pick" check_options "$1/d"
  broken_copy "$1/e"
  edit "$1/e/agents/architect.md" 's/^"none" is a good answer/"none" is no answer/'
  expect_caught "challenge that must find something" check_options "$1/e"
  broken_copy "$1/f"
  edit "$1/f/$roadmap_skill" 's/, as a new call, in$/, in/'
  expect_caught "challenge by the run that wrote the items" check_options "$1/f"
  broken_copy "$1/g"
  printf '<!-- devkit:options-rule -->\n' >>"$1/g/agents/reviewer.md"
  expect_caught "reviewer that judges the options" check_options "$1/g"
}

test_catches_research_that_drifted() {
  broken_copy "$1"
  edit "$1/agents/researcher.md" 's/from memory/from what you know/'
  expect_caught "researcher that answers from memory" check_research "$1"
  broken_copy "$1/b"
  edit "$1/b/agents/planner.md" 's/^tools: .*/tools: Read, Grep, Glob, WebFetch, WebSearch/'
  expect_caught "planner on the web" check_agent_set "$1/b"
  broken_copy "$1/c"
  edit "$1/c/agents/researcher.md" 's/^tools: .*/tools: Read, Grep, Glob, WebSearch, WebFetch, Bash/'
  expect_caught "researcher with a shell" check_agent_set "$1/c"
  broken_copy "$1/d"
  edit "$1/d/$roadmap_skill" 's/in market mode/when it helps/'
  expect_caught "roadmap with no market research" check_research "$1/d"
  broken_copy "$1/e"
  edit "$1/e/$skill" 's/When "Outside facts" reads "none", skip this step/Always look something up/'
  expect_caught "feature flow that always does research" check_research "$1/e"
  broken_copy "$1/f"
  for f in "$production_doc" agents/production.md "$production_skill"; do
    edit "$1/f/$f" 's/Research alone never passes an item/Research passes an item/'
  done
  expect_caught "production items passed by research" check_research "$1/f"
  broken_copy "$1/h"
  # shellcheck disable=SC2016 # a literal dollar sign is meant
  edit "$1/h/$research_skill" 's/0\.05 USD/$0.05/'
  expect_caught "a price that reads as an argument" check_no_dollar_digits "$1/h"
  broken_copy "$1/g"
  edit "$1/g/$research_skill" '/^disable-model-invocation:/d'
  expect_caught "research skill the model can start" check_research "$1/g"
}

test_catches_a_switch_skill_the_model_can_start_or_widen() {
  broken_copy "$1"
  edit "$1/$switch_skill" '/^disable-model-invocation:/d'
  expect_caught "switch skill without disable-model-invocation" check_switch_skill "$1"
  broken_copy "$1/b"
  edit "$1/b/$switch_skill" 's/^allowed-tools: .*/allowed-tools: Bash/'
  expect_caught "switch skill with the whole shell" check_switch_skill "$1/b"
}

test_catches_a_broken_marketplace() {
  f=.claude-plugin/marketplace.json
  broken_copy "$1"
  edit "$1/$f" 's/^      "name": "devkit",/      "name": "dev-kit",/'
  expect_caught "marketplace entry named dev-kit" check_marketplace "$1"
  broken_copy "$1/b"
  edit "$1/b/$f" 's/^      "source": ".\/",/      "source": ".\/", "version": "0.1.0",/'
  expect_caught "marketplace entry with a version" check_marketplace "$1/b"
  broken_copy "$1/c"
  edit "$1/c/$f" '1d'
  expect_caught "marketplace file that is not JSON" check_marketplace "$1/c"
}

# break_workflow <dir> <file> <check>: each line on stdin, "<what>|<sed change>",
# must be caught by the check.
break_workflow() {
  i=0
  while IFS='|' read -r what change; do
    i=$((i + 1))
    broken_copy "$1/$i"
    edit "$1/$i/$2" "$change"
    if cmp -s "$1/$i/$2" "$kit_root/$2"; then oops "the edit changed nothing: $what"; fi
    expect_caught "$2 $what" "$3" "$1/$i"
  done
}

# The ways to break that both workflows share.
weaker_workflows() {
  cat <<'EOF'
that runs pull request code with more rights|s/^  pull_request:$/  pull_request_target:/
that runs the fast check|s/check\.sh$/check.sh --fast/
that goes on after a fail|s/^    runs-on: .*/&, continue-on-error: true/
that can write|s/contents: read/contents: write/
with one more permission|s/^  contents: read$/&, issues: write/
with permissions of its own in the job|s/^    runs-on: .*/    permissions: write-all/
that uses a secret|s/^name: .*/name: ${{ secrets.NAME }}/
that keeps the token in the checkout|s/persist-credentials: false/persist-credentials: true/
with an action pinned to a tag|s/@[0-9a-f]* # v/@v/
with an action from someone else|s/uses: actions\//uses: someone\//
with no time limit|/timeout-minutes/d
that lets older runs go on|s/cancel-in-progress: true/cancel-in-progress: false/
EOF
}

test_catches_a_workflow_that_is_weaker_or_can_do_more() {
  {
    weaker_workflows
    cat <<'EOF'
that runs on pushes to every branch|/^  push:$/,/branches/s/branches: .*/branches: ["**"]/
that never runs on a pull request|/^  pull_request:$/,/branches/d
that never runs on a push to main|/^  push:$/,/branches/d
EOF
  } >"$tmp_root/ways"
  break_workflow "$1" "$workflow" check_workflow <"$tmp_root/ways"
}

test_catches_a_ci_template_that_is_weaker_or_can_do_more() {
  {
    weaker_workflows
    cat <<'EOF'
that runs on pushes to every branch|s/ \[main\]$/ ["**"]/
that never runs on a pull request|/^  pull_request:$/,/branches/d
that never runs on a push|/^  push:$/,/branches/d
with a second list of branches|s/\*deploy_branches/[main]/
with no place for the tools|/FILL IN: the tools/d
that deploys after the gate|s/^      - run: .*/&; .\/deploy.sh/
that deploys in a step of its own|s/^        with:$/      - run: .\/deploy.sh/
that releases to an environment|s/^    runs-on: .*/    environment: production/
that lets a stage nobody filled in look green|s/exit 1/exit 0/
that looks for the wrong mark|s/'skip # FILL IN'/'skip # TODO'/
EOF
  } >"$tmp_root/ways"
  break_workflow "$1" "$ci_template" check_ci_template <"$tmp_root/ways"
}

# ---------------------------------------------------------------------------
# Runner
# ---------------------------------------------------------------------------

printf 'Testing the agents, the skills, the flow and trace formats and the doc templates\n\n'

passed=0
failed=0
n=0
for t in $(declare -F | awk '{print $3}' | grep '^test_'); do
  n=$((n + 1))
  dir="$tmp_root/$n"
  mkdir -p "$dir"
  if report=$(
    fail=0
    "$t" "$dir"
    [ "$fail" -eq 0 ]
  ); then
    passed=$((passed + 1))
    printf 'ok    %s\n' "$t"
  else
    failed=$((failed + 1))
    printf 'FAIL  %s\n%s\n' "$t" "$report"
  fi
done

printf '\n%d passed, %d failed\n' "$passed" "$failed"
[ "$failed" -eq 0 ]
