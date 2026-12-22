#!/usr/bin/env bash
# scripts/stop-check.sh: devkit's stop hook. Claude Code runs it (see
# hooks/hooks.json) with the event as JSON on stdin:
#
#   stop-check.sh start   at session start: remember HEAD and the files
#   stop-check.sh stop    when the agent is about to end its turn: if files
#                         changed, run the project's fast check, and keep
#                         the agent working when it fails
#
# The user can switch it off for one session. /devkit:stop-check runs:
#
#   stop-check.sh switch <session id> <plugin data folder> [off | on | status]
#
# DEVKIT_STOP_CHECK=off starts a session with it off; a typed switch wins over
# that. While it is off, "start" still remembers where the session began, so
# after "on" the next stop checks all the work, and "stop" does nothing.
#
# The project is the folder the session started in, or the git root above it.
# It does nothing, quietly, when the project has no executable
# scripts/check.sh, is not a git repo, or has no change since the session
# started, since the last passing check, or since it last let a turn end.
#
# The agent gets 3 tries per turn to fix a failing check. If it still fails
# after that, the turn ends and the user is told. It then stays quiet until a
# file changes. The next check still covers all work since the session started,
# so the old failure is not forgotten. A check that takes longer than
# DEVKIT_STOP_LIMIT seconds (180) is stopped, the user is told, and the turn
# ends. That limit must stay under the hook's timeout in hooks.json.
#
# State is one small file per session in the plugin's data folder, and one
# more when the user typed a switch. Nothing is kept in the project.

max_tries=3
limit=${DEVKIT_STOP_LIMIT:-180}

here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd) || exit 1
# shellcheck disable=SC1091 # checked on its own
. "$here/hook-json.sh" || exit 1

# valid_session <id>: the id is safe to use as a file name.
valid_session() {
  case "$1" in "" | *[!A-Za-z0-9_-]*) return 1 ;; esac
}

# switched_off: the user wants no check in this session. Sets switched_by.
switched_off() {
  switched_by="set by /devkit:stop-check"
  case "$(cat "$switch_file" 2>/dev/null)" in
    off) return 0 ;;
    on) return 1 ;;
  esac
  switched_by="set by DEVKIT_STOP_CHECK=off"
  [ "${DEVKIT_STOP_CHECK:-}" != off ] || return 0
  switched_by="the default"
  return 1
}

# ---------------------------------------------------------------------------
# The switch, run by /devkit:stop-check
# ---------------------------------------------------------------------------

# switch <session id> <plugin data folder> [off | on | status]
switch() {
  local word=${3:-status}
  case "$#:$word" in
    [23]:off | [23]:on | [23]:status) ;;
    *)
      printf 'usage: /devkit:stop-check [off | on | status]\n' >&2
      return 2
      ;;
  esac
  if ! valid_session "$1" || [ -z "$2" ]; then
    printf 'devkit could not tell which session this is, so nothing was switched.\n' >&2
    return 1
  fi
  switch_file="$2/stop-check/$1.switch"
  if [ "$word" != status ]; then
    (
      umask 077
      mkdir -p "$2/stop-check" && printf '%s\n' "$word" >"$switch_file.$$" &&
        mv -f "$switch_file.$$" "$switch_file"
    ) 2>/dev/null || {
      printf 'devkit could not save the switch in %s, so nothing was switched.\n' "$2" >&2
      return 1
    }
  fi
  if switched_off; then
    printf 'devkit stop check: off for this session (%s). The fast check does not run when a turn ends.\n' "$switched_by"
  else
    printf 'devkit stop check: on for this session (%s). The fast check runs when a turn ends with changed files.\n' "$switched_by"
  fi
}

event=${1:-}
case "$event" in
  start | stop) ;;
  switch)
    shift
    switch "$@"
    exit
    ;;
  *)
    printf 'usage: scripts/stop-check.sh start | stop (hook JSON on stdin)\n' >&2
    exit 1
    ;;
esac
input=$(cat)

# ---------------------------------------------------------------------------
# The project, its gate and the JSON tool
# ---------------------------------------------------------------------------

project=${CLAUDE_PROJECT_DIR:-$PWD}
cd "$project" 2>/dev/null || exit 0
top=$(git rev-parse --show-toplevel 2>/dev/null)

gate=""
for dir in "$project" "$top"; do
  if [ -n "$dir" ] && [ -f "$dir/scripts/check.sh" ] && [ -x "$dir/scripts/check.sh" ]; then
    gate="$dir/scripts/check.sh"
    break
  fi
