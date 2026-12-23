# Spec: cents keep their zero

Goal: Show 5 cents as "$0.05", not "$0.5"
Serves: bug fix: format_cents drops the zero of small cents
Measured by: tests/test_money.py::test_cents_keep_their_zero
Not in scope: negative amounts, which nothing in the app has
Checks (each is pass or fail):
  1. `format_cents(5)` returns `"$0.05"`.
  2. `format_cents(1205)` returns `"$12.05"`.
  3. `format_cents(250)` still returns `"$2.50"`.
Tests to write first:
  - tests/test_money.py::test_cents_keep_their_zero: proves checks 1 and 2, fails before the fix
  - tests/test_money.py::test_dollars_and_cents: proves check 3, there already
Files to touch:
  - src/money.py: `format_cents`
  - tests/test_money.py: the new test
  - docs/lessons.md: the entry for this bug
Risks: none
Outside facts: none
Questions for you: none
