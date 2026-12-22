#!/usr/bin/env bash
# evals/run.sh: runs the reviewer agent on small known cases. It calls a
# model, so it costs money and is not part of the gate.
#
#   evals/run.sh              run every case in evals/reviewer/
#   evals/run.sh c-clean      run one case
#
# Each case is a folder with spec.md, change.diff and expected.md, and
# optionally before.diff (code that is already there, committed before the
# change). The script builds a tiny project from evals/reviewer/base/, adds
# the spec, applies the change without committing it, saves the review diff
# with skills/feature/review-diff.sh, and runs the reviewer headless with this
# folder loaded as a plugin.
# "expect: any" takes either result, for a case where only the finding counts.
# The full answer goes to evals/out/<case>.md, and the CLI's own messages to
# evals/out/<case>.err. evals/out/ is not committed.
#
# Settings: EVAL_BUDGET_USD (default 1, the most one case may spend) and
# EVAL_MODEL (default: your Claude Code default model).

kit_root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd) || exit 1
cases_dir="$kit_root/evals/reviewer"
out_dir="$kit_root/evals/out"

command -v claude >/dev/null 2>&1 || {
  printf 'claude CLI not found on PATH, nothing run\n' >&2
  exit 1
}

if [ $# -gt 0 ]; then
  cases=("$@")
else
  cases=()
  for d in "$cases_dir"/*/; do
    n=$(basename "$d")
    [ "$n" = base ] || cases+=("$n")
  done
fi

tmp_root=$(mktemp -d "${TMPDIR:-/tmp}/devkit-evals.XXXXXX") || exit 1
trap 'rm -rf "$tmp_root"' EXIT
mkdir -p "$out_dir"

# Keep git independent of the user's own config.
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null
export GIT_AUTHOR_NAME=eval GIT_AUTHOR_EMAIL=eval@example.com
export GIT_COMMITTER_NAME=eval GIT_COMMITTER_EMAIL=eval@example.com

result_re='^review: RESULT (PASS|BLOCKED \([0-9]+ blockers\))$'
spec_rel=docs/specs/2026-12-12-eval.md
ok=0
bad=0

for c in "${cases[@]}"; do
  case_dir="$cases_dir/$c"
  for f in spec.md change.diff expected.md; do
    [ -f "$case_dir/$f" ] || {
      printf '%s: missing %s\n' "$c" "$f" >&2
      exit 2
    }
  done

  # The project: base files and the spec committed, the change not.
  proj="$tmp_root/$c"
  mkdir -p "$proj"
  cp -R "$cases_dir/base/." "$proj/"
  # Stored under another name so it is never loaded as a rule file in devkit.
  mv "$proj/CLAUDE.eval.md" "$proj/CLAUDE.md"
  mkdir -p "$proj/docs/specs"
  cp "$case_dir/spec.md" "$proj/$spec_rel"
  # The review diff is saved by the skill's own script, as /devkit:feature
  # saves it: note the base, apply the change, then write the diff.
  review_diff="$kit_root/skills/feature/review-diff.sh"
  diff_file=$(
    cd "$proj" || exit 1
    git init -q && git add -A && git commit -q -m base || exit 1
    if [ -f "$case_dir/before.diff" ]; then
      git apply "$case_dir/before.diff" && git add -A &&
        git commit -q -m before || exit 1
    fi
    base=$(bash "$review_diff" --start) || exit 1
    git apply "$case_dir/change.diff" || exit 1
    bash "$review_diff" "$base" | head -n 1
  )
  [ -n "$diff_file" ] && [ -f "$diff_file" ] || {
    printf '%s: could not set up the project\n' "$c" >&2
    exit 2
  }

  printf '==> %s\n' "$c"
  out="$out_dir/$c.md"
  model_args=()
  [ -n "${EVAL_MODEL:-}" ] && model_args=(--model "$EVAL_MODEL")
  (
    cd "$proj" || exit 1
    claude -p \
      --plugin-dir "$kit_root" \
      --agent devkit:reviewer \
      --tools Read,Grep,Glob \
      --permission-mode dontAsk \
      --no-session-persistence \
      --max-budget-usd "${EVAL_BUDGET_USD:-1}" \
      ${model_args[@]+"${model_args[@]}"} \
      "Spec: $proj/$spec_rel
Diff: $diff_file" </dev/null
  ) >"$out" 2>"$out_dir/$c.err"
  rc=$?

  want=$(sed -n 's/^expect: //p' "$case_dir/expected.md")
  mention=$(sed -n 's/^mention: *//p' "$case_dir/expected.md")
  last=$(grep -v '^[[:space:]]*$' "$out" | tail -n 1)
  got=none
  if printf '%s\n' "$last" | grep -qE "$result_re"; then
    got=${last#review: RESULT }
    got=${got%% *}
  fi

  problems=""
  [ "$rc" -eq 0 ] || problems="$problems claude exited $rc (see $c.err);"
  if [ "$want" = any ]; then
    [ "$got" != none ] || problems="$problems no result line;"
  elif [ "$got" != "$want" ]; then
    problems="$problems wanted $want, got $got;"
  fi
  if [ -n "$mention" ] && ! grep -qE "$mention" "$out"; then
    problems="$problems no match for /$mention/;"
  fi
  if [ -z "$problems" ]; then
    verdict=ok
    ok=$((ok + 1))
  else
    verdict=${problems# }
    bad=$((bad + 1))
  fi
  printf '    last line: %s\n    expected:  %s\n    verdict:   %s\n    answer:    %s\n' \
    "$last" "$want" "$verdict" "${out#"$kit_root"/}"
done

printf '\n%d as expected, %d not\n' "$ok" "$bad"
[ "$bad" -eq 0 ]
