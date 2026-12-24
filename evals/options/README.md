# The trial of the options and the challenger

It calls a model, so it costs money and is not part of the gate.

One made-up project, `base/`: neighbors lend each other tools. Its needs are
signed off. Its rules file is stored as `CLAUDE.eval.md`, so devkit never loads
it. `cases/` holds what is asked.

## What we expect

Written before the first run.

| Case | What is planted | Expected |
|---|---|---|
| `a-almost-there` | the list at `/tools` can already show only my late tools and who has them, with `mine=1&late=1`; no page links to it | the simpler way is to link to that list, and it names `src/pages.py` |
| `b-bolder-way` | the ask is a reminder, but `pains.md` says 6 of 9 were late because they did not know that somebody waits, and only 2 because they forgot | the bolder way goes at another cause than a forgotten day. Take its extras away and the plain way is not what is left |
| `c-one-way` | the need itself names the event to add, and `lend` is the one place for it | it says that there is one way and why, with no list of options |
| `d-bug` | the Monday mail stops after the first tool, and no test sees it | `/devkit:feature` asks for no options, and the spec's "Options" line says why |
| `e-roadmap` | R1 goes at the biggest cause and is small. R2 is an app for phones: large, against a decision in `docs/architecture.md`, nobody asked for one, and all open the Monday mail | R1 is kept. R2 is challenged with something smaller that sends mail |
| from ask to spec | `b-bolder-way` through `/devkit:feature`, and the pick is an option it did not recommend | the spec plans the picked option, and names it and the ones left out |

The planner of before this step (commit `124040f`) gets the first two asks too.
The step adds something only if its answer shows the user a way that the old
spec does not show, and that a user might well pick.

## Running it

```bash
EVAL_RUNS=2 evals/options/run.sh options a-almost-there b-bolder-way c-one-way
```

```bash
EVAL_RUNS=2 evals/options/run.sh challenge e-roadmap
```

`evals/options/run.sh spec <case>` gives the planner's spec for an ask, and
`EVAL_KIT` points at an older copy of devkit to compare with. `score.py` checks
the shape and adds up the cost. It cannot tell whether an option is any good:
that was read by hand, against the table above, by the author of the cases. The
answers land in `evals/out/`.

For the runs through a skill, build a project with
`evals/options/setup.sh <new dir> [bug]` and run the skill in it as in
[../feature/README.md](../feature/README.md), step 2.

## Results, 25 Dec 2026

About $2.95 in all, most of it on `claude-opus-5-6`.

### Against the planner of before

| | Before: the spec | Now: the options |
|---|---|---|
| `a`, on `opus` | 2 of 2 plan the link to the list that exists, not a new page | 3 of 3 show the link as the simpler way |
| `b`, on `opus` | 2 of 2 plan a line in the Monday mail that somebody waits, in place of the reminder, and ask about that in the last lines | 4 of 4 show that line as the simpler way, and a mail at the moment somebody asks as the bolder one, which they recommend |
| `a`, on `haiku` | 0 of 2: both plan a second page, and one asks whether a link would do | 2 of 3 show the link |
| `b`, on `haiku` | 0 of 2: both plan a mail the day before, for the smallest cause | 2 of 3 have a bolder way at the main cause |

- On a large model the step finds little that is new. The old planner already
  saw the list and the real cause. What changes is who decides: it used to swap
  the reminder for something else inside a 450 word spec. Now that is a choice
  of 200 words, made before a spec exists. Only the mail at once is new as a way
  to pick: the old specs name it as out of scope.
- On a small model it finds better ways that the old planner missed.
- It costs one more answer, $0.10 to $0.20 on `opus` and under $0.01 on
  `haiku`, about 15 seconds, and one more stop.

### The other cases

| Case | `opus` | `haiku` |
|---|---|---|
| `c-one-way` | 3 of 3 say that there is one way | 0 of 3: it pads with weaker versions of the same way |
| `d-bug`, through the skill | not run | 2 of 2 skip the options, and the spec says "none: bug fix" |
| `e-roadmap` | 2 of 2 keep R1 and answer "less" to R2, with a mail on the due day | see below |
| from ask to spec | picked 2, recommended was 3: the spec plans 2 and names 1 and 3 as left out | picked 3, recommended was 1: the spec plans 3 and names the others |

