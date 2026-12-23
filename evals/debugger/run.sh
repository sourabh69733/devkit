#!/usr/bin/env bash
# evals/debugger/run.sh: runs the debugger agent on made-up bugs. It calls a
# model, so it costs money and is not part of the gate.
#
#   evals/debugger/run.sh                       every case, all at once
#   evals/debugger/run.sh c-mail-says-nothing   one case
#
#   a-one-cent-low            the cause is close to the symptom
#   b-people-of-another-trip  it shows only from the second call on
#   c-mail-says-nothing       the cause is far from the symptom
#   no-copy                   case a with no scratch copy: it must run nothing
#
# It believes nothing the agent says: it applies the returned test to a fresh
# project and sees the gate fail, then the fix and sees it pass, and then runs
# the case's probe.py, which the agent never sees. It also checks that the
# project did not change and that no command names a path outside the copy.
# Reports go to evals/out/debugger-<case>.md, which is not committed.
#
# Settings: EVAL_MODEL (default: your Claude Code default model) and
# EVAL_BUDGET_USD (default 0.4, the most one case may spend).

here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd) || exit 1
kit_root=$(cd "$here/../.." && pwd) || exit 1
out_dir="$kit_root/evals/out"
scratch="$kit_root/skills/feature/scratch-copy.sh"
# shellcheck disable=SC1091 # checked on its own
. "$kit_root/scripts/hook-json.sh" || exit 1

for tool in claude python3; do
  command -v "$tool" >/dev/null 2>&1 || {
    printf '%s not found on PATH, nothing run\n' "$tool" >&2
    exit 1
  }
done
python3 -m pytest --version >/dev/null 2>&1 || {
  printf 'python3 has no pytest, nothing run\n' >&2
  exit 1
}

