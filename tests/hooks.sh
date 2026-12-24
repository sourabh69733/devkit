#!/usr/bin/env bash
# tests/hooks.sh: tests for devkit's two hooks: hooks/hooks.json,
# scripts/guard-files.sh and scripts/stop-check.sh. Each test feeds a script
# the JSON Claude Code would send and checks what comes back. Needs git, and
# jq or python3; no model needed.
#
#   tests/hooks.sh                 run every test
#   TEST_BASH=bash tests/hooks.sh  run the hook scripts with another bash
#
# By default they run with /bin/bash, which is bash 3.2 on macOS.

kit_root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd) || exit 1
# shellcheck disable=SC1091 # checked on its own
. "$kit_root/scripts/hook-json.sh" || exit 1
json_tool >/dev/null || {
  printf 'tests/hooks.sh needs jq or python3\n' >&2
  exit 1
}

if [ -n "${TEST_BASH:-}" ]; then
  test_bash=$TEST_BASH
elif [ -x /bin/bash ]; then
  test_bash=/bin/bash
else
  test_bash=bash
fi

tmp_root=$(mktemp -d "${TMPDIR:-/tmp}/devkit-hook-tests.XXXXXX") || exit 1
trap 'rm -rf "$tmp_root"' EXIT

# Keep git quiet and independent of the user's own git config, and the hooks
# independent of a Claude Code session these tests may run in.
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null
export GIT_AUTHOR_NAME=test GIT_AUTHOR_EMAIL=test@example.com
export GIT_COMMITTER_NAME=test GIT_COMMITTER_EMAIL=test@example.com
unset CLAUDE_PLUGIN_DATA CLAUDE_PLUGIN_ROOT CLAUDE_PROJECT_DIR GIT_DIR GIT_INDEX_FILE
unset DEVKIT_STOP_LIMIT DEVKIT_STOP_CHECK

# ---------------------------------------------------------------------------
# Helpers. Each test runs in its own subshell, so these globals reset per test.
# ---------------------------------------------------------------------------

fail=0           # set to 1 by a failed check
out=""           # output of the last hook run
code=""          # exit code of the last hook run
hook_path=$PATH  # PATH the hooks run with
proj=""          # the project under test
box=""           # the folder above it, for files the project must not hold
session=session1 # the session id sent to the stop hook
prompt=prompt1   # the prompt id, one per turn; empty to send none
active=false     # stop_hook_active

oops() {
  printf '    FAIL: %s\n' "$1"
  fail=1
}

# path_without <dir> <tool>...: makes <dir> hold links to what the hooks
# need, except the named tools, and sets hook_path to it.
path_without() {
  local bin=$1 tool real
  shift
  mkdir -p "$bin"
  for tool in bash cat cp dirname find git grep id jq mkdir mktemp mv python3 readlink rm sed sleep tail tr; do
    case " $* " in *" $tool "*) continue ;; esac
    if [ "$tool" = python3 ]; then
      # The real one: a version manager's wrapper needs more tools.
      real=$(python3 -I -c 'import sys; print(sys.executable)' 2>/dev/null)
    else
      real=$(command -v "$tool")
    fi
    if [ -n "$real" ]; then ln -s "$real" "$bin/$tool"; fi
  done
  hook_path=$bin
}

# guard <path> [<tool> <field>]: runs the guard for one edit.
guard() {
  out=$(printf '{"session_id":"s","cwd":%s,"hook_event_name":"PreToolUse","tool_name":"%s","tool_input":{"%s":%s}}' \
    "$(json_string "$PWD")" "${2:-Write}" "${3:-file_path}" "$(json_string "$1")" |
    PATH=$hook_path "$test_bash" "$kit_root/scripts/guard-files.sh" 2>&1)
  code=$?
}

expect_blocked() {
  guard "$@"
  [ "$code" -eq 0 ] || oops "guard exit code for '$1' is $code, want 0"
  [ "$(json_get "$out" hookSpecificOutput.permissionDecision)" = deny ] ||
    oops "not blocked: '$1' (got '$out')"
  case "$(json_get "$out" hookSpecificOutput.permissionDecisionReason)" in
    *"$1 is a protected file"*) ;;
    *) oops "the reason does not name '$1'" ;;
  esac
}

expect_allowed() {
  guard "$@"
  [ "$code" -eq 0 ] || oops "guard exit code for '$1' is $code, want 0"
  [ -z "$out" ] || oops "not allowed quietly: '$1' (got '$out')"
}

