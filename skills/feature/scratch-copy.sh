#!/usr/bin/env bash
# scratch-copy.sh: a copy of the project for an agent that has to run code, so
# it never runs or writes in the project itself. Run from inside the project.
#
#   scratch-copy.sh
#       Makes the copy in a new temp folder and prints its full path on the
#       first line. It holds the project as it is now, with uncommitted and
#       new files, as one commit on top of the history, so "git diff" in the
#       copy shows only what the agent did. It has no remote. Ignored files
#       stay out, but for the folders of installed packages (node_modules,
#       .venv, venv). A new file that looks like a secret stays out too, with
#       a line "not copied: <path>".
#
#   scratch-copy.sh --check <copy>
#       Says whether the project's files changed since the copy was made:
#       "unchanged", or "changed" and exit 1. It cannot tell who changed them,
#       and does not see ignored files.
#
#   scratch-copy.sh --remove <copy>
#       Deletes the temp folder, and only one that this script made.
#
# The copy sits outside the project on purpose: Claude Code refuses an agent's
# shell that writes under .git, also when the shell is allowed.
#
# Exit code: 0 done, 1 changed or could not write, 2 usage error.

usage() {
  printf 'usage: scratch-copy.sh | scratch-copy.sh --check <copy> | scratch-copy.sh --remove <copy>\n' >&2
  exit 2
}

fail() {
  printf 'scratch-copy.sh: %s\n' "$1" >&2
  exit 1
}

# state <project>: one hash of the commit, the changes and the new files.
state() {
  (
    cd "$1" || exit 1
    git rev-parse HEAD
    git diff --binary HEAD
    git ls-files --others --exclude-standard -z | while IFS= read -r -d '' f; do
      printf '%s %s\n' "$(git hash-object -- "$f" 2>/dev/null)" "$f"
    done
  ) | git hash-object --stdin
}

# home_of <copy>: the temp folder of a copy that this script made.
home_of() {
  home=$(dirname "$1")
  case "$(basename "$home")" in devkit-scratch.?*) ;; *) return 1 ;; esac
  [ -f "$home/project" ] && [ -f "$home/state" ] && [ -d "$1" ] && printf '%s\n' "$home"
}

case "${1:-}" in
  --check)
    [ $# -eq 2 ] || usage
    home=$(home_of "$2") || fail "not a copy made by this script: $2"
    if [ "$(state "$(cat "$home/project")")" = "$(cat "$home/state")" ]; then
      printf 'unchanged\n'
      exit 0
    fi
    printf 'changed\n'
    exit 1
    ;;
  --remove)
    [ $# -eq 2 ] || usage
    home=$(home_of "$2") || fail "not a copy made by this script: $2"
    # The name is spelled out, so this can only ever delete such a folder.
    parent=$(dirname "$home")
    id=${home##*/devkit-scratch.}
    rm -rf "${parent:?}/devkit-scratch.${id:?}"
    exit
    ;;
  '') [ $# -eq 0 ] || usage ;;
  *) usage ;;
esac

top=$(git rev-parse --show-toplevel 2>/dev/null) || {
  printf 'scratch-copy.sh: not inside a git repo\n' >&2
  exit 2
}
git -C "$top" rev-parse --verify --quiet HEAD >/dev/null || {
  printf 'scratch-copy.sh: the repo has no commit yet\n' >&2
  exit 2
}
cd "$top" || exit 1

tmp=${TMPDIR:-/tmp}
home=$(mktemp -d "${tmp%/}/devkit-scratch.XXXXXX") || fail "could not make a temp folder"
copy="$home/$(basename "$top")"
printf '%s\n' "$top" >"$home/project" || fail "could not write to $home"
state "$top" >"$home/state" || fail "could not write to $home"

# --no-local asks git for the objects. Without it git copies its files one by
# one, and fails when it packs the repo by itself at that moment.
git clone -q --no-local -- "$top" "$copy" 2>"$home/clone.err" ||
  fail "could not copy the repo: $(tail -n 1 "$home/clone.err")"
git -C "$copy" remote remove origin

# Bring in what is not committed: changed, deleted and new files.
{
  git diff --name-only -z HEAD
  git ls-files --others --exclude-standard -z | while IFS= read -r -d '' f; do
    case "$(basename "$f" | tr '[:upper:]' '[:lower:]')" in
      .env.example | .env.sample | .env.template) ;;
      .env | .env.* | *.pem | *.key | id_rsa | id_ed25519 | credentials.json)
        printf 'not copied: %s\n' "$f" >>"$home/left-out"
        continue
        ;;
    esac
    printf '%s\0' "$f"
  done
} | while IFS= read -r -d '' f; do
  if [ -e "$f" ] || [ -L "$f" ]; then
    mkdir -p "$copy/$(dirname "$f")" || exit 1
    cp -pPR "$f" "$copy/$(dirname "$f")/" || exit 1
  else
    rm -f "${copy:?}/${f:?}"
  fi
done || fail "could not copy the changed files"

# Installed packages are ignored by git, but the tests need them.
git ls-files --others --ignored --exclude-standard --directory -z | while IFS= read -r -d '' f; do
  case "$(basename "$f")" in
    node_modules | .venv | venv)
      mkdir -p "$copy/$(dirname "$f")" || exit 1
      # -c shares the blocks on a Mac, so a large folder costs no space.
      cp -cpPR "${f%/}" "$copy/$(dirname "$f")/" 2>/dev/null ||
        cp -pPR "${f%/}" "$copy/$(dirname "$f")/" || exit 1
      ;;
  esac
done || fail "could not copy the installed packages"

git -C "$copy" add -A || fail "could not commit in the copy"
git -C "$copy" -c user.name=devkit -c user.email=devkit@example.com \
  -c commit.gpgsign=false -c core.hooksPath=/dev/null \
  commit -q --allow-empty -m "the project as it was when the copy was made" ||
  fail "could not commit in the copy"

printf '%s\n' "$copy"
if [ -f "$home/left-out" ]; then cat "$home/left-out"; fi