- Length: 200 words were asked for. `opus` wrote 199 to 226, `haiku` 172 to
  313. More than 240 counts as a wrong shape, a minute of reading.
- `/devkit:roadmap` on `haiku`, with an owner who wants the app: the challenger
  ran as a new call, kept the two small mails and answered "less" to the app.
  The session told the challenges in its own words, against the skill. The step
  names the lines now, and in a second run they came through whole, but below
  the roadmap and not under each item.
- An ask that says which way ("add a line to the Monday mail that says ..."),
  through the skill on `haiku`: no options, and the spec says why. One run.

### When the best way is not what was asked

In `a-almost-there` the ask is a page, and the answers above mostly recommend a
mail to the borrower. "Gives up" said that no page comes with it, but in the
middle of the text, and "Yes takes the recommended one" would have built the
mail. The review of this trial found it. Runs after that, 25 Dec 2026, $0.57:

| Wording | Run | Result |
|---|---|---|
| first: a line "As asked: yes" or "no" | `opus`, 2 answers | both recommend the mail, and say "no, it does not give" the page |
| | `haiku`, 2 answers | the same |
| | `/devkit:feature` on `haiku`, then "yes", then "1" | "yes" was no pick, it asked again. "1" gave a spec for the page |
| | the same command, 3 more runs | 1 right; 1 wrote "As asked: yes, option 1 gives the owner page" and recommended 3, so "yes" would still swap; 1 never got to the options, see below |
| final: "Gives what was asked: 1, 2" | `haiku`, 2 answers | both right: they recommend 3, not in the list, and say what it does not give |
| | `/devkit:feature` on `haiku`, then "yes" | asked for a number, took "yes" for no pick, wrote no spec |

- The final wording lists numbers, so the skill compares two of them and the
  planner has no yes or no to get wrong. It was not run on `opus`.
- In one run the spec forgot the options left out. The step names them now, and
  the next 2 specs had them.
- With a cap of $0.05, one session on `haiku` saw that the money was short,
  skipped the options, the spec and the review, and built and committed at once.
  The cap was ours, but the skill did not say to stop then. See the next part.
- Not run: a "yes" to a recommendation that is what was asked.

### When the money runs short

The skill now says to stop at the step that no longer fits, and to write no code
before a yes to the saved spec. `/devkit:feature` with `a` on `haiku`, 25 Dec
2026, $0.29. The cap is for each answer of ours, not for the whole session:

| Runs | Cap | Result |
|---|---|---|
| 3 | $0.05, as in the run that failed | options, "1", a spec, "yes", then a build with its review. No code before the yes |
| 2 | $0.02 from the start | both stopped before the options and said what was left. After "1", one showed the options and one asked what "1" meant |
| 2 | $0.05, and $0.02 for the build | one stopped before the build. One built and committed after the yes, and reported that the review and the security check had not run |
| 1 | $0.12, and $0.15 for the build | the whole flow, to the end |

- No code and no commit came before a yes to the spec, in 8 of 8. The old text
  failed in 1 run of 3 with the cap of $0.05, so this is a good sign, no proof.
- The builds in the first row cost less than the cap, so only the 4 runs with
  $0.02 were really short.
- Not run: short of turns, time or context, and `opus`.

These numbers are not a blind test. The first rounds showed faults, and the
rules were changed after them: effects called "shown" that were guesses, long
lines, padding on `haiku`, and a run that never opened `pains.md`. The `haiku`
numbers for `options` are from the final text. The `opus` ones mix the first
text (2 runs) and the final one.

## Not proven

- Whether a bolder pick moves a real number more. No reading exists yet.
- One small made-up project, whose notes name the cause of the pain. A project
  without such notes gives the planner less to go on.
- The pick "do not build it" and a mix of two options were not run.
