# Spec: take a discount off a price

Goal: Work out a discount in whole cents
Serves: not stated
Measured by: none, a library helper
Not in scope: a negative price
Checks (each is pass or fail):
  1. `discount(2000, 15)` returns `300`.
  2. Half a cent always goes up: `discount(150, 1)` returns `2`.
  3. Less than half a cent goes down: `discount(140, 1)` returns `1`.
  4. A percent under 0 or over 100 raises `ValueError`.
Tests to write first:
  - tests/test_discount.py::test_a_share_of_the_price: proves check 1
  - tests/test_discount.py::test_half_a_cent_goes_up: proves check 2
  - tests/test_discount.py::test_less_than_half_a_cent_goes_down: proves check 3
  - tests/test_discount.py::test_a_percent_out_of_range_is_an_error: proves check 4
Files to touch:
  - src/discount.py: the new helper
  - tests/test_discount.py: its tests
Risks: none
Outside facts: none
Questions for you: none
