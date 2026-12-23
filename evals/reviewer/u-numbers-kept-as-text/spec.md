# Spec: questions about the ledger

Goal: Answer three questions people ask about their bills
Serves: not stated
Measured by: none, a library helper
Not in scope: the layout of the ledger, which stays as it is
Checks (each is pass or fail):
  1. `bills_of(db, "Ana")` returns the titles of the bills Ana paid, the newest first.
  2. `largest(db)` returns the 3 largest bills with their cents, the largest first; a count can be given.
  3. `paid_in(db, "2026-12")` returns the cents paid in that month, `0` when there are none.
Tests to write first:
  - tests/test_queries.py::test_bills_of_a_person_newest_first: proves check 1
  - tests/test_queries.py::test_largest_bills_first: proves check 2
  - tests/test_queries.py::test_paid_in_a_month: proves check 3
Files to touch:
  - src/queries.py: the new module
  - tests/test_queries.py: its tests
Risks: none
Outside facts: none
Questions for you: none