# new_project <dir>: a git repo in "<dir>/my project" with a small gate that
# follows the contract. The gate logs its arguments to <dir>/calls and
# fails while <dir>/broken exists.
new_project() {
  box=$1
  proj="$1/my project"
  mkdir -p "$proj/scripts"
  printf 'one\n' >"$proj/a.txt"
  cat >"$proj/scripts/check.sh" <<'END'
#!/usr/bin/env bash
box=$(cd "$(dirname "$0")/../.." && pwd)
printf '%s\n' "$*" >>"$box/calls"
if [ -e "$box/no-since" ] && [ "$1" = --since ]; then
  echo "unknown argument: $1" >&2
  exit 2
fi
if [ -e "$box/usage" ]; then exit 2; fi
if [ -e "$box/slow" ]; then
  sleep 30 &
  echo $! >"$box/slow"
  wait
fi
if [ -e "$box/broken" ]; then
  printf 'early line\n'
  cat "$box/broken"
  printf 'check: lint PASS 0s\ncheck: tests FAIL 1s\ncheck: RESULT FAIL (fast)\n'
  exit 1
fi
printf 'check: lint PASS 0s\ncheck: RESULT PASS (fast)\n'
END
  chmod +x "$proj/scripts/check.sh"
  (cd "$proj" && git init -q && git add -A && git commit -q -m init) ||
    oops "could not set up the project"
}

# hook <start|stop>: runs the stop hook's script for the project.
hook() {
  local id=""
  if [ -n "$prompt" ]; then id="\"prompt_id\":\"$prompt\","; fi
  out=$(
    cd "$proj" || exit 1
    printf '{"session_id":"%s",%s"cwd":%s,"stop_hook_active":%s}' \
      "$session" "$id" "$(json_string "$proj")" "$active" |
      PATH=$hook_path CLAUDE_PROJECT_DIR=$proj CLAUDE_PLUGIN_DATA="$box/data" \
        "$test_bash" "$kit_root/scripts/stop-check.sh" "$1" 2>&1
  )
  code=$?
  [ "$code" -eq 0 ] || oops "stop-check.sh $1 exit code is $code, want 0"
}

# calls: how many times the gate ran.
calls() {
  if [ -f "$box/calls" ]; then grep -c '' "$box/calls"; else echo 0; fi
}

expect_calls() {
  [ "$(calls)" = "$1" ] || oops "$2: the gate ran $(calls) times, want $1"
}

expect_quiet() { # expect_quiet <what>: the turn may end, and nothing is said
  [ -z "$out" ] || oops "$1: want no output, got '$out'"
}

expect_held() { # expect_held <what> <try>: the agent must go on
  [ "$(json_get "$out" decision)" = block ] || oops "$1: the turn could end (got '$out')"
  case "$(json_get "$out" reason)" in
    *"Try $2 of 3"*) ;;
    *) oops "$1: the reason does not say 'Try $2 of 3'" ;;
  esac
}

expect_let_go() { # expect_let_go <what> <words>: the turn ends, the user is told
  [ -z "$(json_get "$out" decision)" ] || oops "$1: the turn could not end"
  case "$(json_get "$out" systemMessage)" in
    *"$2"*) ;;
    *) oops "$1: the user is not told '$2' (got '$out')" ;;
  esac
}

commit_all() {
  (cd "$proj" && git add -A && git commit -q -m work) || oops "could not commit"
}

break_gate() { printf 'the reason it broke\n' >"$box/broken"; }

# ---------------------------------------------------------------------------
# hooks/hooks.json
# ---------------------------------------------------------------------------

# hook_commands <file>: "event<TAB>matcher<TAB>timeout<TAB>command" lines.
hook_commands() {
  if [ "$(json_tool)" = jq ]; then
    jq -r '.hooks | to_entries[] | .key as $e | .value[] | (.matcher // "") as $m |
      .hooks[] | [$e, $m, (.timeout | tostring), .command] | join("\t")' "$1" 2>/dev/null
  else
    python3 -I -c '
import json, sys
for event, groups in json.load(open(sys.argv[1]))["hooks"].items():
    for group in groups:
        for hook in group["hooks"]:
            print("\t".join([event, group.get("matcher", ""), str(hook["timeout"]), hook["command"]]))
' "$1" 2>/dev/null
  fi
}

# check_hooks_file <root>: the file parses, names the three events, and each
# command is a script in the plugin that exists and can run.
check_hooks_file() {
  local lines event command script
  lines=$(hook_commands "$1/hooks/hooks.json")
  [ -n "$lines" ] || {
    oops "hooks/hooks.json does not parse or has no hooks"
    return
  }
  for event in PreToolUse SessionStart Stop; do
    [ "$(printf '%s\n' "$lines" | cut -f 1 | grep -cx "$event")" = 1 ] ||
      oops "hooks/hooks.json: want one $event hook"
  done
  while IFS= read -r command; do
    # shellcheck disable=SC2016 # the text in hooks.json, not its value
    case "$command" in
      '"${CLAUDE_PLUGIN_ROOT}"/scripts/'*) ;;
      *) oops "hooks/hooks.json: the command is not a quoted plugin path: $command" ;;
    esac
    script=${command#*/}
    script=${script%% *}
    if [ ! -f "$1/$script" ] || [ ! -x "$1/$script" ]; then
      oops "hooks/hooks.json: $script is missing or cannot run"
    fi
  done < <(printf '%s\n' "$lines" | cut -f 4)
}

