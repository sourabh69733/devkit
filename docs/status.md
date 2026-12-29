# Status

Updated: 2026-12-29

Only the manager edits this file. One line per item. Longer detail goes in
its own doc, linked from the item.

## Now
- A CI file for projects (phase 4): built 2026-12-29 (ed06462, f44287b), diff read by the manager. It runs the project's gate on its deploy branches and on pull requests only, and fails while a stage is still to fill in. The worker's kit tests pass (60). Not done: the full gate, which waits until this Mac is charging. Never run on GitHub: that needs a push and a project that uses it.
- Released: 0.9.0 on 2026-12-27 (3f45002), GitHub Actions passed, test install gives 0.9.0. What each version holds is in the [changelog](../CHANGELOG.md).
- "Ready" means tried the way the user will use it: in 0.9.0. Haiku trial on a made-up project ([results](../evals/try/README.md)): the case that can't be tried says so first in 4 of 4 runs, 0 of 4 before. The first line is not always in its exact form. Not tried: Opus, a real project, a page in a browser, motion.
- Observer (local_014357ca): first pass done 2026-12-27, seven proposals. 1 and 3 are done (the ready rule, the user's standing rules in the global `CLAUDE.md`). The report is private.
- The plan of 2026-12-22 ([plan](ideas/review-and-learning.md)) is built and released. The read-only production check ran on six projects on 2026-12-25; the results are private.
- Not installed on this Mac: no skill has run from an installed copy, and no project uses devkit yet.
- Phase 3 real test in Omiryn: half done in local_ea433c53. Vision and needs signed off 2026-12-15; architecture and roadmap are left.

Known limits, from the trials:
- On Haiku a rule in the text does not fully hold: of 4 runs short of money, 1 committed with its reviews not run, and said so.
- Options at plan time: on Opus they find little new and mostly give the user the choice ([results](../evals/options/README.md)). Not proven: that a bolder pick moves a real number.
- Critic: right on block or pass in 16 of 16 on Sonnet, 13 of 16 on Haiku, on made-up apps ([results](../evals/critic/README.md)). It only advises, and covers no mobile app.
- Reviewer: 30 of 30 planted bugs caught, no clean change blocked ([results](../evals/README.md)). Small made-up projects, and it shares the builder's model.

## Next
- Phase 6, the rest: `/reading`.
- Seen on Haiku, not fixed: the first planner call sometimes goes to the background, though the skill forbids it.
- Production check, what its first real use showed: it counts small gaps on a tiny static site like big ones, so the number says little; it should say what matters most. It cost 0.42 to 1.62 USD a project, and 0.80 was too little for a large one.
- Phase 3: check the saved Omiryn roadmap against the exit rule ([plan](plan.md)), then fix the kit flaws the test found.
- Phase 4, the rest: `/release`, deploy and smoke steps.

## Blocked
- Phase 3 exit, in part: needs N2 and N3 have no goal number and cannot be measured yet, so no roadmap item under them can pass. N1 can; N4 is a draft on purpose.

## Need you
- Two clickable versions before a visible build (the observer's proposal 2): build it? The manager's pick for what comes next.
- Install devkit for one project only, vote-better, and use it there for two weeks (proposal 4)? It first needs a check script and a `CLAUDE.md`.
- The observer's proposals 5, 6 and 7 (fewer yeses, seeing motion, how you give feedback): yes or no to each.
- Critic: rate the 7 apps in `evals/out/critic-rate/rate.md` before opening `evals/critic/`. Your ratings decide whether its verdict may ever block.
- Phase 3 test: in "Omiryn: vision, needs and roadmap" (local_ea433c53), say to go on with the architecture and roadmap; it asks for your yes on each.
- `docs/ideas/brain-and-managers.md` has an uncommitted edit (brain set-up date and decisions), likely from local_8d1d9804: commit it or drop it? It holds a home folder path that must come out before it goes public.
- Push: the commits after 0.9.0 (status, one lesson, the CI file) are local. The full gate runs first, once this Mac is charging. Say when.
- Finished sessions you may archive: local_fb0741fb, local_8723bd48, local_a994b96b.

## Sessions
- local_014357ca: Observer. First pass done 2026-12-27, idle, stays for the next pass.
- local_19635355 "devkit phase 5: guard hook and stop hook": the worker for the plan; all its parts are released. The CI file for projects is built; idle.
- local_ea433c53 "Omiryn: vision, needs and roadmap" (Omiryn folder): runs the phase 3 real test; waiting on you.
- local_8d1d9804 "Single brain session update": brain set-up talk, likely left the idea doc edit; no longer in the session list.
- local_c817472a "User acquisition and product validation strategy": growth system planning, started the growth trial; idle.
- local_fb0741fb "Growth kit: skills move and real-run test": growth trial, committed and checked; done.
- local_326b78be "Internal Tooling": the user's own devkit session. Ran and pushed the CI fix on 2026-12-24, added a lesson on 2026-12-28; waiting on the user. The manager leaves it alone.
- local_a042505b: started by Internal Tooling, not devkit work; waiting on the user. The manager leaves it alone.
- local_0e03f1c5 "Devkit phase 3: need to roadmap": phase 3 kit side, then the CI fix on 2026-12-24; done, idle.
- local_8723bd48 "Devkit phase 2: agents and /feature flow": phase 2 kit side, version 0.2.x; done.
- local_a994b96b "devkit: give recently in /devkit:reach a number": worker for the reach age limit; done.
- local_0e8c3bd3 "Devkit phase 1" and local_eb77b22f "Growth stage 1: devkit kit side": idle since 2026-12-11.
- This session (devkit manager, started by Brain): keeps this note; working.
