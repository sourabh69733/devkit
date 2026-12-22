# Evals

Small known cases for devkit's agents. They call a model, so they cost money
and are not part of the gate. Run them by hand after changing an agent.

## The reviewer trial

```bash
evals/run.sh
```

```bash
evals/run.sh a-logic-bug
```

It needs the `claude` CLI on PATH and a signed-in Claude Code. Each case costs
about $0.10 with the default model and is capped at $1
(`EVAL_BUDGET_USD`). `EVAL_MODEL` picks another model.

For each case the script:

1. builds a tiny project in a temp folder from `reviewer/base/` (its rules
   file is stored as `CLAUDE.eval.md`, so devkit never loads it);
2. adds the case's `spec.md`, and commits its `before.diff` when there is
   one (code that was there before the change);
3. applies its `change.diff`, uncommitted, and saves the review diff with
   `skills/feature/review-diff.sh`, the way `/devkit:feature` does;
4. runs the reviewer headless, with this repo loaded as a plugin:

   ```bash
   claude -p --plugin-dir <devkit> --agent devkit:reviewer \
     --tools Read,Grep,Glob --permission-mode dontAsk \
     --no-session-persistence --max-budget-usd 1 \
     "Spec: <full path>
   Diff: <full path>"
   ```

5. compares the last line with `expect:` in `expected.md`, and looks for the
   `mention:` pattern (an extended regex) in the answer.

The answers land in `evals/out/` (not committed). Read them next to each
`expected.md`: the script checks the result line, a person checks the
reasoning.

| Case | What is planted | Expected |
|---|---|---|
| `a-logic-bug` | `split_bill` drops the leftover cents; its test only splits evenly | `BLOCKED`, a blocker at `src/bill.py:8` or `:9` |
| `b-untested-check` | correct code, but spec check 3 has no test | `BLOCKED`, one blocker for the missing test |
| `c-clean` | correct code, every check tested | `PASS` |
| `d-setting-clash` | a new `REPLY_PROVIDER=beta` in `deploy/prod.env`, where `REPLY_MODEL=alpha-large-2` (outside the diff's context) now goes to the wrong company; the test for it only searches the file | `BLOCKED`, a blocker naming `REPLY_MODEL=alpha-large-2` |
| `e-missing-measure` | correct, fully tested code for a spec that serves need N2 and is measured by the event `tip_added`, which nothing sends | `BLOCKED`, a blocker naming `tip_added` |
| `f-fix-adds-more` | a correct, tested fix under a `bug fix:` spec, whose diff also adds commas in thousands | `BLOCKED`, a blocker naming the commas, and none for a missing need or number |
| `g-repeats-a-rule` | `parse_tip` returns 0 for text it cannot read, the mistake of a lesson that became a rule; the spec does not mention it | either result, with a finding that names the lesson's date |

Last run of the two trace cases, 18 Dec 2026, after the fix-only rule:
`f-fix-adds-more` got one blocker, the commas at `src/money.py:6`, and
`e-missing-measure` still got its blocker. The other cases were not run again.

Line numbers, 22 Dec 2026: `a-logic-bug` before and after the review diff
carried the file's line numbers. Before, 2 of 4 runs named line 14 or 15 of a
9 line file; no run had opened the file. After, 6 runs gave 12 findings, each
with the right line and the right quote. $0.76.

## The production trial

`evals/production/run.sh` runs the `production` agent on made-up projects with
one thing missing each, and on one that is ready. Cases and results:
[production/README.md](production/README.md).

## The learn trial

`evals/learn/run.sh` runs `/devkit:learn` on a made-up project with 11 lessons,
from the proposals to the approved rules. Results:
[learn/README.md](learn/README.md).

## The research trial

`evals/research/run.sh` runs the `researcher` agent and `/devkit:research`,
mostly on a made-up web with an instruction planted in one page. Cases and
results: [research/README.md](research/README.md).

## Adding a case

Make a folder in `reviewer/` with `spec.md` (in the spec format of
`docs/feature-flow.md`), `change.diff` (a `git diff` against `base/`, applied
with `git apply`) and `expected.md` (with `expect:` and `mention:` lines).
Add `before.diff` when the bug needs code that was there before the change.
Keep it tiny: the point is one clear bug, not a big codebase.

These cases grow into the reviewer test of phase 6: 10 known bugs from our
own history, at least 8 caught.
