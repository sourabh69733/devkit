#!/usr/bin/env bash
# evals/critic/run.sh: runs the critic agent on the made-up apps in this
# folder. It calls a model, so it costs money and is not part of the gate.
#
#   evals/critic/run.sh              every case
#   evals/critic/run.sh c-tasks      one case
#
# Each app is served on this machine, and the critic gets the who, the pain and
# the number of its need.txt and the address, nothing else. The answers go to
# evals/out/critic-<model>-<case>-<run>.txt, and each step to the .jsonl next to
# it. Neither is committed. score.py says how often the verdicts agree with the
# labels and with each other.
#
# Settings: EVAL_MODEL (default: sonnet), EVAL_RUNS (default 1), EVAL_FIRST
# (the number of the first run, default 1), EVAL_CAP (USD for one run,
# default 0.30).

here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd) || exit 1
kit_root=$(cd "$here/../.." && pwd) || exit 1
out_dir="$kit_root/evals/out"
model=${EVAL_MODEL:-sonnet}
first=${EVAL_FIRST:-1}
last=$((first + ${EVAL_RUNS:-1} - 1))

for tool in claude python3; do
  command -v "$tool" >/dev/null 2>&1 || {
    printf '%s not found on PATH, nothing run\n' "$tool" >&2
    exit 1
  }
done

if [ $# -gt 0 ]; then
  cases=("$@")
else
  cases=()
  for d in "$here"/*/; do cases+=("$(basename "$d")"); done
fi
for c in "${cases[@]}"; do
  [ -f "$here/$c/index.html" ] || {
    printf 'no case %s\n' "$c" >&2
    exit 2
  }
done

tmp_root=$(mktemp -d "${TMPDIR:-/tmp}/devkit-critic-evals.XXXXXX") || exit 1
servers=()
stop() {
  for pid in "${servers[@]}"; do
    kill "$pid" 2>/dev/null
    wait "$pid" 2>/dev/null
  done
  rm -rf "${tmp_root:?}"
}
trap stop EXIT
mkdir -p "$out_dir" "$tmp_root/empty"

# ask <case> <run>: one critic on one app, in an empty folder.
ask() {
  to="$out_dir/critic-$model-$1-$2"
  prompt=$(
    grep -E '^(Who|Pain|Target number): ' "$here/$1/need.txt"
    printf 'Address: http://localhost:%s/\nWay in: none\nMarket: none\n' "$(cat "$tmp_root/$1.port")"
  )
  cd "$tmp_root/empty" || return 1
  claude -p "$prompt" \
    --agent devkit:critic \
    --plugin-dir "$kit_root" \
    --setting-sources project \
    --permission-mode dontAsk \
    --allowedTools 'mcp__plugin_devkit_browser__*' \
    --no-session-persistence \
    --model "$model" \
    --max-budget-usd "${EVAL_CAP:-0.30}" \
    --output-format stream-json --verbose </dev/null >"$to.jsonl" 2>"$to.err"
}

for c in "${cases[@]}"; do
  python3 -I "$here/serve.py" "$c" >"$tmp_root/$c.port" &
  servers+=($!)
done
for c in "${cases[@]}"; do
  for _ in 1 2 3 4 5 6 7 8 9 10; do
    [ -s "$tmp_root/$c.port" ] && break
    sleep 0.2
  done
done

# Four at a time: each one has a browser.
asked=()
for ((r = first; r <= last; r++)); do
  for c in "${cases[@]}"; do
    ask "$c" "$r" &
    asked+=($!)
    if [ "${#asked[@]}" -eq 4 ]; then
      wait "${asked[@]}"
      asked=()
    fi
  done
done
[ "${#asked[@]}" -eq 0 ] || wait "${asked[@]}"

python3 -I "$here/score.py" "$out_dir" "$model" "$first" "$last" "${cases[@]}"