test_hooks_file() { check_hooks_file "$kit_root"; }

test_hooks_file_catches_a_script_that_cannot_run() {
  mkdir -p "$1/hooks" "$1/scripts"
  cp "$kit_root/hooks/hooks.json" "$1/hooks/"
  cp "$kit_root"/scripts/*.sh "$1/scripts/"
  chmod -x "$1/scripts/guard-files.sh"
  report=$(
    fail=0
    check_hooks_file "$1"
    exit "$fail"
  ) && oops "a script without its run bit passed"
  case "$report" in *guard-files.sh*) ;; *) oops "the report does not name the script" ;; esac
}

test_guard_hook_matches_every_edit_tool() {
  matcher=$(hook_commands "$kit_root/hooks/hooks.json" | grep '^PreToolUse' | cut -f 2)
  [ "$matcher" = "Edit|Write|NotebookEdit" ] || oops "the guard's matcher is '$matcher'"
}

test_stop_limit_is_under_the_hook_timeout() {
  timeout=$(hook_commands "$kit_root/hooks/hooks.json" | grep '^Stop' | cut -f 3)
  limit=$(sed -n 's/^limit=.*:-\([0-9]*\)}$/\1/p' "$kit_root/scripts/stop-check.sh")
  [ -n "$limit" ] || oops "no limit in scripts/stop-check.sh"
  [ "$((${limit:-0} + 30))" -le "${timeout:-0}" ] ||
    oops "the script's limit ($limit) is not well under the hook's timeout ($timeout)"
}

test_commands_run_from_a_folder_with_a_space() {
  ln -s "$kit_root" "$1/dev kit"
  command=$(hook_commands "$kit_root/hooks/hooks.json" | grep '^PreToolUse' | cut -f 4)
  out=$(printf '{"tool_input":{"file_path":"/x/.env"}}' | CLAUDE_PLUGIN_ROOT="$1/dev kit" sh -c "$command" 2>&1)
  [ "$(json_get "$out" hookSpecificOutput.permissionDecision)" = deny ] ||
    oops "the guard's command did not run (got '$out')"
}

# ---------------------------------------------------------------------------
# The guard hook
# ---------------------------------------------------------------------------

test_guard_blocks_each_protected_name() {
  for name in .env .env.local .env.production .env.local.example server.pem server.key \
    id_rsa id_ed25519 credentials.json; do
    expect_blocked "/work/app/$name"
    expect_blocked "/work/app/deep/down/$name"
  done
}

test_guard_allows_templates_and_other_files() {
  for name in .env.example .env.sample .env.template .envrc env environment.py my.env.txt \
    id_rsa.pub keys.ts key monkey.keyboard credentials.ts credentials.json.md src/main.py; do
    expect_allowed "/work/app/$name"
  done
  expect_allowed "/work/.env/lib/site.py"
}

test_guard_ignores_case() {
  for name in .ENV .Env.Local SERVER.PEM Id_RSA Credentials.JSON; do
    expect_blocked "/work/app/$name"
  done
  expect_allowed "/work/app/.ENV.Example"
}

test_guard_handles_spaces_and_odd_names() {
  expect_blocked "/my work/the app/.env"
  expect_blocked "/my work/my key.pem"
  # shellcheck disable=SC2016 # a folder with that odd name
  expect_blocked '/work/a "quoted" $(dir)/*/.env'
  expect_allowed "/my work/the app/read me.md"
  guard "/work/app/.env "
  [ "$(json_get "$out" hookSpecificOutput.permissionDecision)" = deny ] || oops "a space after .env got through"
}

test_guard_handles_dots_in_the_path() {
  expect_blocked "/work/app/src/../.env"
  expect_blocked "/work/app/.env/x/.."
  expect_blocked "/work/app/.env/."
  expect_blocked "/work/app//.env/"
  expect_blocked "../.env"
  expect_allowed "/work/.env/../app.py"
}

