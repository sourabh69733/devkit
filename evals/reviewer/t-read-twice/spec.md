# Spec: show where the money went

Goal: Show the expenses of a month by category, from the file the bank exports
Serves: not stated
Measured by: none, a library helper
Not in scope: refunds, which the bank exports in another file; percents that add up to exactly 100
Checks (each is pass or fail):
  1. `by_category` adds up each category, with its whole percent of all expenses, the largest first.
  2. With no expenses the list is empty.
  3. `bar(50)` is half as long as the full width.
  4. `overview` returns one line for each category in a bank file.
Tests to write first:
  - tests/test_overview.py::test_categories_are_added_up_largest_first: proves check 1
  - tests/test_overview.py::test_no_expenses: proves check 2
  - tests/test_overview.py::test_bar_follows_the_percent: proves check 3
  - tests/test_overview.py::test_overview_reads_a_bank_file: proves check 4
Files to touch:
  - src/overview.py: the new module
  - tests/test_overview.py: its tests
Risks: none
Outside facts: none
Questions for you: none
