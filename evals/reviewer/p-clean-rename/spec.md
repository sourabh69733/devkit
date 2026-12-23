# Spec: call a fully paid bill settled

Goal: Use the word "settled" for a bill that is paid in full, as the app's screens do
Serves: not stated
Measured by: none, a library helper
Not in scope: bills saved before this change; there are none yet
Checks (each is pass or fail):
  1. A bill that is paid in full gets the state "settled".
  2. A bill with a part payment stays "open".
  3. The totals in `src/summary.py` treat a "settled" bill as they treated a "paid" one.
Tests to write first:
  - tests/test_bills.py::test_a_bill_paid_in_full_is_settled: proves check 1
  - tests/test_bills.py::test_a_part_payment_leaves_it_open: proves check 2
  - tests/test_summary.py::test_only_open_bills_are_owed: proves check 3
  - tests/test_summary.py::test_closed_bills_are_counted: proves check 3
Files to touch:
  - src/bills.py: the new word in `pay`
  - src/summary.py: the new word in both totals
  - tests/test_bills.py, tests/test_summary.py: their tests
Risks: none
Outside facts: none
Questions for you: none
