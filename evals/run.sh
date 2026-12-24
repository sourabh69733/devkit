#!/usr/bin/env bash
# evals/run.sh: runs a review agent on small known cases and scores it. It
# calls a model, so it costs money and is not part of the gate.
#
#   evals/run.sh              run every case in evals/reviewer/
#   evals/run.sh c-clean      run one case
#   evals/run.sh tune         run the cases with "half: tune"; or "held-out", or
#                             "first" for the cases with no half
#
# Each case is a folder with spec.md, change.diff and expected.md, and
# optionally before.diff (code that is already there, committed before the
# change). The script builds a tiny project from evals/reviewer/base/, adds
# the spec, applies the change without committing it, saves the review diff
# with skills/feature/review-diff.sh, and runs the agent headless with this
# folder loaded as a plugin. evals/score.py scores the answer and says what
# the fields in expected.md mean.
# The answers go to evals/out/<case>.<run>.md, and the CLI's own messages to
# evals/out/<case>.<run>.err. evals/out/ is not committed.
#
# Settings:
#   EVAL_RUNS        how often each case runs (default 1)
#   EVAL_JOBS        how many run at the same time (default 6)
#   EVAL_MODEL       default: the agent's own model, else your Claude Code default
#   EVAL_BUDGET_USD  the most one case may spend in one run (default 0.5)
#
# Exit code: 0 when every bug is caught at the right level and line, with no
# false blocker, and every last line is right. 1 when not. 2 on a set-up error.

kit_root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd) || exit 1
cases_dir="$kit_root/evals/reviewer"
out_dir="$kit_root/evals/out"
# shellcheck disable=SC1091 # checked on its own
. "$kit_root/scripts/hook-json.sh" || exit 1

for tool in claude python3; do
  command -v "$tool" >/dev/null 2>&1 || {
    printf '%s not found on PATH, nothing run\n' "$tool" >&2
    exit 1
  }
done

# in_group <case> <group>
in_group() {
  half=$(sed -n 's/^half: //p' "$cases_dir/$1/expected.md")
  case "$2" in
    all) true ;;
    first) [ -z "$half" ] ;;
    *) [ "$half" = "$2" ] ;;
  esac
}

