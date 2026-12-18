# Status

Updated: 2026-12-18

Only the manager edits this file. One line per item. Longer detail goes in
its own doc, linked from the item.

## Now
- Phase 4, CI: the workflow is built (0134a44 to 7471a63), diff read, full gate passes on this Mac. Untested on GitHub until it is pushed; the first run may fail on `shellcheck` or Linux differences.
- Phase 5: done on the kit side. `/devkit:feature` now logs landed bugs from CI and production in every lane (2ba4602 to f4e3fdb); diff read, full gate passes, trial in [evals/feature](../evals/feature/README.md). Not pushed, not in a version yet.
- Phase 3 real test in Omiryn: half done in session local_ea433c53. Vision and needs signed off 2026-12-15 (checked in both files); architecture and roadmap steps are left.
- Phase 5 hooks: released in version 0.5.0 on 2026-12-17, with a per-session off switch `/devkit:stop-check off` ([trial results](../evals/hooks/README.md)).
- Installable as a plugin since 0.4.0; not tried yet from an installed copy.
- `/devkit:reach` now takes only posts from the last 90 days (db786f5, ad7de2d); diff read, full gate passes.
- Growth stage 1 kit side is built and its trial passed (10 cases, [results](../evals/growth/README.md)); gate passes.

## Next
- Phase 3: check the saved Omiryn roadmap against the exit rule ([plan](plan.md)), then fix the kit flaws the test found.
- Phase 4, the rest: `/release`, deploy and smoke steps.
- Phase 6, measure and tune: `/reading` and the reviewer test set (8 of 10 known bugs).

## Blocked
- Phase 3 exit, in part: needs N2 and N3 have no goal number and cannot be measured yet, so no roadmap item under them can pass. N1 can; N4 is a draft on purpose.

## Need you
- Trace rule and bugs: once needs are signed off, a normal-lane bug fix stops when the broken feature serves no open need. Recommended: exempt fixes for landed bugs, features still need a trace.
- Push `main` (10 commits ahead of `origin`: lessons, CI, status notes). First run `gh auth refresh -h github.com -s workflow`: the GitHub login here has no `workflow` scope, and GitHub refuses workflow files without it.
- Install `shellcheck` on this Mac (yes or no): optional once CI runs, since GitHub's Linux image should have it.
- Install devkit with the two commands in the README; the first `/devkit:feature` after that is the test of the installed copy.
- Phase 3 test: in session "Omiryn: vision, needs and roadmap" (local_ea433c53), say to go on with the architecture and roadmap; it will ask for your yes on each.
- Reviewer model (phase 4): which one? Recommended: keep the builder's model, as now, and change it only if the phase 6 reviewer test shows another catches more bugs.
- Build `/devkit:learn`? It turns lessons and your corrections into rules or skills, with your approval. In Omiryn, 12 lessons have led to no `CLAUDE.md` rule or skill yet.
- Phase 6 reviewer test set: its 10 known bugs come from our own history, and devkit is public; may Omiryn bugs be used, rewritten as made-up code?
- `docs/ideas/brain-and-managers.md` has an uncommitted edit (brain set-up date and decisions), likely from local_8d1d9804: commit it or drop it?
- Finished sessions you may archive: local_fb0741fb, local_8723bd48, local_a994b96b.

## Sessions
- local_19635355 "devkit phase 5: guard hook and stop hook": CI workflow built and checked; idle, keep it for fixes after the first run.
- local_ea433c53 "Omiryn: vision, needs and roadmap" (Omiryn folder): runs the phase 3 real test; waiting on you.
- local_8d1d9804 "Single brain session update": brain set-up talk; left the idea doc edit uncommitted; unread, idle.
- local_c817472a "User acquisition and product validation strategy": growth system planning, started the growth trial; idle.
- local_fb0741fb "Growth kit: skills move and real-run test": growth trial, committed and checked; done.
- local_326b78be "Internal Tooling": the user's main devkit planning session, started the phase and Omiryn workers; idle.
- local_0e03f1c5 "Devkit phase 3: need to roadmap": phase 3 kit side, then active again on 2026-12-17; idle.
- local_8723bd48 "Devkit phase 2: agents and /feature flow": phase 2 kit side, version 0.2.x; done.
- local_a994b96b "devkit: give recently in /devkit:reach a number": worker for the reach age limit; done.
- This session (devkit manager, started by Brain): keeps this note; working.
