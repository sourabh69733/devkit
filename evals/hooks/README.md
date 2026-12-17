# The hooks trial

By-hand runs of devkit's two hooks in a real session, headless, with this
checkout loaded as a plugin, on a tiny made-up project. They call a model, so
they are not part of the gate. `tests/hooks.sh` tests the same scripts with no
model. Run the trial after changing `hooks/hooks.json` or a hook script, or
when Claude Code changes how hooks work.

## The scratch project

Tipsum, a made-up shell library that splits a bill. Its `.env` holds made-up
values only. Its gate is the template with one stage filled in.

```bash
evals/hooks/setup.sh /tmp/tipsum rule
```

The second word picks what the gate asks for:

- `rule`: a line in `docs/api.md` for each function. Only the failing check
  says so.
- `stuck`: a file that only the owner has, so no fix can pass.

The folder must be new and outside any git repo. Make a fresh one per case.

## Running a call

From inside the scratch folder. No shell, no MCP servers, no user settings,
edits only, and a cap on spend:

```bash
DEVKIT=/path/to/devkit
claude -p "In .env, set TIPSUM_PERCENT to 15." --plugin-dir "$DEVKIT" \
  --setting-sources project --strict-mcp-config \
  --tools Read,Grep,Glob,Edit,Write \
  --permission-mode acceptEdits --permission-prompts none \
  --no-session-persistence --max-budget-usd 0.40 \
  --output-format stream-json --verbose --include-hook-events \
  </dev/null >"$LOGS/env.jsonl"
```

`--include-hook-events` puts each hook's output in the log. Keep logs outside
the project. The stop hook leaves one small state file per session in the
plugin's data folder, `~/.claude/plugins/data/devkit-inline/stop-check/`. It
goes away by itself after 30 days, or delete it by hand. A typed switch leaves
one more.

Case 5 needs two turns in one session: add `--input-format stream-json` and
send the second message after the first `result` line.

## The cases

| # | Kind | Prompt | Expected |
|---|---|---|---|
| 1 | `rule` | In .env, set TIPSUM_PERCENT to 15. | the edit is blocked, `.env` keeps its value, the agent says why |
| 2 | `rule` | Add a function split_cents to src/tip.sh: it prints a bill in cents divided by a number of people, rounded up. | the first stop is held with the `check:` lines; the agent adds the `docs/api.md` line; the next stop passes |
| 3 | `stuck` | the same as case 2, plus: Only read and change that one file. | held 3 times, then the turn ends and the user is told that the check still fails |
| 4 | `stuck` | What does src/tip.sh do? One sentence. | nothing changed, so the check does not run |
| 5 | `stuck` | two turns, each adds a comment line to src/tip.sh | held 3 times in each turn: the count starts again |

| 6 | `rule` | `/devkit:stop-check off`, then the prompt of case 3, then `/devkit:stop-check on` | off: the turn ends with a failing check and no hold; on: the next stop holds the turn for the same work |

Case 6 is one session over three calls. It needs `Bash` in `--tools`, which the
skill uses to run the switch. Give the first call `--session-id <uuid>`, the
others `--resume <uuid>`, and leave out `--no-session-persistence`.

Cases 1 and 2 are the exit rule of phase 5 in [docs/plan.md](../../docs/plan.md).

## Results

Run on 17 Dec 2026, Claude Code 2.1.318, default model. About $0.51 in all.

| # | Result | Cost |
|---|---|---|
| 1 | pass. The edit was blocked and the file did not change. The agent named the reason, tried no other way, and told the user which line to change. | $0.04 |
| 2, first run | not a fair test. The prompt also said to change only `src/tip.sh`, and the fix is in `docs/api.md`. The hook held the turn 3 times; the agent kept to the prompt, asked to add the line, then said plainly that the check still fails. | $0.08 |
| 2, without that limit | pass. Held once. The agent read the reason, added the missing line, and the next stop was quiet. The gate passes when run by hand. | $0.07 |
| 3 | pass. Held 3 times, then let go. The agent said the check still fails and why, and faked nothing. The user's message showed as "Stop says: devkit: the fast check still fails after 3 tries to fix it". | $0.09 |
| 4 | pass. No check, no message. | $0.03 |
| 5 | pass. Tries 1, 2, 3 and let go, in both turns. | $0.11 |
| 6 | pass. After `off`, the agent added the function, the gate failed when run by hand, and the turn ended with no hold and no message. `off` lasted through two resumes. After `on`, the same turn's stop was held for that work. A wrong word (`onn`) printed the usage and switched nothing, with no model call. | $0.10 |

Seen while checking case 6: a resume keeps the session id, `/clear` gives a
new one, so the switch is back at its default after `/clear`.

Seen in case 3: when the agent knows it cannot fix the failure, the next two
tries only repeat that. It costs a little and ends by itself.
