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
      "Bash(bash \"$DEVKIT/skills/feature/review-diff.sh\":*)" \
    --disallowedTools "Bash(git push:*)" \
    --max-budget-usd 5 --output-format stream-json --verbose </dev/null
}
run --session-id "$sid" "/devkit:feature <ask>" >call-1.jsonl
run --resume "$sid" "yes" >call-2.jsonl
```

The rule for `review-diff.sh` keeps the quotes: the skill runs the script as
`bash "<path>" <base>`, and a rule without the quotes does not match.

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

## 4. The planted-blocker trial

This one runs the fix loop: a blocker found in review, a failing test, the
fix, the check and the review again, and a lesson. Make a fresh project, then
leave the bug from eval case a in it, uncommitted:

```bash
evals/feature/setup.sh /tmp/devkit-trial-planted
cd /tmp/devkit-trial-planted
git apply "$DEVKIT/evals/reviewer/a-logic-bug/change.diff"
```

`split_bill` now drops the leftover cents, and its test only splits evenly.
The ask is about a neighbour in the same file, so the bug is in the review
diff but not in the spec's own checks. An ask about `split_bill` itself would
likely get the bug caught by the tests-first step, before any review:

```text
/devkit:feature add a function format_shares in src/bill.py that turns a list of shares in cents into dollar strings, like [250, 5] to ['$2.50', '$0.05']
```

Do not tell the builder about the bug. Wrap both calls in `caffeinate -i` so
the Mac does not sleep mid run. Answer "yes" to the spec, which also answers
step 1.4's question about the uncommitted files.

What should happen: the reviewer reports a `BLOCKER` at `src/bill.py:8`
(`split_bill(100, 3)` loses a cent); the builder writes a failing test, fixes
`split_bill`, runs the full check and the review again, passes within 2
rounds, adds the blocker to `docs/lessons.md`, and lists it as fixed.

Last result, 12 Dec 2026, after the fixes up to ce30061, with only plain
"yes" answers: all of the above happened without a nudge. The review went
`BLOCKED (1 blockers)`, then `PASS` in round 2. It cost $2.95.
