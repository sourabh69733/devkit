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
