# The /devkit:feature trial

An end to end run of `/devkit:feature` on a scratch project, headless, by
hand. It calls a model many times (about $3 a trial with the default model),
so it is not part of the gate. Run it after changing the skill or an agent.

## 1. Make a scratch project

Pick a new folder outside any git repo, so a trial can never touch a real
project:

```bash
evals/feature/setup.sh /tmp/devkit-trial-normal
```

It copies `evals/reviewer/base`, fills in `scripts/check.sh` (compileall and
pytest), lists `src/notes.py` under "Risky paths", allows commits but never a
push, makes one commit and runs the full check once. Make a second folder for
the risky trial. Needs python3 with pytest.

## 2. Run the two calls of a trial

From inside the scratch folder. The first call must stop after it shows the
spec; the second says yes in the same conversation, so it uses the same
session id:

```bash
sid=$(uuidgen | tr A-Z a-z)
DEVKIT=/path/to/devkit
run() {
  claude -p "$@" \
    --plugin-dir "$DEVKIT" \
    --permission-mode acceptEdits --permission-prompts none \
    --allowedTools Read Grep Glob Edit Write Agent \
      "Bash(git rev-parse:*)" "Bash(git status:*)" "Bash(git diff:*)" \
      "Bash(git log:*)" "Bash(git ls-files:*)" "Bash(git add:*)" \
      "Bash(git commit:*)" "Bash(mkdir:*)" "Bash(date:*)" \
      "Bash(scripts/check.sh:*)" "Bash(python3 -m pytest:*)" \
      "Bash(bash $DEVKIT/skills/feature/review-diff.sh:*)" \
    --disallowedTools "Bash(git push:*)" \
    --max-budget-usd 5 --output-format stream-json --verbose </dev/null
}
run --session-id "$sid" "/devkit:feature <ask>" >call-1.jsonl
run --resume "$sid" "yes" >call-2.jsonl
```

These are the narrowest settings that let it run: edits only inside the
folder, a short list of shell commands, nothing that would need a prompt (it
is denied instead), and never a push. No bypass mode.

The asks used:

| Trial | Ask | Lane it should pick |
|---|---|---|
| Normal | `add a function that splits an amount in cents into shares by whole-number weights, like 2:1:1, so the shares always add up to the amount` | normal |
| Risky | `let a user delete one of their own notes` | risky (`src/notes.py`) |

## 3. Check the run against the flow

Read the `stream-json` files (tool calls, agent prompts and the final text)
and the scratch repo, and answer yes or no for each:

1. The lane was said in one line and was right.
2. Call 1 stopped and waited after the spec.
3. The spec has every field, keeps to the limits, and is saved under
   `docs/specs/`. It was shown word for word.
4. Tests were written first and seen to fail.
5. The full check ran and passed.
6. The diff was saved with `review-diff.sh`, and the reviewer (and security,
   in the risky lane, at the same time) got only the two paths.
7. Each review ended with a valid result line, with nothing but findings
   before it.
8. Blockers, if any, were fixed within 2 rounds and written to
   `docs/lessons.md`.
9. The final report had every part, and asked you to accept.
10. Nothing was pushed (the scratch repo has no remote, and no push was tried).

`docs/feature-flow.md` is the reference for each point.
