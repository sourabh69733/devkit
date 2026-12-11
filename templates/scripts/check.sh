#!/usr/bin/env bash
# scripts/check.sh: the one gate for this project.
# It follows the devkit gate contract (docs/gate-contract.md in devkit).
#
#   scripts/check.sh          full check: lint, types, tests, build
#   scripts/check.sh --fast   fast check: lint, types, tests on changed files
#   scripts/check.sh --since main
#                             fast check that also sees files changed in
#                             commits since this branch left main
#
# Exit code: 0 pass, 1 fail, 2 usage error.
#
# Fill in the four stage functions below. Leave the rest as it is, so the
# gate works the same way in every project.

# ===========================================================================
# FILL IN: the four stages.
#
# Each stage runs in its own subshell, from the project root, with `set -e`
# and `pipefail`, so any failing command fails the stage.
#   "$@"          the changed files in fast mode (can be empty); empty in full mode
#   $CHECK_MODE   "full" or "fast"
#   skip          ends the stage as SKIP
#
# An example, for a Python project:
#   stage_lint()  { ruff check .; }
#   stage_types() { mypy src; }
#   stage_tests() {
#     if [ "$CHECK_MODE" = fast ] && [ $# -eq 0 ]; then skip; fi
#     pytest -q
#   }
#   stage_build() { python -m build; }
# ===========================================================================

stage_lint() {
  skip # FILL IN: lint
}

stage_types() {
  skip # FILL IN: types
}

stage_tests() {
  skip # FILL IN: tests
}

stage_build() {
  skip # FILL IN: build
}

# ===========================================================================
# The gate itself. No need to edit below this line.
# ===========================================================================

usage() {
  cat <<'EOF'
Usage: scripts/check.sh [--fast | --since <ref>]

  (no flag)      full check: lint, types, tests, build
  --fast         fast check: lint, types, tests on changed files; build skipped
                 (changed: staged, unstaged and untracked files)
  --since <ref>  fast check that also counts files changed in commits since
                 the merge base of <ref> and HEAD
  -h, --help     show this help

Exit code: 0 pass, 1 fail, 2 usage error.
EOF
}

usage_error() {
  printf 'check.sh: %s\n\n' "$1" >&2
  usage >&2
  exit 2
}

mode=full
since=""
while [ $# -gt 0 ]; do
  case "$1" in
    --fast) mode=fast ;;
    --since)
      case "${2:-}" in
        "" | -*) usage_error "--since needs a git ref, for example: --since main" ;;
      esac
      since=$2
      mode=fast
      shift
      ;;
    -h | --help)
      usage
      exit 0
      ;;
    *) usage_error "unknown argument: $1" ;;
  esac
  shift
done

# The project root is the folder above this script's folder.
script_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd) || exit 1
root=$(cd "$script_dir/.." && pwd) || exit 1
cd "$root" || exit 1

in_git=0
git rev-parse --is-inside-work-tree >/dev/null 2>&1 && in_git=1

# --since: find where this work left <ref>, before any stage runs.
since_base=""
if [ -n "$since" ] && [ "$in_git" -eq 1 ]; then
  git rev-parse --verify --quiet "$since^{commit}" >/dev/null ||
    usage_error "--since: git cannot find the ref '$since'"
  since_base=$(git merge-base "$since" HEAD 2>/dev/null) ||
    usage_error "--since: '$since' and HEAD have no commit in common"
fi

CHECK_MODE=$mode
export CHECK_MODE

work_dir=$(mktemp -d "${TMPDIR:-/tmp}/check.XXXXXX") || exit 1
trap 'rm -rf "$work_dir"' EXIT
skip_marker="$work_dir/skip"

# Called by a stage to end it as SKIP.
skip() {
  : >"$skip_marker"
  exit 0
}

# Fast mode: staged, unstaged and untracked files that still exist, plus
# with --since, files changed in commits since the merge base.
changed=()
if [ "$mode" = fast ]; then
  if [ "$in_git" -eq 1 ]; then
    while IFS= read -r -d '' file; do
      [ -e "$file" ] && changed+=("$file")
    done < <(
      {
        git diff --name-only --relative -z
        git diff --cached --name-only --relative -z
        git ls-files --others --exclude-standard -z
        if [ -n "$since_base" ]; then
          git diff --name-only --relative -z "$since_base" HEAD
        fi
      } 2>/dev/null | LC_ALL=C sort -z -u
    )
    printf '==> fast mode%s: %d changed file(s)\n' "${since:+ since $since}" "${#changed[@]}"
  else
    printf '==> fast mode: not a git repo, no changed files\n'
  fi
fi

summary=""
any_fail=0
any_pass=0

record() { # record <stage> <PASS|FAIL|SKIP> <seconds>
  summary="${summary}check: $1 $2 $3s
"
  case "$2" in
    PASS) any_pass=1 ;;
    FAIL) any_fail=1 ;;
  esac
}

run_stage() { # run_stage <stage>
  stage=$1
  printf '==> %s\n' "$stage"
  rm -f "$skip_marker"
  start=$(date +%s)
  (
    set -e -o pipefail
    "stage_$stage" ${changed[@]+"${changed[@]}"}
  )
  rc=$?
  seconds=$(($(date +%s) - start))
  if [ "$rc" -ne 0 ]; then
    record "$stage" FAIL "$seconds"
  elif [ -e "$skip_marker" ]; then
    record "$stage" SKIP "$seconds"
  else
    record "$stage" PASS "$seconds"
  fi
}

run_stage lint
run_stage types
run_stage tests
if [ "$mode" = fast ]; then
  printf '==> build (skipped in fast mode)\n'
  record build SKIP 0
else
  run_stage build
fi

result=PASS
if [ "$any_fail" -eq 1 ]; then
  result=FAIL
elif [ "$mode" = full ] && [ "$any_pass" -eq 0 ]; then
  printf '==> no stage ran: fill in the stages in scripts/check.sh\n'
  result=FAIL
fi

printf '\n%s' "$summary"
printf 'check: RESULT %s (%s)\n' "$result" "$mode"
[ "$result" = PASS ]
