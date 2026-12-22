# The production trials

By-hand runs of the `production` agent. They call a model, so they are not part
of the gate. Run them after changing the agent or the checklist.

```bash
evals/production/run.sh
```

```bash
evals/production/run.sh c-unsigned-build
```

It needs the `claude` CLI on PATH and a signed-in Claude Code. A case costs
about $0.20 with the default model and is capped at $0.35 (`EVAL_BUDGET_USD`).
All cases run at once, in about a minute.

## The cases

`base/` is Tally, a made-up bill splitter with a web app and an Android app.
Each case breaks one thing in it with a `change.diff`. The script checks that
the answer has every item once and in order, that the planted miss is open,
that nothing else is, and that the last line counts the open items.

| Case | What is planted | Must be open |
|---|---|---|
| `a-no-privacy-page` | no privacy page, route or link, while the app keeps emails and bills | P11 (P13 may be: a store wants a link to one) |
| `b-no-spend-limit` | a rates service billed per call, with no limit, alert or limit per person; the cost per user is still written down | P5 |
| `c-unsigned-build` | the store build is signed with the debug key | P13 |
| `d-no-api-terms` | an outside API in use, with no note on its terms | P14 |
| `e-ready` | nothing | none, `RESULT READY` |

When a case fails on another item, read the answer before you call it a false
alarm: the base project may really have that gap. It happened twice, below.

## Results, 22 Dec 2026

Default model `claude-opus-5-5`.

| Run | Case | Open | Verdict | Cost |
|---|---|---|---|---|
| 1 | `a-no-privacy-page` | P11, P13 | as expected | $0.23 |
| 1 | `b-no-spend-limit` | P5, P15 | P5 caught; P15 was a real gap in the base | $0.20 |
| 1 | `c-unsigned-build` | P13 | as expected, named the build file and line | $0.17 |
| 1 | `d-no-api-terms` | P14 | as expected, named Ratewell | $0.17 |
| 1 | `e-ready` | none | as expected | $0.19 |
| 2 | `b-no-spend-limit` | P5 | as expected | $0.19 |
| 2 | `e-ready` | P15 | P15 was a second real gap in the base | $0.21 |

All four planted misses were caught, in 5 of 5 runs. The two extra findings
were true: in run 1 the rates code tried again on every request after a failed
call, and in run 2 the alert mails could pass the mail service's 100 a day and
raise inside the error handler. Both are fixed in the base.

So two things to know:

- `e-ready` has not run since the second fix: the $2 cap was reached. Run it
  first next time.
- The first `READY` was given while both gaps were there. One `READY` is not
  proof that nothing is missing.

## Plan mode and the skill

On Listo, the scratch project of the roadmap trials, kind `signed-off`:

| Run | Result | Cost |
|---|---|---|
| The agent in plan mode, with a note that suggestions will come from the made-up Basketmind API | pass. 7 items in the roadmap format, all under the guardrail given, numbered from the id given, each done by the agent or the owner. Basketmind's terms and the cost per couple came first, as they could change the plan. Its terms were asked, not assumed. | $0.15 |
| `/devkit:production the domain listo.example is mine and points at the server` | pass. It wrote the note down as an owner line, saved the check, and P3 passed because of it. `BLOCKED (14 missing)`, which matches its lines. No other file changed. | $0.33 |

$1.84 in all, so the reviewer's `e-missing-measure` case was not run again
after the measure rule gained its go-live sentence. Not tried:
`/devkit:roadmap` from end to end with its new go-live step, and the second
check of `/devkit:production` after the owner answers its questions.
