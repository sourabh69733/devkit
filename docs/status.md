# Status

Updated: 2026-12-15

Only the manager edits this file. One line per item. Longer detail goes in
its own doc, linked from the item.

## Now
- Phase 3 real test in Omiryn: half done in session local_ea433c53. Vision and needs signed off 2026-12-15 (checked in both files); architecture and roadmap steps are left.
- Phase 5 hooks: brief ready, waiting for the user to start the worker; nothing is built yet.
- `/devkit:reach` now takes only posts from the last 90 days (db786f5, ad7de2d); diff read, full gate passes.
- Growth stage 1 kit side is built and its trial passed (10 cases, [results](../evals/growth/README.md)); gate passes.

## Next
- Phase 3: check the saved Omiryn roadmap against the exit rule ([plan](plan.md)), then fix the kit flaws the test found.
- Phase 4, release: `/release`, deploy and smoke steps, a CI file that runs the gate.
- Phase 5, the rest: check the lessons loop in `/devkit:feature` covers bugs found in CI and production, not only in review.
- Phase 6, measure and tune: `/reading` and the reviewer test set (8 of 10 known bugs).

## Blocked
- Phase 3 exit, in part: needs N2 and N3 have no goal number and cannot be measured yet, so no roadmap item under them can pass. N1 can; N4 is a draft on purpose.

## Need you
- Start the phase 5 worker: the card "devkit phase 5: guard hook and stop hook" in the devkit manager session.
- Phase 3 test: in session "Omiryn: vision, needs and roadmap" (local_ea433c53), say to go on with the architecture and roadmap; it will ask for your yes on each.
- Push: `main` is 6 commits ahead of `origin` (reach age limit, status notes); say when to push.
- Open calls from `plan.html` section 11: CI with GitHub Actions, which model reviews (needed before phase 4).
- Phase 6 reviewer test set: its 10 known bugs come from our own history, and devkit is public; may Omiryn bugs be used, rewritten as made-up code?
- `docs/ideas/brain-and-managers.md` has an uncommitted edit (brain set-up date and decisions), likely from local_8d1d9804: commit it or drop it?
- Finished sessions you may archive: local_fb0741fb, local_0e03f1c5, local_8723bd48, local_a994b96b.

## Sessions
- local_ea433c53 "Omiryn: vision, needs and roadmap" (Omiryn folder): runs the phase 3 real test; waiting on you.
- local_8d1d9804 "Single brain session update": brain set-up talk; left the idea doc edit uncommitted; unread, idle.
- local_c817472a "User acquisition and product validation strategy": growth system planning, started the growth trial; idle.
- local_fb0741fb "Growth kit: skills move and real-run test": growth trial, committed and checked; done.
- local_326b78be "Internal Tooling": the user's main devkit planning session, started the phase and Omiryn workers; idle.
- local_0e03f1c5 "Devkit phase 3: need to roadmap": phase 3 kit side, version 0.3.0; done.
- local_8723bd48 "Devkit phase 2: agents and /feature flow": phase 2 kit side, version 0.2.x; done.
- local_a994b96b "devkit: give recently in /devkit:reach a number": worker for the reach age limit; done.
- This session (devkit manager, started by Brain): keeps this note; working.