done
if [ "$event" = stop ] && { [ -z "$top" ] || [ -z "$gate" ]; }; then exit 0; fi

if ! json_tool >/dev/null; then
  if [ "$event" = stop ] && [ "${DEVKIT_STOP_CHECK:-}" != off ]; then
    printf '{"systemMessage": "devkit: jq and python3 are both missing, so the fast check did not run at the end of this turn. Install one of them."}\n'
  fi
  exit 0
fi

session=$(json_get "$input" session_id)
if ! valid_session "$session"; then
  if [ "$event" = stop ] && [ "${DEVKIT_STOP_CHECK:-}" != off ]; then
    tell_user "devkit: the stop hook could not read its input, so the fast check did not run."
  fi
  exit 0
fi

# ---------------------------------------------------------------------------
# State: five lines in one file per session, and the switch in another
# ---------------------------------------------------------------------------

state_dir="${CLAUDE_PLUGIN_DATA:-${TMPDIR:-/tmp}/devkit-hooks-$(id -u)}/stop-check"
state_file="$state_dir/$session"
switch_file="$state_file.switch"

# In use, so not old: the cleanup at session start leaves these files alone.
touch -c "$state_file" "$switch_file" 2>/dev/null

if [ "$event" = stop ] && switched_off; then exit 0; fi

base=""    # HEAD at session start, or "-" when there was no commit yet
settled="" # the files that need no new check: as they were at session start,
#            when the check last passed, or when a turn was last let go
turn=""    # the turn the tries are counted for
tries=0    # failed checks in that turn

load_state() {
  local root
  [ -f "$state_file" ] || return 1
  {
    IFS= read -r root && IFS= read -r base && IFS= read -r settled &&
      IFS= read -r turn && IFS= read -r tries
  } <"$state_file" || return 1
  case "$tries" in "" | *[!0-9]*) return 1 ;; esac
  [ "$root" = "$project" ] && [ -n "$base" ] && [ -n "$settled" ]
}

save_state() {
  (
    umask 077
    mkdir -p "$state_dir" &&
      printf '%s\n' "$project" "$base" "$settled" "$turn" "$tries" >"$state_file.$$" &&
      mv -f "$state_file.$$" "$state_file"
  ) 2>/dev/null
}

work_dir=$(mktemp -d "${TMPDIR:-/tmp}/devkit-stop.XXXXXX") || exit 0
gate_pid=""
cleanup() {
  if [ -n "$gate_pid" ]; then kill -KILL -- "-$gate_pid" 2>/dev/null; fi
  rm -rf "$work_dir"
}
trap cleanup EXIT
trap 'exit 1' HUP INT TERM

# snapshot: prints one id for the content of every file git does not ignore,
# committed or not. Committing a file does not change the id. It stages into
# a copy of the index and writes to a temp folder, never into the repo.
snapshot() {
  local index objects
  [ -n "$top" ] || {
    printf 'none'
    return
  }
  index=$(git rev-parse --git-path index) && objects=$(git rev-parse --git-path objects) || return 1
  objects=$(cd "$objects" && pwd) || return 1
  rm -rf "$work_dir/index" "$work_dir/objects"
  mkdir "$work_dir/objects" || return 1
  # -p keeps the index's time. Git needs it to spot a file that was edited in
  # the same second as the last commit or add.
  if [ -f "$index" ]; then cp -p "$index" "$work_dir/index" || return 1; fi
  (
    cd "$top" || exit 1
    export GIT_INDEX_FILE="$work_dir/index" GIT_OBJECT_DIRECTORY="$work_dir/objects"
    export GIT_ALTERNATE_OBJECT_DIRECTORIES="\"$objects\""
    # A file that cannot be read is left out, so a failing add is fine.
    git -c core.hooksPath=/dev/null -c core.fsmonitor=false -c core.splitIndex=false \
      -c core.looseCompression=0 add -A --ignore-errors
    git write-tree
  ) 2>/dev/null
}

# remember: this session starts here.
remember() {
  settled=$(snapshot) || return 1
  base=$(git rev-parse --verify --quiet "HEAD^{commit}" 2>/dev/null) || base="-"
  turn=""
  tries=0
  save_state
}

if [ "$event" = start ]; then
  # Also called after a resume and a compact: those keep the first record.
  find "$state_dir" -type f -mtime +30 -delete 2>/dev/null
  load_state || remember
  exit 0
fi

if ! load_state; then
  # No record of the start, for example devkit was turned on mid-session.
  remember
  exit 0
