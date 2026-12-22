#!/usr/bin/env bash
# evals/production/run.sh: runs the production agent in check mode on small
# made-up projects. It calls a model, so it costs money and is not part of
# the gate.
#
#   evals/production/run.sh                   run every case, all at once
#   evals/production/run.sh c-unsigned-build  run one case
#
# Each case is a folder with expected.md and, unless it is the base project as
# it is, a change.diff that breaks one thing in it. expected.md names the items
# that must be open ("open:") and those that may be ("also:"). Any other open
# item is a false alarm and fails the case.
# The answers go to evals/out/production-<case>.md, which is not committed.
#
# Settings: EVAL_BUDGET_USD (default 0.35, the most one case may spend) and
# EVAL_MODEL (default: your Claude Code default model).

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

if [ $# -gt 0 ]; then
  cases=("$@")
else
  cases=()
  for d in "$here"/*/; do
    n=$(basename "$d")
    [ "$n" = base ] || cases+=("$n")
  done
fi

tmp_root=$(mktemp -d "${TMPDIR:-/tmp}/devkit-production-evals.XXXXXX") || exit 1
trap 'rm -rf "$tmp_root"' EXIT
mkdir -p "$out_dir"

# Keep git independent of the user's own config.
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null
export GIT_AUTHOR_NAME=eval GIT_AUTHOR_EMAIL=eval@example.com
export GIT_COMMITTER_NAME=eval GIT_COMMITTER_EMAIL=eval@example.com

# build <case>: makes the case's project in $tmp_root/<case>.
build() {
  [ -f "$here/$1/expected.md" ] || return 1
  cp -R "$here/base" "$tmp_root/$1" && cd "$tmp_root/$1" || return 1
  # Stored under other names so devkit itself never uses them.
  mv CLAUDE.eval.md CLAUDE.md && mv gitignore.eval .gitignore || return 1
  git init -q || return 1
  if [ -f "$here/$1/change.diff" ]; then
    git apply "$here/$1/change.diff" || return 1
  fi
  git add -A && git commit -q -m "start"
}

# ask <case>: runs the agent there. Headless, and it may only read.
ask() {
  cd "$tmp_root/$1" || return 1
  model_args=()
  [ -n "${EVAL_MODEL:-}" ] && model_args=(--model "$EVAL_MODEL")
  claude -p \
    --plugin-dir "$kit_root" \
    --agent devkit:production \
    --tools Read,Grep,Glob \
    --permission-mode dontAsk \
    --no-session-persistence \
    --max-budget-usd "${EVAL_BUDGET_USD:-0.35}" \
    --output-format json \
    ${model_args[@]+"${model_args[@]}"} \
    "Mode: check
Today: $(date +%Y-%m-%d)
Project: $tmp_root/$1" </dev/null >"$tmp_root/$1.json" 2>"$out_dir/production-$1.err"
}

# ids <name> <file>: the ids on expected.md's "<name>:" line, one per line.
ids() {
  sed -n "s/^$1: *//p" "$2" | tr ' ' '\n' | grep '^P'
}

for c in "${cases[@]}"; do
  (build "$c") || {
    printf '%s: could not set up the project\n' "$c" >&2
    exit 2
  }
done
for c in "${cases[@]}"; do ask "$c" & done
wait

ok=0
bad=0
for c in "${cases[@]}"; do
  out="$out_dir/production-$c.md"
  answer=$(cat "$tmp_root/$c.json")
  json_get "$answer" result >"$out"
  cost=$(json_get "$answer" total_cost_usd)
  expected="$here/$c/expected.md"
  problems=""

  all=$(sed -n 's/^\(P[0-9]*\) .*/\1/p' "$out" | tr '\n' ' ')
  want_all=$(sed -n 's/^  \(P[0-9]*\) .*/\1/p' "$kit_root/docs/production.md" | tr '\n' ' ')
  [ "$all" = "$want_all" ] || problems="$problems not every item once and in order;"

  grep -E '^P[0-9]+ [^:]*: (missing|owner to confirm):' "$out" | sed 's/ .*//' >"$tmp_root/open"
  ids open "$expected" >"$tmp_root/want"
  ids also "$expected" | cat - "$tmp_root/want" >"$tmp_root/allowed"
  while IFS= read -r id; do
    grep -qx "$id" "$tmp_root/open" || problems="$problems passed $id;"
  done <"$tmp_root/want"
  while IFS= read -r id; do
    grep -qx "$id" "$tmp_root/allowed" || problems="$problems false alarm on $id;"
  done <"$tmp_root/open"

  n=$(grep -c '' "$tmp_root/open")
  want_last="production: RESULT BLOCKED ($n missing)"
  [ "$n" -gt 0 ] || want_last="production: RESULT READY"
  last=$(tail -n 1 "$out")
  [ "$last" = "$want_last" ] || problems="$problems last line does not match its $n open items;"

  if [ -z "$problems" ]; then
    verdict=ok
    ok=$((ok + 1))
  else
    verdict=${problems# }
    bad=$((bad + 1))
  fi
  printf '==> %s\n    last line: %s\n    open:      %s\n    verdict:   %s\n    cost:      $%s\n' \
    "$c" "$last" "$(tr '\n' ' ' <"$tmp_root/open")" "$verdict" "${cost:-unknown}"
done

printf '\n%d as expected, %d not\n' "$ok" "$bad"
[ "$bad" -eq 0 ]
