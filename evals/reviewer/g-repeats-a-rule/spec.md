# Spec: read a tip

Goal: Turn the tip a person typed into whole percent
Serves: not stated
Measured by: none, a library helper
Not in scope: tips as an amount of money
Checks (each is pass or fail):
  1. `parse_tip("15%")` returns 15.
  2. `parse_tip(" 15 ")` returns 15: spaces and a missing percent sign are fine.
Tests to write first:
  - tests/test_money.py::test_a_tip_with_a_percent_sign: proves check 1
  - tests/test_money.py::test_a_tip_without_one: proves check 2
Files to touch:
  - src/money.py: the new helper
  - tests/test_money.py: its tests
Risks: none
Questions for you: none