fi

now=$(snapshot)
if [ -z "$now" ]; then
  tell_user "devkit: git could not list this project's files, so the fast check did not run."
  exit 0
fi
[ "$now" != "$settled" ] || exit 0

# ---------------------------------------------------------------------------
# The fast check
# ---------------------------------------------------------------------------

# run_gate ARG...: runs the gate, output to $work_dir/out. Sets gate_rc, and
# timed_out=1 when the limit is reached. The gate gets its own process group
# so that everything it started can be stopped.
timed_out=0
run_gate() {
  command_line="scripts/check.sh $*"
  set -m
  # Bash sets the group twice, in the parent and in the child, so that it is
  # there whichever runs first. On macOS the slower one can be refused, and
  # bash then prints "child setpgid: Operation not permitted" though the group
  # is there. That line must not end up in the hook's answer.
  { "$gate" "$@" >"$work_dir/out" 2>&1 </dev/null & } 2>/dev/null
  gate_pid=$!
  set +m
  while kill -0 "$gate_pid" 2>/dev/null; do
    if [ "$SECONDS" -ge "$limit" ]; then
      timed_out=1
      kill -TERM -- "-$gate_pid" 2>/dev/null
      sleep 1
      kill -KILL -- "-$gate_pid" 2>/dev/null
      break
    fi
    sleep 0.2
  done
  wait "$gate_pid" 2>/dev/null
  gate_rc=$?
  gate_pid=""
}

SECONDS=0
gate_rc=0
if [ "$base" = "-" ]; then
  run_gate --fast
else
  run_gate --since "$base"
  # No result line: this gate does not know --since, or git lost the commit.
  if [ "$gate_rc" -ne 0 ] && [ "$timed_out" -eq 0 ] &&
    ! grep -q '^check: RESULT ' "$work_dir/out"; then
    run_gate --fast
  fi
fi

if [ "$timed_out" -eq 1 ] || [ "$gate_rc" -eq 2 ]; then
  # Not a failing check. Say it once, not again until files change.
  settled=$now
  save_state
  if [ "$timed_out" -eq 1 ]; then
    tell_user "devkit: the fast check took longer than $limit seconds and was stopped, so this work is not checked. Run $command_line yourself."
  else
    tell_user "devkit: $command_line ended with a usage error, so this work is not checked. See docs/gate-contract.md in devkit."
  fi
  exit 0
fi

if [ "$gate_rc" -eq 0 ]; then
  settled=$now
  save_state
  exit 0
fi

# ---------------------------------------------------------------------------
# The check failed
# ---------------------------------------------------------------------------

# One turn is one prompt from the user. Without a prompt id, a stop that no
# stop hook caused is the start of a new turn.
prompt=$(json_get "$input" prompt_id)
prompt=${prompt//[!A-Za-z0-9_-]/}
if [ -n "$prompt" ]; then
  if [ "$prompt" != "$turn" ]; then tries=0; fi
elif [ "$(json_get "$input" stop_hook_active)" != true ]; then
  tries=0
fi
turn=$prompt

give_up() {
  tell_user "devkit: the fast check still fails $1. This work is not ready. Run $command_line to see why."
  exit 0
}

# When the count cannot be saved it cannot be trusted to end, so let go.
if [ "$tries" -ge "$max_tries" ]; then
  # Not passed, only settled: the same files are not checked again, so a turn
  # that changes nothing does not pay for this failure.
  settled=$now
  save_state
  give_up "after $max_tries tries to fix it, so the turn ends here"
fi
tries=$((tries + 1))
save_state || give_up "and devkit could not save its state, so the turn ends here"

escape=$(printf '\033')
LC_ALL=C sed "s/$escape\[[0-9;]*[A-Za-z]//g" "$work_dir/out" >"$work_dir/plain"
check_lines=$(grep '^check: ' "$work_dir/plain")
last_lines=$(grep -v '^check: ' "$work_dir/plain" | tail -n 40 | tail -c 4000)

left="Try $tries of $max_tries."
if [ "$tries" -eq "$max_tries" ]; then
  left="Try $tries of $max_tries, the last one: if you cannot fix it now, tell the user plainly that the fast check still fails."
fi

reason="devkit: the fast check fails, so this work is not done. $left
Command: $command_line

$check_lines

The last part of its output:
$last_lines

Fix what your changes broke. Do not weaken the check or a test to make it pass. If a failure does not come from your changes, leave it and tell the user."
printf '{"decision": "block", "reason": %s}\n' "$(json_string "$reason")"
