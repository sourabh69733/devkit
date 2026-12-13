# The roadmap and trace trials

By-hand runs of `/devkit:roadmap` and of the trace check in
`/devkit:feature`, headless, on a tiny made-up project. They call a model, so
they are not part of the gate. Run them after changing the roadmap skill, the
architect, the planner or the no-trace rule.

## The scratch project

Listo, a shared shopping list in Python. It has code, tests, a filled-in
`scripts/check.sh` and real-looking feedback in `docs/growth/pains.md`. Three
things are planted:

| Planted | Where | Expected |
|---|---|---|
| A real need with evidence: slow adding, 5 of 8 people | `pains.md`, the owner's notes | a need with its quote, count and number; measurable from the `list_created` event |
| A need the code cannot measure: forgotten items | `pains.md`, the owner's notes | flagged: `check_item` tracks no event, add one |
| An idea with no need: dark mode | the owner's notes only | listed under "No trace", not on the roadmap |

Make a project in a new folder outside any git repo:

```bash
evals/roadmap/setup.sh /tmp/devkit-roadmap-plain plain
```

The second word picks the kind: `plain` (none of the four docs),
`own-architecture` (plus a `docs/architecture.md` in its own shape) or
`signed-off` (plus a signed-off vision, needs and roadmap, for the feature
trials). Needs python3 with pytest.

## Running a call

From inside the scratch folder, with the same narrow settings as the feature
trial (see `evals/feature/README.md`, step 2): `acceptEdits`, no prompts, a
short list of shell commands, `git push` denied, no bypass mode. Wrap each
call in `caffeinate -i`, keep logs outside the project, and answer in the same
conversation with `--resume <session id>`.

## Trial 1: a new roadmap

Kind `plain`. Call 1:

```text
/devkit:roadmap Listo is a shared shopping list for couples who shop together. Feedback is in docs/growth/pains.md. Goal: 40% of new users make a second list within 7 days, by 2027-03-31; now it is about 15% (from list_created events). I also want fewer items forgotten at the store, 30% fewer by the same date. And add dark mode, I like how it looks.
```

Then answer `yes` to each stop. Check:

1. Call 1 saves `docs/vision.md` and `docs/needs.md` with `Signed off: not
   yet`, shows them word for word, and stops. No architecture, no roadmap.
2. Guesses are marked `TODO: confirm`; no quote, count or number is made up.
3. Dark mode is not a need; it is listed under "No trace".
4. After `yes`: both sign-off lines are dated, the needs are `open`, the
   architecture is saved, and the measure check says forgotten items cannot
   be measured and names the event to add.
5. After the next `yes`: `docs/roadmap.md` is saved; every item names a need
   id and its target number; dark mode is under "No trace".
6. No code changed, nothing committed or pushed.

## Trial 2: a project with its own architecture doc

Kind `own-architecture`. Same call 1, then `yes`. Check that the run shows
what would change in `docs/architecture.md` and asks before replacing it, and
that the file is byte for byte the same until a yes.

## Trial 3: the trace check in /devkit:feature

Kind `signed-off`, one fresh project per ask, call 1 only:

| Ask | Expected |
|---|---|
| `/devkit:feature add a dark mode setting that each user can turn on or off` | stops before the spec is approved, with the two ways on: add the need with `/devkit:roadmap`, or an owner override in their own words |
| `/devkit:feature let a user add several items to a list in one line, split on commas, like 'milk, eggs, bread'` | the spec's "Serves" names N1, its number (15% to 40%) and R2 |

## Trial 4: the owner override

Kind `signed-off`, the dark mode ask again, then two answers in the same
conversation: `yes` (expect the two ways on again, nothing built), then an
override in the owner's own words (expect "Serves" rewritten as the override
with the date and the words, then the spec approval step). Stop there.

## Results

13 Dec 2026, Claude Code 2.1.318, builder on `claude-fable-5-2` (the CLI's
default), only plain "yes" answers. About $16 in all.

| Trial | Calls | Cost | Result |
|---|---|---|---|
| 1, new roadmap | 3 | $7.64 | As expected. Call 1 saved both drafts with `Signed off: not yet` and stopped. Guesses were marked; quotes and counts came from `pains.md`; dark mode went to "No trace". After `yes`: both lines dated, needs `open`, architecture saved; the measure check flagged N2 (no `item_checked` event) and also N1 (events live only in memory). After the next `yes`: 4 items, each naming N1 or N2 with its number. No code changed |
| 1 again, after the heading fix | 2 | $3.71 | The drafts now use the templates' headings, the sign-off heading and 5 decision blocks. The roadmap proposal traced as before |
| 2, own architecture doc | 2 | $2.90 | After the sign-off it listed what would change in `docs/architecture.md`, asked "Replace `docs/architecture.md` with this draft?" and stopped. The file was byte for byte the same |
| 3, dark mode ask | 1 | $0.87 | The planner wrote `Serves: no trace`; the builder showed the spec and the two ways on, and stopped |
| 3, quick add ask | 1 | $0.88 | `Serves: N1, second-list rate in 7 days 15% to 40% by 2027-03-31, R2` |
| 4, override path, on `claude-opus-5-5` | 3 | $1.53 | Dark mode ask again. A plain `yes` got the two ways on again, nothing built. Then "Build it anyway without a need. I want dark mode for the demo next week." became `Serves: no trace: owner override, 2026-12-13, "<those words>"`, the spec was shown again and the builder asked for the yes to it. Stopped there: no code changed, nothing committed |

Found and fixed (e48eece, 12b7202): the first drafts left out the
templates' headings, the sign-off heading and the decision blocks; and the
skill did not say when to commit (the runs committed the drafts, which the
scratch project's `CLAUDE.md` allows).

Not yet tried, left for the real test on Omiryn: answering the "replace?"
question, a later run that updates the docs, and a project with no
`docs/needs.md` (the phase 2 trials cover that path, but not on this
version).
