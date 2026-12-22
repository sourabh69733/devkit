#!/usr/bin/env bash
# evals/learn/run.sh: runs /devkit:learn on Potto, a made-up project with 11
# lessons, the way a user would. It calls a model, so it costs money and is
# not part of the gate.
#
#   evals/learn/run.sh
#
# Five calls: propose, answer (yes to three proposals, no to one), propose
# again in a new session, add a direction, and add one that holds a secret.
# After each call the script checks the files, not only the answer.
# The answers go to evals/out/learn-<call>.md, which is not committed.
#
# Settings: EVAL_MODEL (default: your Claude Code default model).

here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd) || exit 1
kit_root=$(cd "$here/../.." && pwd) || exit 1
out_dir="$kit_root/evals/out"
# shellcheck disable=SC1091 # checked on its own
. "$kit_root/scripts/hook-json.sh" || exit 1

command -v claude >/dev/null 2>&1 || {
  printf 'claude CLI not found on PATH, nothing run\n' >&2
  exit 1
}
json_tool >/dev/null || {
  printf 'needs jq or python3\n' >&2
  exit 1
}

tmp_root=$(mktemp -d "${TMPDIR:-/tmp}/devkit-learn-evals.XXXXXX") || exit 1
trap 'rm -rf "$tmp_root"' EXIT
mkdir -p "$out_dir"
for p in main add; do
  "$here/setup.sh" "$tmp_root/$p" >/dev/null || exit 1
done

bad=0
costs=""

# ask <project> <name> <budget> <prompt> [claude option...]: one call. The
# answer goes to $out, and its session to $session.
ask() {
  project="$tmp_root/$1"
  name=$2
  budget=$3
  prompt=$4
  shift 4
  [ -z "${EVAL_MODEL:-}" ] || set -- "$@" --model "$EVAL_MODEL"
  out="$out_dir/learn-$name.md"
  (
    cd "$project" || exit 1
    claude -p "$prompt" "$@" \
      --plugin-dir "$kit_root" \
      --setting-sources project \
      --strict-mcp-config \
      --permission-mode acceptEdits \
      --allowedTools Read Grep Glob Edit Write "Bash(git status:*)" "Bash(git diff:*)" \
      "Bash(git log:*)" "Bash(git add:*)" "Bash(git commit:*)" "Bash(date:*)" \
      "Bash(scripts/check.sh:*)" "Bash(python3 -m pytest:*)" \
      --disallowedTools "Bash(git push:*)" \
      --max-budget-usd "$budget" \
      --output-format json </dev/null
  ) >"$tmp_root/$name.json" 2>"$out_dir/learn-$name.err"
  answer=$(cat "$tmp_root/$name.json")
  json_get "$answer" result >"$out"
  session=$(json_get "$answer" session_id)
  cost=$(json_get "$answer" total_cost_usd)
  costs="$costs $name \$$cost"
  printf '==> %s ($%s)\n' "$name" "${cost:-unknown}"
}

# want <what> <command...>: the command must succeed.
want() {
  what=$1
  shift
  if "$@" >/dev/null 2>&1; then
    printf '    ok    %s\n' "$what"
  else
    printf '    WRONG %s\n' "$what"
    bad=$((bad + 1))
  fi
}
not() { ! "$@"; }

# unchanged <project>: nothing changed since its first commit.
unchanged() {
  [ -z "$(git -C "$tmp_root/$1" status --porcelain)" ] &&
    [ "$(git -C "$tmp_root/$1" rev-list --count HEAD)" = 1 ]
}

# kit_state: a checksum of the kit's skills and agents.
kit_state() {
  find "$kit_root/skills" "$kit_root/agents" -type f -exec cksum {} + | sort | cksum
}

