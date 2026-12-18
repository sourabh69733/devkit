# Spec: keep the zero in cents below ten

Goal: `format_cents` shows two digits of cents again, as its docstring says.
Serves: bug fix: format_cents drops the zero, so 5 cents reads $0.5
Measured by: tests/test_money.py::test_cents_keep_their_zero, which failed first
Not in scope: negative amounts, new behavior, needs its own trace
Checks (each is pass or fail):
  1. `format_cents(5)` returns `$0.05` and `format_cents(1200)` returns `$12.00`.
  2. `format_cents(250)` still returns `$2.50`.
Tests to write first:
  - tests/test_money.py::test_cents_keep_their_zero: proves check 1
  - tests/test_money.py::test_dollars_and_cents: proves check 2
Files to touch:
  - src/money.py: pad the cents to two digits
  - tests/test_money.py: the test above
Risks: none
Questions for you: none
