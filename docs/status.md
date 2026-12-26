# Status

Updated: 2026-12-27

Only the manager edits this file. One line per item. Longer detail goes in
its own doc, linked from the item.

## Now
- "Ready" means tried the way the user will use it: built into `/devkit:feature` (fe5f969, 23c9e8f), diff read by the manager, full gate passes on a clean clone. Not released. Trial on Haiku with a made-up project (the worker's runs): a crashing command was handed over as finished in 1 of 4 runs before and 0 of 7 after; the case that can't be tried says so first in 0 of 4 before and 4 of 4 after. The first line is not always in its exact form. Not tried: Opus, a real project, a page in a browser, motion. The user's standing rules were added to the global `CLAUDE.md` on 2026-12-27.
- The observer session (local_014357ca) finished its first pass on 2026-12-27: why work in the user's projects gets redone, and seven proposed changes. The manager reran its counts and read some of the cited logs; they hold. The report is private and stays out of this public repo. Nothing from it is built yet.
- The approved plan of 2026-12-22 is done. Its last part, the read-only production check, ran on six projects on 2026-12-25; the results are private and stay out of this public repo, in the Brain family's shared notes folder (`production-check-2026-12-25.md`).
- Version 0.8.0 released 2026-12-25 (5289bb9), on the user's word: options before the spec, the roadmap challenger and the two fixes. GitHub Actions passed on it, Linux included (run 51676797245), and a test install from GitHub gives 0.8.0.
- Two faults fixed, in 0.8.0 (3053da5 to f7fbf29), diff read, full gate passes. The critic's browser deletes its lock folder also when Chrome is killed while quitting; I saw the new test fail on the old code. `/devkit:feature` has a rule to stop when money, turns, time or context run short: on Haiku no run built before the yes to the spec (8 of 8), but of the 4 runs that were really short, 1 still committed with its reviews not run, and said so. A rule in the text does not fully hold on Haiku.
- Options and challenger at plan time: done, in 0.8.0 (7650793 to 2c091a6), diff read, full gate passes. `/devkit:feature` shows ways to build it before the spec; a plain "yes" no longer picks a way that is not what was asked. `/devkit:roadmap` has a fresh run challenge each item. On Opus the step finds little that the planner missed before and mostly gives the user the choice; on Haiku it finds better ways ([results](../evals/options/README.md)). Not proven: that a bolder pick moves a real number. Not tried: a real project, the last wording on Opus. 3.52 USD spent.
- User value critic: built, committed (2481719 to 510960b) and pushed. `/devkit:critic` runs it, and `/devkit:feature` runs it after the reviews. It only advises. Trial, 8 made-up apps twice: Sonnet gave our label in 9 of 16 and was right on block or pass in 16 of 16; Haiku 10 and 13 of 16 ([results](../evals/critic/README.md)). Not a blind test. About 3.26 of 4 USD spent. Not tried: a real project, a sign-in, `Critic: blocks`, a feature run after the last fix to the model choice. Mobile is not covered.
- Version 0.7.0 released 2026-12-25 (a323bf0), on the user's word: the critic, the debugger, research, learning, production readiness and the reviewer test set. GitHub Actions passed on it (run 51659436818).
- CI on Linux: fixed (bc9cc99, 60e9ecf), diff read. The critic's browser killed Chrome too hard, so Chrome left its lock folder behind on every run, in real use too; it now lets Chrome quit first.
- Reviewer: done. 13 harder cases (10 bugs, 3 clean), and today's reviewer caught all 10 in both runs and blocked no clean change, so 30 of 30 bugs over both sets ([results](../evals/README.md)). The strict reviewer is not built. Limits: made-up projects of a few files, and it shares the builder's model. Real misses are now marked by `/devkit:feature` and become cases (ca4259e, 6e9c0ca; the user asked for it in the worker's session). About 11 of 14 USD spent.
- The 2026-12-22 plan ([plan](ideas/review-and-learning.md)) approved by the user, all 11 points. Done and checked: CI on `main` only, production readiness, learning and `/devkit:learn`, the research agent, the user's directions in [lessons](lessons.md), reviewer line numbers, the reviewer test set (20 bugs, 6 clean changes; today's reviewer caught all 20 with no false blocker, [results](../evals/README.md)), and the debugger (3 of 3 bugs in both runs), and the critic. All released in 0.7.0.
- Version 0.6.0 released 2026-12-19: `/devkit:feature` logs bugs found in CI and production, and fixes for shipped bugs are exempt from the trace rule ([trials](../evals/feature/README.md)). GitHub Actions passed on it.
- Phase 4, CI: live, on pushes and pull requests to `main` only.
- Phase 5: done on the kit side: both hooks (0.5.0) and the lessons loop (0.6.0).
- Phase 3 real test in Omiryn: half done in session local_ea433c53. Vision and needs signed off 2026-12-15 (checked in both files); architecture and roadmap steps are left.
- Phase 5 hooks: released in version 0.5.0 on 2026-12-17, with a per-session off switch `/devkit:stop-check off` ([trial results](../evals/hooks/README.md)).
- Installable as a plugin since 0.4.0; not tried yet from an installed copy.
- `/devkit:reach` now takes only posts from the last 90 days (db786f5, ad7de2d); diff read, full gate passes.
- Growth stage 1 kit side is built and its trial passed (10 cases, [results](../evals/growth/README.md)); gate passes.

## Next
- Phase 6, the rest: `/reading`.
- Seen on Haiku, not fixed: the first planner call sometimes goes to the background, though the skill forbids it.
- Production check, what its first real use showed: it counts small gaps on a tiny static site like big ones, so the number says little; it should say what matters most. It cost 0.42 to 1.62 USD a project, and 0.80 was too little for a large one.
- Phase 3: check the saved Omiryn roadmap against the exit rule ([plan](plan.md)), then fix the kit flaws the test found.
- Phase 4, the rest: `/release`, deploy and smoke steps.

## Blocked
- Phase 3 exit, in part: needs N2 and N3 have no goal number and cannot be measured yet, so no roadmap item under them can pass. N1 can; N4 is a draft on purpose.

## Need you
- Release the "ready" rule as 0.9.0? That pushes to GitHub, where CI runs shellcheck on the new scripts for the first time.
- The observer's other five proposals (2, 4, 5, 6 and 7): yes or no to each. The manager suggests 2 next: settle the need, show two clickable versions, then build your pick.
- Critic: rate the 7 apps in `evals/out/critic-rate/rate.md` before opening `evals/critic/`. Your ratings decide whether its verdict may ever block.
- Install devkit with the two commands in the README; the first `/devkit:feature` after that is the test of the installed copy.
- Phase 3 test: in session "Omiryn: vision, needs and roadmap" (local_ea433c53), say to go on with the architecture and roadmap; it will ask for your yes on each.
- `docs/ideas/brain-and-managers.md` has an uncommitted edit (brain set-up date and decisions), likely from local_8d1d9804: commit it or drop it? It holds a home folder path that must come out before it goes public.
- Finished sessions you may archive: local_fb0741fb, local_8723bd48, local_a994b96b.

## Sessions
- local_014357ca: Observer. First pass done 2026-12-27, idle, stays for the next pass.
- local_19635355 "devkit phase 5: guard hook and stop hook": the worker for the plan; all its parts are released; idle.
- local_ea433c53 "Omiryn: vision, needs and roadmap" (Omiryn folder): runs the phase 3 real test; waiting on you.
- local_8d1d9804 "Single brain session update": brain set-up talk, likely left the idea doc edit; no longer in the session list.
- local_c817472a "User acquisition and product validation strategy": growth system planning, started the growth trial; idle.
- local_fb0741fb "Growth kit: skills move and real-run test": growth trial, committed and checked; done.
- local_326b78be "Internal Tooling": the user's own devkit session. Ran and pushed the CI fix on 2026-12-24; idle.
- local_0e03f1c5 "Devkit phase 3: need to roadmap": phase 3 kit side, then the CI fix on 2026-12-24; done, idle.
- local_8723bd48 "Devkit phase 2: agents and /feature flow": phase 2 kit side, version 0.2.x; done.
- local_a994b96b "devkit: give recently in /devkit:reach a number": worker for the reach age limit; done.
- local_0e8c3bd3 "Devkit phase 1" and local_eb77b22f "Growth stage 1: devkit kit side": idle since 2026-12-11.
- This session (devkit manager, started by Brain): keeps this note; working.
