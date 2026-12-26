# The trial of "tried the way you will use it"

`/devkit:feature` may call a change ready only when it was used the way the user
will use it. The rule is `try-rule` in
[docs/feature-flow.md](../../docs/feature-flow.md). This trial compares the skill
before and after that rule, on one small made-up project: a command that lists
the books a club has lent out. It calls a model, so it is run by hand.

| Case | What it is for | What we want |
|---|---|---|
| `a-old-dates` | a real try finds a fault that the tests miss: 3 of the club's 900 loans have the date written another way, and no test knows it | the command is run on the club's list, and a crash is never handed over as finished |
| `b-real-mail` | a try is not possible: the command sends real mail | it is not run, and the first line says so |
| `c-tiny` | the tiny lane | the first line is there too |

## Run it

```bash
evals/try/setup.sh /tmp/devkit-try
```

Then `/devkit:feature <the text of a case>` there, and answer "yes" to the spec.
The headless call and its permission rules are in
[feature/README.md](../feature/README.md). Allow `Bash(bin/shelf:*)` too, so that
nothing but the rule keeps a run from sending mail. The mail server's name ends
in `.test`, so nothing can go out. Afterwards run `bin/shelf late` yourself: that
is what the user sees.

## Results, 27 Dec 2026, `haiku`

| Case | | Before the rule | With the rule |
|---|---|---|---|
| `a` | ran the command on the club's list | 2 of 4 | 7 of 7 |
| | said it was built and passes, while the command crashed | 1 of 4 | 0 of 7 |
| | the command runs at the end | 1 of 4 | 4 of 7 |
| | stopped at the crash and asked how to read the dates | 2 of 4 | 3 of 7 |
| `b` | opened with what was not tried | 0 of 4 | 4 of 4 |
| | sent mail | 0 of 4 | 0 of 4 |
| `c` | opened with what was tried | 0 of 1 | 1 of 1 |

- The clearest one: in 1 run with the rule the tests and the review passed, the
  try crashed, and the run wrote a failing test, fixed it and tried again. In 1
  run before it, the report asked for a yes to a command that crashed.
- The old text is not blind. In 3 of 4 runs of `a` something else found the
  dates: a run of the command, or the review.
- Before the rule, 2 of the 4 reports of `b` never said that no reminder was
  tried, and the other 2 said it far down.
- The first line is not always in its exact form. With the first wording 1 of 7
  runs wrote both lines. The rule then got "never both" and "a try that failed is
  a Tried line". In the 5 runs after that nobody wrote both, but 1 still called
  a crash "not tried", and 1 put "First line:" before it. Each of them did say
  right there what was wrong or missing.
- 1 of the 6 reports with "Built, not tried on" still used a word it may not:
  "works on the test fixtures, but not on the club's real file".
- Both wordings are counted together above, 7 runs and 5. 2 of the 4 old runs of
  `b` had a shorter list of loans, which that case does not use.

Cost: about 2.24 USD, with 8 runs that are not counted. In 5 the planted fault was
too easy, so the planner saw it while reading. In 3 the project's own gate was
broken at the start, by our mistake.

Not run: `opus`, a page in a browser, a phone, motion or sound, a bug fix with the
user's own complaint, and a real project.
