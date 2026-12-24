#!/usr/bin/env bash
# evals/options/run.sh: runs the options, the spec or the challenge on the
# made-up project in this folder. It calls a model, so it costs money and is
# not part of the gate.
#
#   evals/options/run.sh options a-almost-there b-bolder-way
#   evals/options/run.sh spec b-bolder-way      the planner's spec for the ask
#   evals/options/run.sh challenge e-roadmap    the architect's challenge
#
# The agent gets what the skills give it, in a copy of base/. The answers go to
# evals/out/options-<name>-<job>-<case>-<run>.txt, which is not committed.
# score.py checks their shape and adds up the cost. Whether an option is any
# good is for a person to read.
#
# Settings: EVAL_KIT (the kit to load, default this one: point it at an older
# copy to compare), EVAL_NAME (names the answers, default now), EVAL_MODEL
# (default opus), EVAL_RUNS (default 1), EVAL_CAP (USD for one run, default 0.40).

here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd) || exit 1
out_dir="$here/../out"
kit=${EVAL_KIT:-$here/../..}
name=${EVAL_NAME:-now}
job=${1:-}
case "$job" in
  options | spec) agent=planner ;;
  challenge) agent=architect ;;
  *)
    printf 'usage: evals/options/run.sh options|spec|challenge <case>...\n' >&2
    exit 2
    ;;
esac
shift
for c in "$@"; do
  [ -f "$here/cases/$c.txt" ] || {
    printf 'no case %s\n' "$c" >&2
    exit 2
  }
done
command -v claude >/dev/null 2>&1 || {
  printf 'claude not found on PATH, nothing run\n' >&2
  exit 1
}

tmp_root=$(mktemp -d "${TMPDIR:-/tmp}/devkit-options-evals.XXXXXX") || exit 1
trap 'rm -rf "${tmp_root:?}"' EXIT
mkdir -p "$out_dir"
"$here/setup.sh" "$tmp_root/toolshed" >/dev/null || exit 1

# prompt <case>: what the skill gives the agent for this job.
prompt() {
  text=$(cat "$here/cases/$1.txt")
  today=$(date +%Y-%m-%d)
  case "$job" in
    options) printf 'Mode: options\nAsk: %s\nLane: normal\nToday: %s\n' "$text" "$today" ;;
    spec) printf 'Ask: %s\nLane: normal\nToday: %s\n' "$text" "$today" ;;
    challenge) printf 'Job: challenge\nToday: %s\nItems:\n\n%s\n' "$today" "$text" ;;
  esac
}

# ask <case> <run>: one answer of the agent. It only reads, so all share a copy.
ask() {
  to="$out_dir/options-$name-$job-$1-$2"
  said=$(prompt "$1")
  cd "$tmp_root/toolshed" || return 1
  claude -p "$said" \
    --agent "devkit:$agent" \
    --plugin-dir "$kit" \
    --setting-sources project \
    --strict-mcp-config \
    --permission-mode dontAsk \
    --no-session-persistence \
    --model "${EVAL_MODEL:-opus}" \
    --max-budget-usd "${EVAL_CAP:-0.40}" \
    --output-format json </dev/null >"$to.json" 2>"$to.err"
}

files=()
for ((r = 1; r <= ${EVAL_RUNS:-1}; r++)); do
  for c in "$@"; do
    ask "$c" "$r" &
    files+=("$out_dir/options-$name-$job-$c-$r.json")
  done
done
wait
python3 -I "$here/score.py" "$job" "${files[@]}"
