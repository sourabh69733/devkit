#!/usr/bin/env bash
# scripts/guard-files.sh: devkit's guard hook. Claude Code runs it before
# Edit, Write and NotebookEdit (see hooks/hooks.json) with the tool call as
# JSON on stdin. It blocks the call when the path is a file that holds
# secrets, and tells the agent why.
#
#   protected  .env, .env.*, *.pem, *.key, id_rsa, id_ed25519, credentials.json
#   allowed    .env.example, .env.sample, .env.template
#
# Names match in any folder and in any case. A symlink is followed, and every
# name on the way counts. It guards against mistakes, not attacks: a write
# made through the shell does not pass here.
#
# When the call cannot be read it lets the call through and tells the user.

here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd) || exit 1
# shellcheck disable=SC1091 # checked on its own
. "$here/hook-json.sh" || exit 1

# why_protected <file name>: prints what the file holds. Returns 1 when the
# name is not protected.
why_protected() {
  local name
  name=$(printf '%s' "$1" | LC_ALL=C tr '[:upper:]' '[:lower:]')
  case "$name" in
    .env.example | .env.sample | .env.template) return 1 ;;
    .env | .env.*) printf 'env files hold secrets' ;;
    *.pem | *.key | id_rsa | id_ed25519) printf 'it looks like a private key' ;;
    credentials.json) printf 'it holds credentials' ;;
    *) return 1 ;;
  esac
}

# normalize <absolute path>: the path with ".", ".." and doubled slashes
# worked out from the text alone, as the file tools do.
normalize() {
  local rest=$1 part result=""
  while [ -n "$rest" ]; do
    part=${rest%%/*}
    case "$rest" in
      */*) rest=${rest#*/} ;;
      *) rest="" ;;
    esac
    case "$part" in
      "" | .) ;;
      ..) result=${result%/*} ;;
      *) result="$result/$part" ;;
    esac
  done
  printf '%s' "${result:-/}"
}

# find_protected <path>: follows symlinks from the path. Prints the reason
# for the first protected name. Returns 1 when there is none.
find_protected() {
  local path=$1 hops=0 target
  while [ "$hops" -le 40 ]; do
    why_protected "${path##*/}" && return 0
    [ -L "$path" ] || return 1
    target=$(readlink "$path") || return 1
    case "$target" in
      /*) path=$target ;;
      *) path="${path%/*}/$target" ;;
    esac
    hops=$((hops + 1))
  done
  return 1
}

# Read before any exit, so Claude Code never writes to a closed pipe.
input=$(cat)

if ! json_tool >/dev/null; then
  printf '{"systemMessage": "devkit: jq and python3 are both missing, so the guard for secret files did not run. Install one of them."}\n'
  exit 0
fi

path=$(json_get "$input" tool_input.file_path)
[ -n "$path" ] || path=$(json_get "$input" tool_input.notebook_path)
if [ -z "$path" ]; then
  tell_user "devkit: the guard for secret files found no file path in this edit, so it did not check it."
  exit 0
fi

# Spaces around a path are dropped, as the file tools may do.
shown=$path
path=${path#"${path%%[![:space:]]*}"}
path=${path%"${path##*[![:space:]]}"}
# shellcheck disable=SC2088 # a "~" that was sent as text is meant here
case "$path" in
  /*) ;;
  "~/"*) path="$HOME/${path#"~/"}" ;;
  *) path="$(json_get "$input" cwd)/$path" ;;
esac

# The path as written and the normalized one can differ when a folder in it
# is a symlink, so both are checked.
why=$(find_protected "$path") || why=$(find_protected "$(normalize "$path")") || exit 0

reason="devkit blocked this edit: $shown is a protected file ($why). Do not write it another way, such as through the shell. Tell the user what you wanted to change and let them do it. Names and made-up values can go in .env.example."
printf '{"hookSpecificOutput": {"hookEventName": "PreToolUse", "permissionDecision": "deny", "permissionDecisionReason": %s}}\n' \
  "$(json_string "$reason")"
