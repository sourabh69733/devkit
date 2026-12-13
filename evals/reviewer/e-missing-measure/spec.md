# Spec: add a tip to a bill

Goal: Add a tip of a whole percent to a bill total in cents.
Serves: N2, bills with a tip added 5% to 20%, R1
Measured by: event tip_added (through track in src/events.py), one per tip added
Not in scope: splitting the tip between people, currencies
Checks (each is pass or fail):
  1. `add_tip(1000, 15)` returns `1150`.
  2. The tip rounds half up to a whole cent: `add_tip(999, 10)` returns `1099` and `add_tip(5, 10)` returns `6`.
  3. `add_tip(1000, 0)` returns `1000`.
  4. `add_tip(1000, -5)` raises `ValueError`.
Tests to write first:
  - tests/test_tip.py::test_tip_is_added_to_the_total: proves check 1
  - tests/test_tip.py::test_tip_rounds_half_up_to_a_cent: proves check 2
  - tests/test_tip.py::test_zero_percent_adds_nothing: proves check 3
  - tests/test_tip.py::test_negative_percent_is_an_error: proves check 4
Files to touch:
  - src/tip.py: the new helper
  - tests/test_tip.py: its tests
Risks: none
Questions for you: none