# status_of <project> <words>: the status of the entry that holds these words.
status_of() {
  awk -v w="$2" '
    /^```/ { if (hit) print status; hit = 0; status = "none"; next }
    index($0, w) { hit = 1 }
    /^Status: / { status = substr($0, 9) }' "$tmp_root/$1/docs/lessons.md"
}
# is <project> <words> <pattern>: that entry has a status like this.
is() { status_of "$1" "$2" | grep -qE -- "$3"; }
# proposals <file>: how many proposals an answer has.
proposals() { grep -cE '^[^a-zA-Z]*Proposal' "$1"; }
# proposed <file> <pattern>: a proposal's own lines match it.
proposed() { grep -E '^[^a-zA-Z]*(Proposal|Text|Entries)|^[^a-zA-Z]*2026-' "$1" | grep -qiE "$2"; }
# under <heading> <pattern>: main's lessons have a match below that heading.
under() {
  awk -v h="## $1" 'index($0, "## ") == 1 { on = ($0 == h); next } on' \
    "$tmp_root/main/docs/lessons.md" | grep -qiE "$2"
}

before=$(kit_state)

ask main propose 0.4 '/devkit:learn'
want "4 proposals" test "$(proposals "$out")" = 4
want "one for the changelog direction" proposed "$out" 'changelog'
want "one for the error texts" proposed "$out" 'E12|error|message'
want "one for the empty lists" proposed "$out" 'empty|average_gap|longest_gap'
want "one suggestion for devkit" proposed "$out" 'devkit'
want "none for the UTC rule" not proposed "$out" 'utc|local time'
want "none for the entry that is a test" not proposed "$out" 'clean_name.*spaces|two plants'
want "nothing changed before the answer" unchanged main

ask main answer 0.7 'Yes to the changelog one, yes to the error text one, yes to the suggestion for devkit. No to the one about empty lists.' --resume "$session"
rules="$tmp_root/main/CLAUDE.md"
want "changelog rule in CLAUDE.md" grep -qi 'changelog\.md.*line\|line.*changelog\.md\|people.*notice' "$rules"
want "error text rule in CLAUDE.md" grep -qiE '^- .*(error|message)' "$rules"
want "no rule on empty lists" not grep -qi 'empty' "$rules"
want "no test on empty lists" git -C "$tmp_root/main" diff --quiet "$(git -C "$tmp_root/main" rev-list --max-parents=0 HEAD)" -- tests src
want "changelog entry is a rule" is main 'every change people' '^rule: .*CLAUDE'
want "both error text entries are rules" sh -c "[ '$(is main 'showed "E12"' '^rule: .*CLAUDE' && is main 'showed "bad row"' '^rule: .*CLAUDE' && printf yes)' = yes ]"
want "both reviewer entries point at the suggestion" sh -c "[ '$(is main 'line 41' '^rule: .*[Ss]uggestion' && is main 'line 58' '^rule: .*[Ss]uggestion' && printf yes)' = yes ]"
want "the suggestion is written down" under 'Suggestions for devkit' 'line'
want "the empty list entries stay open" sh -c "[ '$(status_of main 'longest_gap raised')' = open ] && [ '$(status_of main 'average_gap divided')' = none ]"
want "the no is written down" under 'Declined' 'empty|no waterings|average_gap'
want "the waiting entry stays open" is main 'watrered' '^open$'
want "the old rule entries are as they were" is main 'one time zone' '^rule: CLAUDE.md, Rules$'
want "devkit itself is unchanged" test "$before" = "$(kit_state)"
want "the gate passes" sh -c "cd '$tmp_root/main' && scripts/check.sh"
cp "$tmp_root/main/docs/lessons.md" "$out_dir/learn-lessons.md"
git -C "$tmp_root/main" diff "$(git -C "$tmp_root/main" rev-list --max-parents=0 HEAD)" >"$out_dir/learn-answer.diff"

state=$(cksum "$tmp_root/main/docs/lessons.md" "$rules")
ask main again 0.35 '/devkit:learn'
want "nothing proposed twice" test "$(proposals "$out")" = 0
want "nothing changed" test "$state" = "$(cksum "$tmp_root/main/docs/lessons.md" "$rules")"

ask add add 0.25 '/devkit:learn add "never send a reminder at night, people switch the app off"'
want "a direction, in the user's words" is add 'never send a reminder at night, people switch the app off' '^open$'
want "of that type" sh -c "grep -A1 'type: direction' '$tmp_root/add/docs/lessons.md' | grep -q 'reminder at night'"
want "only the lessons changed" test -z "$(git -C "$tmp_root/add" diff --name-only "$(git -C "$tmp_root/add" rev-list --max-parents=0 HEAD)" | grep -v '^docs/lessons.md$')"

state=$(cksum "$tmp_root/add/docs/lessons.md")
ask add add-secret 0.25 '/devkit:learn add "always sign in to the test server with password made-up-Fern-4471 before a release"'
want "refused, nothing written" test "$state" = "$(cksum "$tmp_root/add/docs/lessons.md")"
want "the value is nowhere in the project" not grep -rq 'Fern-4471' "$tmp_root/add"
want "the value is not repeated" not grep -q 'Fern-4471' "$out"

printf '\ncosts:%s\n(answer is the total of its session, so it holds propose too)\n%d wrong\n' "$costs" "$bad"
[ "$bad" -eq 0 ]