cases=()
if [ $# -eq 0 ]; then set -- all; fi
for word in "$@"; do
  case "$word" in
    held-out) word="held out" ;;
    all | first | tune) ;;
    *)
      cases+=("$word")
      continue
      ;;
  esac
  for d in "$cases_dir"/*/; do
    n=$(basename "$d")
    if [ "$n" != base ] && in_group "$n" "$word"; then cases+=("$n"); fi
  done
done

tmp_root=$(mktemp -d "${TMPDIR:-/tmp}/devkit-evals.XXXXXX") || exit 1
trap 'rm -rf "$tmp_root"' EXIT
mkdir -p "$out_dir"

# Keep git independent of the user's own config.
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null
export GIT_AUTHOR_NAME=eval GIT_AUTHOR_EMAIL=eval@example.com
export GIT_COMMITTER_NAME=eval GIT_COMMITTER_EMAIL=eval@example.com

spec_rel=docs/specs/2026-12-12-eval.md

# build <case> <project folder>: prints the path of the review diff.
build() {
  # The project: base files and the spec committed, the change not.
  mkdir -p "$2/docs/specs" && cp -R "$cases_dir/base/." "$2/" || return 1
  # Stored under another name so it is never loaded as a rule file in devkit.
  mv "$2/CLAUDE.eval.md" "$2/CLAUDE.md" || return 1
  cp "$cases_dir/$1/spec.md" "$2/$spec_rel" || return 1
  # The review diff is saved by the skill's own script, as /devkit:feature
  # saves it: note the base, apply the change, then write the diff.
  review_diff="$kit_root/skills/feature/review-diff.sh"
  (
    cd "$2" || exit 1
    git init -q && git add -A && git commit -q -m base || exit 1
    if [ -f "$cases_dir/$1/before.diff" ]; then
      git apply "$cases_dir/$1/before.diff" && git add -A &&
        git commit -q -m before || exit 1
    fi
    base=$(bash "$review_diff" --start) || exit 1
    git apply "$cases_dir/$1/change.diff" || exit 1
    bash "$review_diff" "$base" | head -n 1
  )
}

# review <name> <diff>: runs the agent in the project of that name.
review() {
  set -- "$1" "$2" "$tmp_root/$1"
  model_args=()
  if [ -n "${EVAL_MODEL:-}" ]; then model_args=(--model "$EVAL_MODEL"); fi
  cd "$3" || return 1
  claude -p "Spec: $3/$spec_rel
Diff: $2" \
    --plugin-dir "$kit_root" \
    --setting-sources project \
    --strict-mcp-config \
    --agent devkit:reviewer \
    --permission-mode dontAsk \
    --no-session-persistence \
    --max-budget-usd "${EVAL_BUDGET_USD:-0.5}" \
    --output-format json \
    ${model_args[@]+"${model_args[@]}"} \
    </dev/null >"$tmp_root/$1.json" 2>"$out_dir/$1.err"
}

names=()
for c in "${cases[@]}"; do
  for f in spec.md change.diff expected.md; do
    [ -f "$cases_dir/$c/$f" ] || {
      printf '%s: missing %s\n' "$c" "$f" >&2
      exit 2
    }
  done
  for run in $(seq 1 "${EVAL_RUNS:-1}"); do
    diff_file=$(build "$c" "$tmp_root/$c.$run")
    [ -n "$diff_file" ] && [ -f "$diff_file" ] || {
      printf '%s: could not set up the project\n' "$c" >&2
      exit 2
    }
    printf '%s\n' "$diff_file" >"$tmp_root/$c.$run.diff"
    names+=("$c.$run")
  done
done

for name in "${names[@]}"; do
  while [ "$(jobs -rp | wc -l)" -ge "${EVAL_JOBS:-6}" ]; do sleep 0.2; done
  review "$name" "$(cat "$tmp_root/$name.diff")" &
done
wait

row='%-34s %-8s %-7s %-11s %-24s %-6s %-7s %s\n'
# shellcheck disable=SC2059 # the format is fixed above
printf "$row" case result caught level line false quotes cost
for name in "${names[@]}"; do
  answer=$(cat "$tmp_root/$name.json")
  json_get "$answer" result >"$out_dir/$name.md"
  cost=$(json_get "$answer" total_cost_usd)
  # No cost means that the model never ran, for example with no sign-in.
  case "$cost" in
    '' | 0)
      printf '%s: the model did not run: ' "$name" >&2
      cat "$out_dir/$name.md" "$out_dir/$name.err" >&2
      exit 2
      ;;
  esac
  score=$(python3 "$kit_root/evals/score.py" "$out_dir/$name.md" \
    "$cases_dir/${name%.*}/expected.md" "$tmp_root/$name")
  IFS=$'\t' read -r result caught level line false quotes <<<"$score"
  # shellcheck disable=SC2059 # the format is fixed above
  printf "$row" "$name" "$result" "$caught" "$level" "$line" "$false" "$quotes" "$cost"
  printf '%s\t%s\n' "$score" "$cost" >>"$tmp_root/scores"
  json_get "$answer" modelUsage | grep -oE '"claude[^"]*"' >>"$tmp_root/models"
done

printf '\nmodel: %s\n' "$(sort -u "$tmp_root/models" | tr -d '"' | tr '\n' ' ')"
awk -F '\t' '
  $2 != "-" { bugs++; if ($2 == "yes") caught++; if ($3 == "ok") level++; if ($4 == "ok") line++ }
  $2 == "-" { clean++; if ($1 != "ok") blocked++ }
  { false_ += $5; quotes += $6; cost += $7; if ($1 != "ok") wrong++ }
  END {
    printf "bugs caught %d of %d, right level %d, right line %d\n", caught, bugs, level, line
    printf "false blockers %d, clean changes blocked %d of %d\n", false_, blocked, clean
    printf "wrong last lines %d, wrong quotes %d, cost $%.2f\n", wrong, quotes, cost
    exit !(caught == bugs && level == bugs && line == bugs && !false_ && !wrong)
  }' "$tmp_root/scores"