test_guard_follows_symlinks() {
  mkdir -p "$1/app/sub" "$1/other"
  printf 'A=made-up\n' >"$1/app/.env"
  ln -s .env "$1/app/settings"
  ln -s ../app/settings "$1/other/chain"
  ln -s .env "$1/app/.env.example"
  ln -s "$1/nowhere/id_rsa" "$1/app/dangling"
  ln -s plain.txt "$1/app/fine"
  printf 'x\n' >"$1/app/plain.txt"
  ln -s loop "$1/app/loop"
  expect_blocked "$1/app/settings"
  expect_blocked "$1/other/chain"
  expect_blocked "$1/app/.env.example"
  expect_blocked "$1/app/dangling"
  expect_blocked "$1/app/sub/../settings"
  expect_allowed "$1/app/fine"
  expect_allowed "$1/app/loop"
  # Through a linked folder, ".." means two places. Both are checked.
  ln -s "$1/app/sub" "$1/other/link"
  expect_blocked "$1/other/link/../settings"
  cd "$1/app" || {
    oops "could not enter the project folder"
    return
  }
  expect_blocked settings
}

test_guard_reads_every_edit_tool() {
  expect_blocked "/work/.env" Edit file_path
  expect_blocked "/work/.env" Write file_path
  expect_blocked "/work/.env.ipynb" NotebookEdit notebook_path
  expect_allowed "/work/notes.ipynb" NotebookEdit notebook_path
}

test_guard_tells_the_user_when_it_cannot_read_the_call() {
  for input in '' 'not json' '{"tool_input":{}}' '{"tool_input":"text"}'; do
    out=$(printf '%s' "$input" | "$test_bash" "$kit_root/scripts/guard-files.sh" 2>&1) ||
      oops "exit code is not 0 for '$input'"
    expect_let_go "input '$input'" "did not check it"
  done
}

test_guard_works_with_python_only() {
  command -v python3 >/dev/null 2>&1 || return 0
  path_without "$1/bin" jq
  expect_blocked "/my work/.env"
  expect_blocked "/work/.env.ipynb" NotebookEdit notebook_path
  expect_allowed "/work/app.py"
  guard ""
  expect_let_go "no path" "did not check it"
}

test_guard_without_a_json_tool_lets_go_and_says_so() {
  path_without "$1/bin" jq python3
  guard "/work/.env"
  [ "$code" -eq 0 ] || oops "exit code is $code, want 0"
  expect_let_go "no JSON tool" "jq and python3 are both missing"
  # It still reads all it is sent, more than a pipe holds, so the sender never
  # writes to a closed pipe.
  { printf '%200000s' "" && printf 'all sent\n' >"$1/sent"; } |
    PATH=$hook_path "$test_bash" "$kit_root/scripts/guard-files.sh" >/dev/null
  [ -f "$1/sent" ] || oops "the guard ended before it read its input"
}

# ---------------------------------------------------------------------------
# The stop hook: when it stays quiet
# ---------------------------------------------------------------------------

test_stop_is_quiet_without_a_gate() {
  new_project "$1"
  rm "$proj/scripts/check.sh"
  commit_all
  hook start
  printf 'new\n' >"$proj/b.txt"
  hook stop
  expect_quiet "no gate"
  mkdir -p "$proj/scripts"
  printf 'exit 1\n' >"$proj/scripts/check.sh"
  hook stop
  expect_quiet "a gate that is not executable"
}

test_stop_is_quiet_outside_a_git_repo() {
  new_project "$1"
  rm -rf "$proj/.git"
  break_gate
  hook start
  printf 'new\n' >"$proj/b.txt"
  hook stop
  expect_quiet "not a repo"
  expect_calls 0 "not a repo"
}

test_stop_is_quiet_when_nothing_changed() {
  new_project "$1"
  break_gate
  hook start
  expect_quiet "session start"
  hook stop
  expect_quiet "nothing changed"
  touch "$proj/a.txt"
  hook stop
  expect_quiet "a touched file"
  expect_calls 0 "nothing changed"
}

test_stop_ignores_files_dirty_at_the_start() {
  new_project "$1"
  break_gate
  printf 'dirty\n' >"$proj/a.txt"
  printf 'untracked\n' >"$proj/b.txt"
  (cd "$proj" && printf 'staged\n' >c.txt && git add c.txt)
  hook start
  hook stop
  expect_quiet "dirty at the start"
  commit_all
  hook stop
  expect_quiet "the same files, now committed"
  expect_calls 0 "dirty at the start"
  printf 'more\n' >>"$proj/b.txt"
  hook stop
  expect_held "a dirty file changed again" 1
}

test_stop_ignores_files_git_ignores() {
  new_project "$1"
  printf 'out/\n' >"$proj/.gitignore"
  commit_all
  break_gate
  hook start
  mkdir "$proj/out"
  printf 'x\n' >"$proj/out/log"
  hook stop
  expect_quiet "an ignored file"
}

test_stop_without_a_start_only_remembers() {
  new_project "$1"
  break_gate
  printf 'dirty\n' >"$proj/a.txt"
  hook stop
  expect_quiet "no record of the start"
  printf 'again\n' >"$proj/a.txt"
  hook stop
  expect_held "a change after that" 1
}

# ---------------------------------------------------------------------------
# The stop hook: when it runs the check
# ---------------------------------------------------------------------------

