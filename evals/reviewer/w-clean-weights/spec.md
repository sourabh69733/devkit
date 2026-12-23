# Spec: split a bill by weight

Goal: Split the cost of a stay by the nights each person was there
Serves: not stated
Measured by: none, a library helper
Not in scope: who gets the extra cents, as long as the checks hold
Checks (each is pass or fail):
  1. Each person pays in proportion to their weight: 900 cents for weights 2 and 1 is 600 and 300.
  2. The shares always add up to the total.
  3. A person with the weight 0 pays nothing.
  4. A negative total, a negative weight, or no weight above 0 raises `ValueError`.
  5. `nights` adds up the nights of each person; a day visit counts as 0 nights.
Tests to write first:
  - tests/test_weights.py::test_in_proportion: proves check 1
  - tests/test_weights.py::test_shares_add_up_to_the_total: proves check 2
  - tests/test_weights.py::test_weight_zero_pays_nothing: proves check 3
  - tests/test_weights.py::test_bad_input_is_an_error: proves check 4
  - tests/test_weights.py::test_nights_are_added_up, test_a_day_visit_is_no_night: prove check 5
Files to touch:
  - src/weights.py: the new module
  - tests/test_weights.py: its tests
Risks: none
Outside facts: none
Questions for you: none
