# Spec: the weekly mail

Goal: Tell people once a week by mail what they owe
Serves: not stated
Measured by: none, a library helper
Not in scope: who fills `OWED`, which comes with the next change; sending again after a failure
Checks (each is pass or fail):
  1. Everybody who owes something gets one mail with the amount, and nobody else does.
  2. At most 5 mails are on their way at the same time.
  3. It is one of the nightly jobs, and sends on Mondays only.
Tests to write first:
  - tests/test_weekly.py::test_everybody_who_owes_gets_the_mail: proves check 1
  - tests/test_weekly.py::test_at_most_five_at_the_same_time: proves check 2
  - tests/test_weekly.py::test_it_runs_with_the_nightly_jobs_on_mondays: proves check 3
Files to touch:
  - src/weekly.py: the new module
  - tests/test_weekly.py: its tests
Risks: the post service may be down; the owner has to hear of it, like of any job that fails
Outside facts: none
Questions for you: none