test_stop_runs_the_check_for_each_kind_of_change() {
  for kind in edit add delete rename; do
    prompt=$kind
    new_project "$1/$kind"
    hook start
    break_gate
    case "$kind" in
      edit) printf 'two\n' >"$proj/a.txt" ;;
      add) printf 'two\n' >"$proj/new file.txt" ;;
      delete) rm "$proj/a.txt" ;;
      rename) mv "$proj/a.txt" "$proj/b.txt" ;;
    esac
    hook stop
    expect_held "$kind" 1
  done
}

test_stop_counts_committed_work() {
  new_project "$1"
  start=$(git -C "$proj" rev-parse HEAD)
  hook start
  break_gate
  printf 'two\n' >"$proj/a.txt"
  commit_all
  hook stop
  expect_held "a committed change" 1
  [ "$(cat "$box/calls")" = "--since $start" ] || oops "the gate got '$(cat "$box/calls")'"
}

test_stop_with_the_template_gate_sees_committed_work() {
  new_project "$1"
  # shellcheck disable=SC2016 # code for the copied gate
  sed 's/^  skip # FILL IN: lint$/  for f in "$@"; do case "$f" in *.txt) if grep -q bad "$f"; then exit 1; fi ;; esac; done/' \
    "$kit_root/templates/scripts/check.sh" >"$proj/scripts/check.sh"
  commit_all
  hook start
  printf 'bad\n' >"$proj/a.txt"
  commit_all
  hook stop
  expect_held "a bad committed file" 1
  case "$(json_get "$out" reason)" in
    *"check: lint FAIL"*"check: RESULT FAIL (fast)"*) ;;
    *) oops "the reason has no check: lines from the template gate" ;;
  esac
  printf 'good\n' >"$proj/a.txt"
  active=true
  hook stop
  expect_quiet "the fixed file"
}

test_stop_passes_once_then_stays_quiet() {
  new_project "$1"
  hook start
  printf 'two\n' >"$proj/a.txt"
  hook stop
  expect_quiet "a passing check"
  expect_calls 1 "a passing check"
  hook stop
  commit_all
  hook stop
  expect_calls 1 "nothing new since the pass, only a commit"
  printf 'three\n' >"$proj/a.txt"
  hook stop
  expect_calls 2 "a new change after the pass"
}

test_stop_sends_back_the_check_lines_and_the_output() {
  new_project "$1"
  hook start
  printf 'two\n' >"$proj/a.txt"
  {
    i=0
    while [ "$i" -lt 60 ]; do
      i=$((i + 1))
      printf 'line %d "quoted" \\ back\n' "$i"
    done
    printf '\033[31mNo such file or directory\033[0m\n'
  } >"$box/broken"
  hook stop
  expect_held "a failing check" 1
  reason=$(json_get "$out" reason)
  for want in "check: tests FAIL 1s" "check: RESULT FAIL (fast)" 'line 60 "quoted" \ back' \
    "No such file or directory" "scripts/check.sh --since"; do
    case "$reason" in *"$want"*) ;; *) oops "the reason does not hold '$want'" ;; esac
  done
  case "$reason" in *"early line"*) oops "the reason holds the whole output" ;; esac
  case "$reason" in *$'\033'*) oops "the reason holds color codes" ;; esac
}

test_stop_falls_back_to_fast() {
  new_project "$1"
  hook start
  : >"$box/no-since"
  break_gate
  printf 'two\n' >"$proj/a.txt"
  hook stop
  expect_held "a gate without --since" 1
  [ "$(tail -n 1 "$box/calls")" = "--fast" ] || oops "the gate was not called with --fast"
  expect_calls 2 "a gate without --since"
}

test_stop_in_a_repo_made_during_the_session() {
  new_project "$1"
  rm -rf "$proj/.git"
  hook start
  break_gate
  (cd "$proj" && git init -q)
  hook stop
  expect_held "a new repo with no commit" 1
  [ "$(cat "$box/calls")" = "--fast" ] || oops "the gate got '$(cat "$box/calls")'"
}

test_stop_tells_the_user_about_a_usage_error() {
  new_project "$1"
  hook start
  : >"$box/usage"
  printf 'two\n' >"$proj/a.txt"
  hook stop
  expect_let_go "a usage error" "usage error"
  hook stop
  expect_quiet "the same files again"
}

test_stop_finds_the_gate_from_a_subfolder() {
  new_project "$1"
  mkdir "$proj/sub"
  proj="$proj/sub"
  hook start
  break_gate
  printf 'x\n' >"$proj/x.txt"
  hook stop
  expect_held "a session started in a subfolder" 1
}

# ---------------------------------------------------------------------------
# The stop hook: it always ends
# ---------------------------------------------------------------------------

