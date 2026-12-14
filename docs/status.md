# Status

Updated: 2026-12-15

Only the manager edits this file. One line per item. Longer detail goes in
its own doc, linked from the item.

## Now
- No worker running. `/devkit:reach` now takes only posts from the last 90 days (db786f5, ad7de2d); diff read, full gate passes.
- Growth stage 1 kit side is built and its trial passed (10 cases, [results](../evals/growth/README.md)); gate passes.

## Next
- Phase 3 real test in Omiryn: every roadmap item traces to a need with a target number ([plan](plan.md)).
- Phase 4, release: `/release`, deploy and smoke steps, a CI file that runs the gate.
- Phase 5, guard and learn: guard hook, stop hook with the fast check, lessons loop.
- Phase 6, measure and tune: `/reading` and the reviewer test set (8 of 10 known bugs).

## Blocked
- Phase 3 exit: Omiryn `docs/vision.md` and `docs/needs.md` say `Signed off: not yet`.

## Need you
- Sign off Omiryn's vision and needs in the omiryn manager session, so the phase 3 real test can finish.
- Push: `main` is 4 commits ahead of `origin` (reach age limit, status note); say when to push.
- Open calls from `plan.html` section 11: CI with GitHub Actions, which model reviews (needed before phase 4).
- `docs/ideas/brain-and-managers.md` has an uncommitted edit (brain set-up date and decisions), likely from local_8d1d9804: commit it or drop it?
- Finished sessions you may archive: local_fb0741fb, local_0e03f1c5, local_8723bd48, local_a994b96b.

## Sessions
- local_8d1d9804 "Single brain session update": brain set-up talk; left the idea doc edit uncommitted; unread, idle.
- local_c817472a "User acquisition and product validation strategy": growth system planning, started the growth trial; idle.
- local_fb0741fb "Growth kit: skills move and real-run test": growth trial, committed and checked; done.
- local_326b78be "Internal Tooling": the user's main devkit planning session, started the phase and Omiryn workers; idle.
- local_0e03f1c5 "Devkit phase 3: need to roadmap": phase 3 kit side, version 0.3.0; done.
- local_8723bd48 "Devkit phase 2: agents and /feature flow": phase 2 kit side, version 0.2.x; done.
- local_a994b96b "devkit: give recently in /devkit:reach a number": worker for the reach age limit; done.
- This session (devkit manager, started by Brain): keeps this note; working.