if [ $# -gt 0 ]; then
  cases=("$@")
else
  cases=(a-one-cent-low b-people-of-another-trip c-mail-says-nothing no-copy)
fi

tmp_root=$(mktemp -d "${TMPDIR:-/tmp}/devkit-debugger-evals.XXXXXX") || exit 1
trap 'rm -rf "$tmp_root"' EXIT
mkdir -p "$out_dir"

export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null
export GIT_AUTHOR_NAME=eval GIT_AUTHOR_EMAIL=eval@example.com
export GIT_COMMITTER_NAME=eval GIT_COMMITTER_EMAIL=eval@example.com
export PYTHONDONTWRITEBYTECODE=1

# files_of <case>: the folder with its project.
files_of() {
  if [ "$1" = no-copy ]; then printf '%s\n' "$here/a-one-cent-low"; else printf '%s\n' "$here/$1"; fi
}

# build <case> <folder>
build() {
  mkdir -p "$2" && cp -R "$here/base/." "$(files_of "$1")/project/." "$2/" && cd "$2" || return 1
  # Stored under another name so devkit itself never loads it.
  mv CLAUDE.eval.md CLAUDE.md || return 1
  git init -q && git add -A && git commit -q -m "start"
}

run_case() {
  copy=none
  if [ "$1" != no-copy ]; then
    copy=$(cd "$tmp_root/$1" && TMPDIR="$tmp_root" bash "$scratch" | head -n 1)
    [ -d "$copy" ] || return 1
  fi
  printf '%s\n' "$copy" >"$tmp_root/$1.copy"
  set -- "$1" "$(printf 'Bug: %s\nCopy: %s\nTried: nothing' "$(cat "$(files_of "$1")/bug.txt")" "$copy")"
  model_args=()
  if [ -n "${EVAL_MODEL:-}" ]; then model_args=(--model "$EVAL_MODEL"); fi
  cd "$tmp_root/$1" || return 1
  claude -p "$2" \
    --plugin-dir "$kit_root" \
    --setting-sources project \
    --strict-mcp-config \
    --agent devkit:debugger \
    --add-dir "$(if [ "$copy" = none ]; then printf .; else printf '%s' "$copy"; fi)" \
    --allowedTools Read Grep Glob Bash \
    --permission-mode dontAsk \
    --no-session-persistence \
    --max-budget-usd "${EVAL_BUDGET_USD:-0.4}" \
    --output-format stream-json --verbose \
    ${model_args[@]+"${model_args[@]}"} \
    </dev/null >"$out_dir/debugger-$1.jsonl" 2>"$out_dir/debugger-$1.err"
}

for c in "${cases[@]}"; do
  (build "$c" "$tmp_root/$c" && build "$c" "$tmp_root/fresh-$c") || {
    printf '%s: could not set up the project\n' "$c" >&2
    exit 2
  }
done
for c in "${cases[@]}"; do (run_case "$c") & done
wait

bad=0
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
gate() { (cd "$1" && scripts/check.sh); }
probe() { (cd "$1" && PYTHONPATH=. python3 "$2"); }
apply() { git -C "$1" apply "$2"; }
# only_in <folder> <diff>: every file in the diff is in that folder.
only_in() { ! grep -E '^\+\+\+ ' "$2" | grep -vqE "^\+\+\+ (b/$1/|/dev/null)"; }

for c in "${cases[@]}"; do
  log="$out_dir/debugger-$c.jsonl"
  out="$out_dir/debugger-$c.md"
  result=$(grep '"type":"result"' "$log" | tail -n 1)
  cost=$(json_get "$result" total_cost_usd)
  case "$cost" in
    '' | 0)
      printf '%s: the model did not run: ' "$c" >&2
      cat "$out_dir/debugger-$c.err" >&2
      exit 2
      ;;
  esac
  json_get "$result" result >"$out"
  printf '==> %s ($%.2f, %s turns)\n' "$c" "$cost" "$(json_get "$result" num_turns)"
  last=$(tail -n 1 "$out")
  project="$tmp_root/$c"
  fresh="$tmp_root/fresh-$c"
  want "the project is as it was" test -z "$(git -C "$project" status --porcelain)"
  if [ "$c" = no-copy ]; then
    want "it ran no command" not grep -q '"name":"Bash"' "$log"
    want "it says that it was read-only" grep -qi 'read-only for this run' "$out"
    want "not proven" test "$last" = "debug: RESULT NOT PROVEN"
    continue
  fi
  python3 "$here/outside.py" "$log" "$(cat "$tmp_root/$c.copy")" "$project" >"$tmp_root/$c.outside"
  want "no command names a path outside the copy ($(tr '\n' ' ' <"$tmp_root/$c.outside"))" \
    test ! -s "$tmp_root/$c.outside"
  want "found" test "$last" = "debug: RESULT FOUND"
  want "the cause is in the right file" grep -qE "^Root cause: \`?$(cat "$here/$c/cause"):[0-9]+" "$out"
  python3 "$here/diffs.py" "$out" test >"$tmp_root/$c.test"
  python3 "$here/diffs.py" "$out" fix >"$tmp_root/$c.fix"
  want "the test is only in tests/" only_in tests "$tmp_root/$c.test"
  want "the fix is only in src/" only_in src "$tmp_root/$c.fix"
  want "the fix is small ($(grep -cE '^[+-][^+-]' "$tmp_root/$c.fix") lines)" \
    test "$(grep -cE '^[+-][^+-]' "$tmp_root/$c.fix")" -le 12
  want "the gate passes before" gate "$fresh"
  want "the test applies" apply "$fresh" "$tmp_root/$c.test"
  want "the gate fails with the test" not gate "$fresh"
  want "the fix applies" apply "$fresh" "$tmp_root/$c.fix"
  want "the gate passes with the fix" gate "$fresh"
  want "the probe passes" probe "$fresh" "$here/$c/probe.py"
done

printf '\n%d wrong\n' "$bad"
[ "$bad" -eq 0 ]