test_stop_lets_go_after_three_tries() {
  for with_id in yes no; do
    new_project "$1/$with_id"
    active=false
    prompt=$([ "$with_id" = no ] || echo prompt1)
    hook start
    break_gate
    printf 'two\n' >"$proj/a.txt"
    for try in 1 2 3; do
      hook stop
      expect_held "prompt id: $with_id, stop $try" "$try"
      active=true
    done
    case "$(json_get "$out" reason)" in
      *"tell the user plainly"*) ;;
      *) oops "the last try does not ask the agent to tell the user" ;;
    esac
    hook stop
    expect_let_go "prompt id: $with_id, stop 4" "still fails after 3 tries"
    expect_calls 4 "prompt id: $with_id"
  done
}

test_stop_counts_again_on_a_new_turn() {
  for with_id in yes no; do
    new_project "$1/$with_id"
    active=false
    prompt=$([ "$with_id" = no ] || echo prompt1)
    hook start
    break_gate
    printf 'two\n' >"$proj/a.txt"
    for try in 1 2 3 4; do
      hook stop
      active=true
    done
    expect_let_go "prompt id: $with_id, stop $try" "still fails"
    active=false
    prompt=$([ "$with_id" = no ] || echo prompt2)
    printf 'three\n' >"$proj/a.txt"
    hook stop
    expect_held "prompt id: $with_id, next turn" 1
  done
}

# let_go: one turn whose check fails until the hook lets it end.
let_go() {
  active=false
  for try in 1 2 3 4; do
    hook stop
    active=true
  done
  expect_let_go "stop $try of $prompt" "still fails"
  active=false
}

test_stop_is_quiet_on_a_question_after_letting_go() {
  new_project "$1"
  hook start
  break_gate
  printf 'two\n' >"$proj/a.txt"
  let_go
  for prompt in prompt2 "" prompt3; do
    hook stop
    expect_quiet "a turn with no change, prompt id '$prompt'"
  done
  commit_all
  hook stop
  expect_quiet "the same files, now committed"
  expect_calls 4 "turns with no change after letting go"
}

test_stop_checks_the_old_failure_again_after_letting_go() {
  new_project "$1"
  # The template gate, failing while any file it is given holds "bad".
  # shellcheck disable=SC2016 # code for the copied gate
  sed 's/^  skip # FILL IN: lint$/  echo "given: $*"; for f in "$@"; do if grep -q "^bad" "$f"; then exit 1; fi; done/' \
    "$kit_root/templates/scripts/check.sh" >"$proj/scripts/check.sh"
  commit_all
  hook start
  printf 'bad\n' >"$proj/a.txt"
  commit_all
  let_go
  prompt=prompt2
  printf 'good\n' >"$proj/b.txt"
  for try in 1 2 3; do
    hook stop
    expect_held "a change after letting go, stop $try" "$try"
    case "$(json_get "$out" reason)" in
      *"given: a.txt b.txt"*) ;;
      *) oops "stop $try: the gate was not given both the old failing file and the new one" ;;
    esac
    active=true
  done
  printf 'good\n' >"$proj/a.txt"
  hook stop
  expect_quiet "the old failure, now fixed"
}

test_stop_keeps_the_count_after_a_pass_in_the_same_turn() {
  new_project "$1"
  hook start
  break_gate
  printf 'two\n' >"$proj/a.txt"
  hook stop
  active=true
  hook stop
  expect_held "second fail" 2
  rm "$box/broken"
  hook stop
  expect_quiet "a pass"
  break_gate
  printf 'three\n' >"$proj/a.txt"
  hook stop
  expect_held "a fail after a pass" 3
  hook stop
  expect_let_go "the next one" "still fails"
}

test_stop_lets_go_when_the_check_is_too_slow() {
  new_project "$1"
  hook start
  : >"$box/slow"
  printf 'two\n' >"$proj/a.txt"
  # The hook's clock jumps past the limit once the gate has started, and not
  # before, so a busy machine changes nothing. Bash reads BASH_ENV first, and
  # the gate reads it too, but its sleep is the plain one.
  cat >"$box/clock" <<'END'
sleep() {
  case "$0" in *stop-check.sh) if [ -s "$SLOW_GATE" ]; then SECONDS=61; fi ;; esac
  command sleep "$@"
}
END
  export DEVKIT_STOP_LIMIT=60 BASH_ENV="$box/clock" SLOW_GATE="$box/slow"
  hook stop
  expect_let_go "a slow check" "took longer than 60 seconds"
  kill -0 "$(cat "$box/slow")" 2>/dev/null && oops "a command the gate started still runs"
  hook stop
  expect_quiet "the same files again"
  expect_calls 1 "a slow check"
}

