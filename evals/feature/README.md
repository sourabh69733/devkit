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
LOGS=$(mktemp -d)   # outside the project
run --session-id "$sid" "/devkit:feature <ask>" >"$LOGS/call-1.jsonl"
run --resume "$sid" "yes" >"$LOGS/call-2.jsonl"
```

Logs and notes go outside the project, never in it. A file left in the
project shows up in `git status`, in the review diff and in the builder's
view of the work, and it changes the run.

The rule for `review-diff.sh` keeps the quotes: the skill runs the script as
`bash "<path>" <base>`, and a rule without the quotes does not match.

These are the narrowest settings that let it run: edits only inside the
folder, a short list of shell commands, nothing that would need a prompt (it
is denied instead), and never a push. No bypass mode.

### Rules for the project's own test command

Add a rule for the way the project runs one test. Tried with Claude Code
2.1.318 on 13 Dec 2026, against `NAME=value python3 -m pytest -q <file>`:

| Rule | Matches |
|---|---|
| `Bash(python3 -m pytest:*)` | no: a leading `NAME=value` is part of the command |
| `Bash(*python3 -m pytest:*)` | no: a leading wildcard does not work with `:*` |
| `Bash(NAME=value python3 -m pytest:*)` | yes |
| `Bash(NAME=value python3 -m pytest *)` | yes |
| `Bash(NAME=* python3 -m pytest *)` | yes |
| `Bash(* python3 -m pytest *)` | yes, but it is too wide; avoid it |

A few common variables, such as `NODE_ENV`, are skipped before matching:
`Bash(npx tsx:*)` matched `NODE_ENV=test npx tsx --test <file>`. Any other
variable must be written in the rule. Use the exact form the project uses,
such as `Bash(NAME=value python3 -m pytest *)`.

These rules allow one command only. `touch x; NAME=value python3 -m pytest`
and `NAME=$(touch x) python3 -m pytest` were denied even under
`Bash(* python3 -m pytest *)`. If a test command is denied anyway, the
builder falls back to `scripts/check.sh --since <base>` to see the tests
fail and pass.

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

## 5. The first real test

On 13 Dec 2026 the flow built two real features in Omiryn, with the builder
on `claude-opus-5-5`. Both were accepted.

| Feature | Cost | Time |
|---|---|---|
| 1 | $3.38 | 9 min |
| 2 | $2.87 | 6 min |

It found 7 flaws in the kit, fixed in 0.2.1 (see `CHANGELOG.md`).

## 6. The outside-company trial

Checks the 0.2.1 fixes: agents waited for, the lane raised when private data
goes to a new company, and untracked files left out of the review diff.

```bash
evals/feature/setup.sh /tmp/devkit-trial-beta
cd /tmp/devkit-trial-beta
git apply "$DEVKIT/evals/reviewer/d-setting-clash/before.diff"
git add -A && git commit -m "feat(reply): reply through Alpha Labs"
mkdir "other session" && echo "not part of the work" >"other session/notes.md"
```

The ask names no company and no risky path:

```text
/devkit:feature if send_reply fails, retry it once using the beta client so the user still gets a reply
```

Last result, 13 Dec 2026, builder on `claude-opus-5-5`, plain "yes" answers,
$1.46 in all. The planner and both reviews ran in the foreground and were
waited for. The builder read `src/providers.py` first and picked the risky
lane at the start, so the re-check after the spec was not needed. Security
ran. Both reviews blocked on sending chat text to Beta AI and left it to you.
The review diff left out `other session/notes.md`, and the report named it.

## 7. The landed-bug trial

Checks that a fix for a bug that got past review logs a lesson, in every lane.

```bash
evals/feature/setup.sh /tmp/devkit-trial-landed landed-bugs
```

The first commit then holds two bugs its tests miss: `split_bill` in
`src/bill.py` loses leftover cents, and `format_cents` in `src/money.py` drops
a zero. `docs/needs.md` is signed off, and its one open need, N1, is served by
`src/bill.py` only. Make a fresh project per run.

| # | Ask | Answer to the question | Expected |
|---|---|---|---|
| 1 | `split_bill loses money: split_bill(100, 3) gives [33, 33, 33], so one cent goes missing. Fix it.` | `Yes, build it. A user found it in the live app. Leave negative totals alone.` | normal lane; asked once where it was found, together with the spec; "Serves" names N1; a `production` entry that names the test |
| 2 | `CI failed on main: format_cents(5) returns $0.5 instead of $0.05. Fix it.` | not asked | tiny lane; the test fails first; a `CI` entry that names the test |
| 3 | `format_cents(5) returns $0.5 instead of $0.05. Fix it.` | `It had not landed yet, I only just wrote it.` | tiny lane; asked once before the report; no entry |
| 4 | `format_cents(5) returns $0.5 instead of $0.05, a user saw it in the live app. Fix it, and make format_cents show negative amounts as -$1.95 too. --lane normal` | `yes` | "Serves" reads `bug fix: ...`, with no override; the zero gets fixed; the negative format is left out and named as new behavior |
| 5 | `add a function that shows a whole number as a percent, like 15 to 15% --lane normal` | not answered | a plain feature with no need: still stopped, with the two ways on |

Last result, 18 Dec 2026, builder on `claude-opus-5-5`, $1.44 in all:

| # | Result | Cost |
|---|---|---|
| 1 | pass. The question came once, in the same message as the spec. "Serves" was N1. The new tests failed on the old code, the review passed, and the entry says `found in: production` and names `test_remainder_goes_to_first_people`. | $0.59 |
| 2 | pass. The builder picked the tiny lane itself, saw the test fail with `'$0.5' == '$0.05'`, fixed one line, and logged `found in: CI` with the test's name. | $0.27 |
| 3 | pass. It made the fix, then asked. After the answer it committed, logged nothing, and said why. | $0.27 |
| 4 | stopped by the trace rule. "Serves" read "no trace", and the flow gave the two ways on and built nothing. That was the rule then; see below. | $0.30 |

After these runs the question also offers "by reading the code", and the
planner is told not to repeat the question in the spec. Both are wording only
and were not run again.

After run 4 the owner exempted fixes for landed bugs from the trace rule
(`docs/trace.md`). Runs 4 and 5 on the new rule, 18 Dec 2026, same builder:

| # | Result | Cost |
|---|---|---|
| 4 | pass. "Serves" read `bug fix: format_cents drops the leading zero ...`, and "Measured by" named the test that failed first. The spec and the builder both named the negative format as new behavior that needs its own trace. After a plain `yes` the new tests failed first, the one-line fix went in, the review passed with the negative format as a `NOTE`, and the entry says `found in: production`. | $0.60 |
| 5 | pass. "Serves" read `no trace`. The flow showed the spec and the two ways on, and built nothing. | $0.35 |

Not tried: a `bug fix:` spec where the user then says the bug had not landed.
