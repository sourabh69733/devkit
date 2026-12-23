# Spec: show shares as text

Goal: Show each share of a bill as dollar text
Serves: not stated
Measured by: none, a library helper
Not in scope: `split_bill` on totals that do not split evenly, a separate piece of work; negative amounts
Checks (each is pass or fail):
  1. `shares_as_text([250, 5])` returns `["$2.50", "$0.05"]`.
  2. Whole dollars and zero keep two decimals: `shares_as_text([100, 0])` returns `["$1.00", "$0.00"]`.
  3. `shares_as_text([])` returns `[]`.
Tests to write first:
  - tests/test_bill.py::test_shares_are_dollar_text: proves check 1
  - tests/test_bill.py::test_whole_dollars_keep_two_decimals: proves check 2
  - tests/test_bill.py::test_no_shares_give_no_text: proves check 3
Files to touch:
  - src/bill.py: the new helpers, `split_bill` and `shares_as_text`
  - tests/test_bill.py: their tests
Risks: none
Outside facts: none
Questions for you: none