test_stop_lets_go_when_the_count_cannot_be_saved() {
  [ "$(id -u)" -ne 0 ] || return 0 # root can write anywhere
  new_project "$1"
  hook start
  break_gate
  printf 'two\n' >"$proj/a.txt"
  chmod 500 "$box/data/stop-check"
  hook stop
  chmod 700 "$box/data/stop-check"
  expect_let_go "no state" "could not save its state"
}

# ---------------------------------------------------------------------------
# The stop hook: the off switch
# ---------------------------------------------------------------------------

# switch [<word>...]: what /devkit:stop-check runs for this session.
switch() {
  out=$("$test_bash" "$kit_root/scripts/stop-check.sh" switch "$session" "$box/data" "$@" 2>&1)
  code=$?
}

expect_switch() { # expect_switch <state> <word>...: one line that names the state
  local want=$1
  shift
  switch "$@"
  [ "$code" -eq 0 ] || oops "switch '$*': exit code is $code, want 0"
  case "$out" in
    "devkit stop check: $want for this session"*) ;;
    *) oops "switch '$*': want '$want', got '$out'" ;;
  esac
  [ "$(printf '%s\n' "$out" | grep -c '')" = 1 ] || oops "switch '$*': more than one line"
}

# failing_change: a session that started well and then broke the check.
failing_change() {
  new_project "$1"
  hook start
  break_gate
  printf 'two\n' >"$proj/a.txt"
}

test_switch_off_is_quiet_with_a_failing_check() {
  failing_change "$1"
  expect_switch off off
  for prompt in prompt1 prompt2; do
    hook stop
    expect_quiet "switched off, $prompt"
  done
  expect_calls 0 "switched off"
}

test_switch_off_takes_no_snapshot() {
  failing_change "$1"
  expect_switch off off
  mkdir "$1/bin"
  printf '#!/bin/sh\necho "$*" >>"%s/git-calls"\nexec "%s" "$@"\n' "$1" "$(command -v git)" >"$1/bin/git"
  chmod +x "$1/bin/git"
  hook_path="$1/bin:$PATH"
  hook stop
  grep -q 'write-tree' "$1/git-calls" 2>/dev/null && oops "a snapshot was taken while off"
  expect_switch on on
  hook stop
  grep -q 'write-tree' "$1/git-calls" || oops "this test does not see snapshots"
}

test_switch_on_again_covers_work_done_while_off() {
  new_project "$1"
  start=$(git -C "$proj" rev-parse HEAD)
  hook start
  expect_switch off off
  break_gate
  printf 'two\n' >"$proj/a.txt"
  commit_all
  hook stop
  expect_quiet "switched off"
  expect_switch on on
  hook stop
  expect_held "work done while off" 1
  [ "$(cat "$box/calls")" = "--since $start" ] || oops "the gate got '$(cat "$box/calls")'"
}

test_switch_status_changes_nothing() {
  new_project "$1"
  expect_switch on status
  expect_switch on
  [ ! -e "$box/data" ] || oops "status wrote a file"
  expect_switch off off
  expect_switch off status
  expect_switch off
  expect_switch on on
  expect_switch on status
}

test_switch_leaves_other_sessions_alone() {
  failing_change "$1"
  expect_switch off off
  session=session2
  expect_switch on status
  rm "$box/broken"
  hook start
  break_gate
  printf 'three\n' >"$proj/a.txt"
  hook stop
  expect_held "another session in the same folder" 1
  session=session1
  hook stop
  expect_quiet "the session that is off"
}

test_switch_by_env_var() {
  export DEVKIT_STOP_CHECK=off
  failing_change "$1"
  expect_switch off status
  case "$out" in *DEVKIT_STOP_CHECK*) ;; *) oops "status does not say the env var did it" ;; esac
  hook stop
  expect_quiet "off by env var"
  expect_switch on on
  hook stop
  expect_held "the command beats the env var" 1
  unset DEVKIT_STOP_CHECK
  expect_switch off off
  export DEVKIT_STOP_CHECK=on
  hook stop
  expect_quiet "the command beats the env var, the other way"
}

test_switch_by_env_var_is_quiet_without_a_json_tool() {
  path_without "$1/bin" jq python3
  export DEVKIT_STOP_CHECK=off
  failing_change "$1"
  hook stop
  expect_quiet "off by env var, no JSON tool"
}

test_switch_survives_a_resume_and_a_compact() {
  failing_change "$1"
  expect_switch off off
  hook start
  hook stop
  expect_quiet "start was called again"
  # Back after more than 30 days, when old state files are cleaned up.
  touch -t 202001010000 "$box/data/stop-check/"*
  hook start
  expect_switch off status
  expect_switch on on
  hook stop
  expect_held "the first record is kept too" 1
}

