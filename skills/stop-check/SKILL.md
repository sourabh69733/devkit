---
name: stop-check
description: Turns devkit's stop hook off or on for this session only, or says which it is now. The stop hook runs the project's fast check when a turn ends. Only the user may switch it. Typed as /devkit:stop-check off, on or status.
argument-hint: "[off | on | status]"
allowed-tools: Bash("${CLAUDE_PLUGIN_ROOT}/scripts/stop-check.sh" switch *)
disable-model-invocation: true
---

# /devkit:stop-check

The user typed this command, and it has already run. Its answer:

!`"${CLAUDE_PLUGIN_ROOT}/scripts/stop-check.sh" switch "${CLAUDE_SESSION_ID}" "${CLAUDE_PLUGIN_DATA}" $ARGUMENTS`

Tell the user in one line what the state is now, from that answer. If there
is no line that starts with "devkit stop check:", say that nothing was
switched, and why. Do nothing else.

Only the user may switch it, by typing this command. Never run the switch
yourself, never edit its files, and never suggest turning it off to get past
a failing check.
