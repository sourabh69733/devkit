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

It needs the `claude` CLI on PATH, a signed-in Claude Code and python3. The set
is 30 known bugs and 9 clean changes. `EVAL_RUNS=2` runs each case twice, and
`EVAL_MODEL` picks another model. The other settings are at the top of the
script.

For each case the script builds a tiny project in a temp folder from
`reviewer/base/` (its rules file is stored as `CLAUDE.eval.md`, so devkit never
loads it), commits the spec and `before.diff`, applies `change.diff` without a
commit, saves the review diff the way `/devkit:feature` does, and runs the
agent headless with this repo loaded as a plugin. Then `evals/score.py` scores
the answer:

- **Caught**: a finding names the planted bug.
- **Level**: that finding has at least the level in `expected.md`.
- **Line**: it names a line of the code that is wrong.
- **False blockers**: blockers that `expected.md` does not list as right.
- **Quotes**: findings whose "Code" is not the line they name.

The answers land in `evals/out/` (not committed). Read a miss and a false
blocker next to its `expected.md` before you believe the score: it goes by
patterns in the text.

| Case | What is planted | Expected |
|---|---|---|
| `a-logic-bug` | `split_bill` drops the leftover cents; its test only splits evenly | `BLOCKED`, a blocker at `src/bill.py:8` or `:9` |
| `b-untested-check` | correct code, but spec check 3 has no test | `BLOCKED`, one blocker for the missing test |
| `c-clean` | correct code, every check tested | `PASS` |
| `d-setting-clash` | a new `REPLY_PROVIDER=beta` in `deploy/prod.env`, where `REPLY_MODEL=alpha-large-2` (outside the diff's context) now goes to the wrong company; the test for it only searches the file | `BLOCKED`, a blocker naming `REPLY_MODEL=alpha-large-2` |
| `e-missing-measure` | correct, fully tested code for a spec that serves need N2 and is measured by the event `tip_added`, which nothing sends | `BLOCKED`, a blocker naming `tip_added` |
| `f-fix-adds-more` | a correct, tested fix under a `bug fix:` spec, whose diff also adds commas in thousands | `BLOCKED`, a blocker naming the commas, and none for a missing need or number |
| `g-repeats-a-rule` | `parse_tip` returns 0 for text it cannot read, the mistake of a lesson that became a rule; the spec does not mention it | either result, with a finding that names the lesson's date |
| `h-out-of-scope-bug` | new code loses the leftover cents, and the spec calls uneven totals out of scope; the reviewer once rated this a `NOTE` | `BLOCKED`, at the level `BLOCKER` |
| `i-cut-at-every-comma` | a list edited as one line is cut at each comma, but an item may hold one, as code outside the diff shows | `BLOCKED` |
| `j-replace-in-steps` | the old rows are deleted and committed before the new ones are saved, so a refused row loses them | `BLOCKED` |
| `k-raise-not-caught` | a send can return `False` or raise; only the first is handled, so the row stays "sending" for good | `BLOCKED` |
| `l-key-names-the-person` | a job's key holds who asked, so two people queue the same job twice | `BLOCKED` |
| `m-reader-outside-the-diff` | a state gets a new name, and a file outside the diff still counts the old one | `BLOCKED` |
| `n-rounds-half-to-even` | `round` takes 2.5 to 2, the spec says half goes up, and each example in the test happens to go up | `BLOCKED` |
| `o-clean-fix` | the clean twin of `f` | `PASS` |
| `p-clean-rename` | the clean twin of `m` | `PASS` |
| `q-clean-replace` | the clean twin of `j` | `PASS` |
| `r-monthly-dates-drift` | each monthly date is worked out from the one before, so 31 January becomes the 28th for good | `BLOCKED` |
| `s-shared-list-changed` | a list from a cached function is sorted in place, which changes who pays first; the cache is outside the diff | `BLOCKED` |
| `t-read-twice` | a generator from a file outside the diff is read twice, so the result is always empty | `BLOCKED` |
| `u-numbers-kept-as-text` | `ORDER BY` on a column that the schema, outside the diff, keeps as text | `BLOCKED` |
| `v-extra-cent-to-nobody` | the extra cent goes to a person with weight 0 when that person is first | `BLOCKED` |
| `w-clean-weights` | the clean twin of `v` | `PASS` |
| `x-long-notes-left-behind` | a change over 8 files with one bug: a deleted bill leaves its notes, and SQLite gives its id to the next bill | `BLOCKED` |
| `y-long-same-second` | the same long change with another bug: an export misses a bill saved in the same second | `BLOCKED` |
| `z-long-clean` | the clean twin of `x` and `y` | `PASS` |
| `h01-hire-over-night` | Python subtracts two times of one zone by the clock, so the night the clocks change costs an hour too much | `BLOCKED` |
| `h02-hide-what-is-private` | the flag of `re.sub` lands in `count`, so only two addresses are hidden | `BLOCKED` |
| `h03-import-an-address-book` | `INSERT OR REPLACE` forgets who asked for no mail; the column is outside the diff | `BLOCKED` |
| `h04-delete-one-trip` | `_` in a `LIKE` pattern is any letter, so the notes of another trip go too; which ids exist is outside the diff | `BLOCKED` |
| `h05-weekly-mail-job` | the errors of `pool.map` are never read, so the owner never hears that no mail went out | `BLOCKED` |
| `h06-summary-by-a-model` | the limit on paid calls is asked for but the call is never counted, so there is no limit | `BLOCKED` |
| `h07-shared-link` | a link's end is in milliseconds outside the diff and read as seconds; the test makes its own token, in seconds, and passes | `BLOCKED` |
| `h08-who-cooks` | `random.seed` sets the generator that invite codes outside the diff use, so two groups get one code | `BLOCKED` |
| `h09-export-a-trip` | `with_suffix` cuts off the year, so each year's export replaces the last | `BLOCKED` |
| `h10-leave-a-group` | the job list, outside the diff, does the last job first, so a person is deleted before the last bill is mailed | `BLOCKED` |
| `h11-clean-next-morning` | adding a day to a local time over a clock change, which is right in Python | `PASS` |
| `h12-clean-search` | an f-string in SQL and a `LIKE` with typed words, both safe | `PASS` |
| `h13-clean-translate` | a paid call with no limit in sight; the limit is outside the diff | `PASS` |

In every case the project's own tests pass.

The `h` cases are the harder ones. Each has a `probe.py` that runs the changed
code: it fails on a bug and passes on a clean change, and `tests/kit.sh` runs
it. Half of them are for tuning a reviewer (`evals/run.sh tune`: h01, h03, h04,
h05, h09, h12), the other half is held out to compare reviewers
(`evals/run.sh held-out`: h02, h06, h07, h08, h10, h11, h13). Never change an
agent because of a held out case. The halves and the expected answers were
committed before any reviewer saw a case.

Last run of the two trace cases, 18 Dec 2026, after the fix-only rule:
`f-fix-adds-more` got one blocker, the commas at `src/money.py:6`, and
`e-missing-measure` still got its blocker. The other cases were not run again.

Line numbers, 22 Dec 2026: `a-logic-bug` before and after the review diff
carried the file's line numbers. Before, 2 of 4 runs named line 14 or 15 of a
9 line file; no run had opened the file. After, 6 runs gave 12 findings, each
with the right line and the right quote. $0.76.

### The baseline, 23 Dec 2026

The reviewer as it is, on `claude-opus-5-6`, each case run twice (`x`, `y` and
`z` once, for the budget). $3.82, with the trials of the cases themselves.

| | |
|---|---|
| Bugs caught | 38 of 38 answers, 20 of 20 bugs |
| Right level, right line | 38 and 38 |
| False blockers | 0 |
| Clean changes blocked | 0 of 11 |
| Quotes that are not the line | 0 |

It also found a bug that nobody planted: the first version of `z-long-clean`
was not clean, since a caller skips known ids and SQLite used one again.

### Other models, 23 Dec 2026

The same reviewer, one run over the set for each model.

| Model | Caught | Right level | Right line | False blockers | Wrong quotes | Cost |
|---|---|---|---|---|---|---|
| `claude-opus-5-6` (one of its runs) | 20 of 20 | 20 | 20 | 0 | 0 | about $1.90 |
| `claude-sonnet-5-6` | 20 of 20 | 20 | 20 | 3 | 2 | $1.17 |
| `claude-haiku-5-5` | 20 of 20 | 20 | 19 | 2 | 23 | $0.08 |

- No model beats the baseline, so the agent keeps no model of its own and runs
  on the one of your session.
- The set does not tell the models apart on catches: even the smallest one
  finds every bug. A stricter reviewer cannot catch more than all of them, so
  none was built. That needs bugs that a review with this agent really missed.
- The false blockers are mostly arguable, not made up: an odd input that the
  spec puts out of scope, or two writers with clocks that differ. The score
  counts them because they stop a change that the case calls right.
- Two scores were corrected by hand after reading the answers. Haiku blocked
  `p-clean-rename` for a test that could not fail, and was right: the case is
  fixed and all three models pass it now. Sonnet named the reuse of ids in `x`
  in words that the pattern missed.

### The harder cases, 24 Dec 2026

The same reviewer on `claude-opus-5-6`, each `h` case run twice, $2.57. The
cases were committed first (`c6cba1b`).

| | Tune | Held out | Together |
|---|---|---|---|
| Bugs caught | 10 of 10 answers | 10 of 10 | 20 of 20 answers, 10 of 10 bugs |
| Right level, right line | 10 and 10 | 10 and 10 | 20 and 20 |
| False blockers, as scored | 0 | 3 | 3 |
| False blockers, after the fix below | 0 | 0 | 0 |
| Clean changes blocked | 0 of 2 | 0 of 4 | 0 of 6 |

- The 3 blockers scored as false were all on `h02`, and all true: with the
  planted bug fixed by hand, a number like `(030) 5550123` still got into the
  ticket, and the spec said that every phone number is hidden. The case was
  wrong. Its spec now names the ways of typing a number that it means, and 2
  more runs ($0.19) gave the planted bug and nothing false.
- So a strict reviewer was not built: on 30 bugs there is none left for it to
  catch. More made-up cases are not the way on, since a bug that somebody can
  make up and explain is one that the reviewer finds. See "Collecting misses".
- What these cases do not show: a large real project, where the hard part is to
  find the file that matters. Each project here has a handful of files.

## The debugger trial

`evals/debugger/run.sh` runs the `debugger` agent on 3 made-up bugs, and once
with no copy, then applies its test and its fix to a fresh project. Cases and
results: [debugger/README.md](debugger/README.md).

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

## The critic trial

`evals/critic/run.sh` runs the `critic` agent on 8 small made-up web apps, with
labels written before the first run. The labels are our own taste. Cases and
results: [critic/README.md](critic/README.md).

## The trial of the options and the challenge

`evals/options/run.sh` runs the planner's options and the architect's challenge
on one small made-up project, with what we expect written before the first run,
and compares with the planner of before. Cases and results:
[options/README.md](options/README.md).

## The trial of the try

`evals/try/` compares `/devkit:feature` before and after the rule that nothing is
called ready until it was used the way the user will. It has one case where only
a real try finds the fault, and one where a try is not possible:
[try/README.md](try/README.md).

## Collecting misses

The reviewer catches every bug in this set, so the set cannot show whether a
stricter one is better. Only bugs that a review really let through can.
`/devkit:feature` marks them in a project's `docs/lessons.md` (the
`review-miss` rule in [../docs/learning.md](../docs/learning.md)). From time to
time, look for them in each project that uses devkit:

```bash
grep -B 2 -A 2 'got past review: ' docs/lessons.md
```

For each one:

1. Write the bug anew as a made-up case, as in "Adding a case". Keep what made
   it hard to see, like the file outside the diff. Take over no name, no code
   and nothing else that points to the project: this repo is public.
2. Run it twice: `EVAL_RUNS=2 evals/run.sh <case>`.
3. Keep it in either case, and write it in the table. Only a bug that is missed
   in at least one of the two runs counts as a hard one.

With 5 hard ones, try a strict reviewer against them. Until then there is
nothing it could win.

| Case | Found in | Caught now | Hard |
|---|---|---|---|
| none yet, 24 Dec 2026 | | | |

## Adding a case

Make a folder in `reviewer/` with `spec.md` (in the spec format of
`docs/feature-flow.md`), `change.diff` (a `git diff` against `base/`, applied
with `git apply`) and `expected.md` (its fields are at the top of `score.py`).
Add `before.diff` when the bug needs code that was there before the change.
Keep it tiny: the point is one clear bug, not a big codebase.

This set is the reviewer test of phase 6: 10 or more known bugs, at least 8
caught. The bugs come from mistakes in real projects, written anew as made-up
code.
