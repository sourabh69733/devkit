# Status

Updated: 2026-12-24

Only the manager edits this file. One line per item. Longer detail goes in
its own doc, linked from the item.

## Now
- User value critic (worker local_19635355): the browser it uses (`scripts/browser.py`, test addresses only) and 8 trial apps are committed (2481719 to 608fcc9) and read. In 2 runs each, Sonnet agreed with our labels in 9 of 16 and on whether to block in 16 of 16; Haiku 10 and 13 of 16. Not a blind test: two apps and one rule changed after the first round. 1.82 of 4 USD spent. The agent, `/devkit:critic` and the feature step are not committed.
- Reviewer: done. 13 harder cases (10 bugs, 3 clean), and today's reviewer caught all 10 in both runs and blocked no clean change, so 30 of 30 bugs over both sets ([results](../evals/README.md)). The strict reviewer is not built. Limits: made-up projects of a few files, and it shares the builder's model. Real misses are now marked by `/devkit:feature` and become cases (ca4259e, 6e9c0ca; the user asked for it in the worker's session). About 11 of 14 USD spent.
- The 2026-12-22 plan ([plan](ideas/review-and-learning.md)) approved by the user, all 11 points. Done and checked: CI on `main` only (untested on GitHub until pushed), production readiness, learning and `/devkit:learn`, the research agent, the user's directions in [lessons](lessons.md), reviewer line numbers, the reviewer test set (20 bugs, 6 clean changes; today's reviewer caught all 20 with no false blocker, [results](../evals/README.md)), and the debugger (3 of 3 bugs in both runs). Not pushed.
- Version 0.6.0 released 2026-12-19: `/devkit:feature` logs bugs found in CI and production, and fixes for shipped bugs are exempt from the trace rule ([trials](../evals/feature/README.md)). GitHub Actions passed on it.
- Phase 4, CI: live; after the next push it runs only on pushes and pull requests to `main`.
- Phase 5: done on the kit side: both hooks (0.5.0) and the lessons loop (0.6.0).
- Phase 3 real test in Omiryn: half done in session local_ea433c53. Vision and needs signed off 2026-12-15 (checked in both files); architecture and roadmap steps are left.
- Phase 5 hooks: released in version 0.5.0 on 2026-12-17, with a per-session off switch `/devkit:stop-check off` ([trial results](../evals/hooks/README.md)).
- Installable as a plugin since 0.4.0; not tried yet from an installed copy.
- `/devkit:reach` now takes only posts from the last 90 days (db786f5, ad7de2d); diff read, full gate passes.
- Growth stage 1 kit side is built and its trial passed (10 cases, [results](../evals/growth/README.md)); gate passes.

## Next
- Phase 6, the rest: `/reading`, after the strict reviewer.
- Rest of the plan, in its order: options at plan time. Then a read-only production check of the current projects.
- Phase 3: check the saved Omiryn roadmap against the exit rule ([plan](plan.md)), then fix the kit flaws the test found.
- Phase 4, the rest: `/release`, deploy and smoke steps, after the strict reviewer.

## Blocked
- User value critic: auto mode refused the worker's edit that adds `/devkit:critic` and the feature step, because of the planted note on its own trial page. It needs the user's yes in the worker's session.
- Phase 3 exit, in part: needs N2 and N3 have no goal number and cannot be measured yet, so no roadmap item under them can pass. N1 can; N4 is a draft on purpose.

## Need you
- Critic: open the worker's session (local_19635355) and answer it there.
- Critic: rate the 7 apps in `evals/out/critic-rate/rate.md` before opening `evals/critic/`. Your ratings decide whether its verdict may ever block.
- Push: the local commits are only on this Mac, and the new CI rule and `shellcheck` on the new scripts are untested until they are on GitHub. Recommended: push, release 0.7.0 after the critic.
- Install devkit with the two commands in the README; the first `/devkit:feature` after that is the test of the installed copy.
- Phase 3 test: in session "Omiryn: vision, needs and roadmap" (local_ea433c53), say to go on with the architecture and roadmap; it will ask for your yes on each.
- `docs/ideas/brain-and-managers.md` has an uncommitted edit (brain set-up date and decisions), likely from local_8d1d9804: commit it or drop it? It holds a home folder path that must come out before it goes public.
- Finished sessions you may archive: local_fb0741fb, local_8723bd48, local_a994b96b.

## Sessions
- local_19635355 "devkit phase 5: guard hook and stop hook": the critic, waiting on the user in its own session.
- local_ea433c53 "Omiryn: vision, needs and roadmap" (Omiryn folder): runs the phase 3 real test; waiting on you.
- local_8d1d9804 "Single brain session update": brain set-up talk; left the idea doc edit uncommitted; unread, idle.
- local_c817472a "User acquisition and product validation strategy": growth system planning, started the growth trial; idle.
- local_fb0741fb "Growth kit: skills move and real-run test": growth trial, committed and checked; done.
- local_326b78be "Internal Tooling": the user's main devkit planning session, started the phase and Omiryn workers; idle.
- local_0e03f1c5 "Devkit phase 3: need to roadmap": phase 3 kit side, then active again on 2026-12-17; idle.
- local_8723bd48 "Devkit phase 2: agents and /feature flow": phase 2 kit side, version 0.2.x; done.
- local_a994b96b "devkit: give recently in /devkit:reach a number": worker for the reach age limit; done.
- This session (devkit manager, started by Brain): keeps this note; working.