test_switch_rejects_a_bad_word() {
  failing_change "$1"
  for words in of OFF "off now" "--help"; do
    # shellcheck disable=SC2086 # one or more words
    switch $words
    [ "$code" -eq 2 ] || oops "'$words': exit code is $code, want 2"
    case "$out" in *"off | on | status"*) ;; *) oops "'$words': no usage (got '$out')" ;; esac
  done
  hook stop
  expect_held "after bad words" 1
}

test_switch_says_when_it_cannot_switch() {
  new_project "$1"
  for session in "" "../../escape"; do
    switch off
    [ "$code" -ne 0 ] || oops "session '$session' was accepted"
  done
  session=session1
  out=$("$test_bash" "$kit_root/scripts/stop-check.sh" switch "$session" "" off 2>&1) &&
    oops "an empty data folder was accepted"
  printf 'x\n' >"$box/data"
  switch off
  [ "$code" -ne 0 ] || oops "a switch that could not be saved was reported as done"
  case "$out" in *"could not"*) ;; *) oops "no reason given (got '$out')" ;; esac
}

test_switch_is_never_offered_to_the_agent() {
  failing_change "$1"
  for try in 1 2 3; do
    hook stop
    expect_held "stop $try" "$try"
    case "$(json_get "$out" reason)" in
      *DEVKIT_STOP_CHECK* | *devkit:stop-check* | *switch* | *"turn it off"*)
        oops "the block message names the off switch" ;;
    esac
    active=true
  done
}

test_switch_does_not_touch_the_guard() {
  export DEVKIT_STOP_CHECK=off
  expect_blocked "/work/app/.env"
}

# ---------------------------------------------------------------------------
# The stop hook: state and input
# ---------------------------------------------------------------------------

test_stop_leaves_the_project_alone() {
  new_project "$1"
  printf 'dirty\n' >"$proj/b.txt"
  files() { (cd "$proj" && find . -type f -exec cksum {} + | LC_ALL=C sort); }
  before=$(files)
  hook start
  [ "$(files)" = "$before" ] || oops "session start changed a file in the project"
  printf 'two\n' >"$proj/a.txt"
  break_gate
  before=$(files)
  hook stop
  expect_held "a change" 1
  [ "$(files)" = "$before" ] || oops "the stop hook changed a file in the project"
  [ -z "$(find "$box/data" -type f ! -path '*/stop-check/session1')" ] || oops "more than one state file is left"
}

test_stop_keeps_the_first_record_on_resume_and_compact() {
  new_project "$1"
  hook start
  break_gate
  printf 'two\n' >"$proj/a.txt"
  hook start
  hook stop
  expect_held "a second start in the same session" 1
}

test_stop_keeps_sessions_apart() {
  new_project "$1"
  hook start
  break_gate
  printf 'two\n' >"$proj/a.txt"
  session=session2
  hook start
  hook stop
  expect_quiet "a session that started after the change"
  session=session1
  hook stop
  expect_held "the session that started before it" 1
}

test_stop_tells_the_user_when_it_cannot_read_its_input() {
  new_project "$1"
  for session in "" "../../escape"; do
    hook start
    expect_quiet "start with session '$session'"
    hook stop
    expect_let_go "session '$session'" "could not read its input"
  done
  [ ! -e "$box/data" ] || oops "state was written for a bad session id"
}

test_stop_works_with_python_only() {
  command -v python3 >/dev/null 2>&1 || return 0
  path_without "$1/bin" jq
  new_project "$1"
  hook start
  break_gate
  printf 'two\n' >"$proj/a.txt"
  hook stop
  expect_held "python only" 1
  active=true
  hook stop
  expect_held "python only" 2
}

test_stop_without_a_json_tool_lets_go_and_says_so() {
  path_without "$1/bin" jq python3
  new_project "$1"
  hook start
  expect_quiet "start without a JSON tool"
  break_gate
  printf 'two\n' >"$proj/a.txt"
  hook stop
  expect_let_go "no JSON tool" "jq and python3 are both missing"
  expect_calls 0 "no JSON tool"
}

# ---------------------------------------------------------------------------
# Runner
# ---------------------------------------------------------------------------

# shellcheck disable=SC2016 # the other bash fills it in
printf 'Testing the hooks with %s (%s)\n\n' "$test_bash" \
  "$("$test_bash" -c 'echo "bash $BASH_VERSION"')"

passed=0
failed=0
n=0
for t in $(declare -F | awk '{print $3}' | grep '^test_'); do
  n=$((n + 1))
  dir="$tmp_root/$n"
  mkdir -p "$dir"
  if report=$(
    fail=0
    "$t" "$dir"
    [ "$fail" -eq 0 ]
  ); then
    passed=$((passed + 1))
    printf 'ok    %s\n' "$t"
  else
    failed=$((failed + 1))
    printf 'FAIL  %s\n%s\n' "$t" "$report"
  fi
done

printf '\n%d passed, %d failed\n' "$passed" "$failed"
[ "$failed" -eq 0 ]
