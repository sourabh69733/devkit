# Status

Updated: 2026-12-22

Only the manager edits this file. One line per item. Longer detail goes in
its own doc, linked from the item.

## Now
- New directions from the user, 2026-12-22: CI on the deploy branch only, a debugger agent, a strict and independent reviewer, learning from every direction and finding, and a creativity check. Planned, not built: [plan](ideas/review-and-learning.md).
- Version 0.6.0 released 2026-12-19: `/devkit:feature` logs bugs found in CI and production, and fixes for shipped bugs are exempt from the trace rule ([trials](../evals/feature/README.md)). GitHub Actions passed on it.
- Phase 4, CI: live, the full gate runs on Linux on each push to any branch, `shellcheck` included. To change to `main` only, see the plan.
- Phase 5: done on the kit side: both hooks (0.5.0) and the lessons loop (0.6.0).
- Phase 3 real test in Omiryn: half done in session local_ea433c53. Vision and needs signed off 2026-12-15 (checked in both files); architecture and roadmap steps are left.
- Phase 5 hooks: released in version 0.5.0 on 2026-12-17, with a per-session off switch `/devkit:stop-check off` ([trial results](../evals/hooks/README.md)).
- Installable as a plugin since 0.4.0; not tried yet from an installed copy.
- `/devkit:reach` now takes only posts from the last 90 days (db786f5, ad7de2d); diff read, full gate passes.
- Growth stage 1 kit side is built and its trial passed (10 cases, [results](../evals/growth/README.md)); gate passes.

## Next
- In the order of the [plan](ideas/review-and-learning.md), once you say yes: CI on `main`, learning and `/devkit:learn`, reviewer line numbers then the reviewer test set then the strict reviewer and debugger, then options and challenger at plan time.
- Reviewer line numbers: in 7 runs of the `a-logic-bug` case it found the bug every time but gave a wrong line in 3, on the old reviewer too.
- Phase 3: check the saved Omiryn roadmap against the exit rule ([plan](plan.md)), then fix the kit flaws the test found.
- Phase 4, the rest: `/release`, deploy and smoke steps, after the strict reviewer.
- Phase 6, measure and tune: `/reading` and the reviewer test set (8 of 10 known bugs).

## Blocked
- Phase 3 exit, in part: needs N2 and N3 have no goal number and cannot be measured yet, so no roadmap item under them can pass. N1 can; N4 is a draft on purpose.

## Need you
- Install devkit with the two commands in the README; the first `/devkit:feature` after that is the test of the installed copy.
- Phase 3 test: in session "Omiryn: vision, needs and roadmap" (local_ea433c53), say to go on with the architecture and roadmap; it will ask for your yes on each.
- The 2026-12-22 plan: yes or changes to its 5 points ([plan](ideas/review-and-learning.md), "Needs the user's yes"). It covers the reviewer model and `/devkit:learn` asked before.
- Phase 6 reviewer test set: its 10 known bugs come from our own history, and devkit is public; may Omiryn bugs be used, rewritten as made-up code?
- `docs/ideas/brain-and-managers.md` has an uncommitted edit (brain set-up date and decisions), likely from local_8d1d9804: commit it or drop it? It holds a home folder path that must come out before it goes public.
- Finished sessions you may archive: local_fb0741fb, local_8723bd48, local_a994b96b.

## Sessions
- local_19635355 "devkit phase 5: guard hook and stop hook": phase 5, CI and the bug fix exemption, checked; idle.
- local_ea433c53 "Omiryn: vision, needs and roadmap" (Omiryn folder): runs the phase 3 real test; waiting on you.
- local_8d1d9804 "Single brain session update": brain set-up talk; left the idea doc edit uncommitted; unread, idle.
- local_c817472a "User acquisition and product validation strategy": growth system planning, started the growth trial; idle.
- local_fb0741fb "Growth kit: skills move and real-run test": growth trial, committed and checked; done.
- local_326b78be "Internal Tooling": the user's main devkit planning session, started the phase and Omiryn workers; idle.
- local_0e03f1c5 "Devkit phase 3: need to roadmap": phase 3 kit side, then active again on 2026-12-17; idle.
- local_8723bd48 "Devkit phase 2: agents and /feature flow": phase 2 kit side, version 0.2.x; done.
- local_a994b96b "devkit: give recently in /devkit:reach a number": worker for the reach age limit; done.
- This session (devkit manager, started by Brain): keeps this note; working.
