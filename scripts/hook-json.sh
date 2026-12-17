#!/usr/bin/env bash
# scripts/hook-json.sh: reads and writes JSON for devkit's hook scripts.
# Sourced, not run. Uses jq, or python3 when jq is missing.

# json_tool: prints the tool to use. Returns 1 when there is none.
json_tool() {
  if command -v jq >/dev/null 2>&1; then
    printf 'jq'
  elif command -v python3 >/dev/null 2>&1; then
    printf 'python3'
  else
    return 1
  fi
}

# json_get <json> <path>: prints the value at a dotted path like
# tool_input.file_path, or nothing when it is missing or null.
# Returns not 0 when the JSON cannot be read.
json_get() {
  if [ "$(json_tool)" = jq ]; then
    printf '%s' "$1" | jq -r --arg path "$2" '
      getpath($path | split(".")) | if . == null then empty else tostring end' 2>/dev/null
  else
    printf '%s' "$1" | python3 -I -c '
import json, sys
value = json.loads(sys.stdin.buffer.read().decode("utf-8"))
for key in sys.argv[1].split("."):
    value = value.get(key) if value is not None else None
if value is not None:
    text = value if isinstance(value, str) else json.dumps(value)
    sys.stdout.buffer.write(text.encode("utf-8", "surrogateescape"))
' "$2" 2>/dev/null
  fi
}

# json_string <text>: prints the text as a JSON string, quotes included.
json_string() {
  if [ "$(json_tool)" = jq ]; then
    printf '%s' "$1" | jq -Rs .
  else
    printf '%s' "$1" | python3 -I -c '
import json, sys
print(json.dumps(sys.stdin.buffer.read().decode("utf-8", "replace")))'
  fi
}

# tell_user <text>: a message for the user. It decides nothing, so the
# agent's action goes on.
tell_user() {
  printf '{"systemMessage": %s}\n' "$(json_string "$1")"
}
