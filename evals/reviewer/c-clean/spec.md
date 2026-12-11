# Spec: clamp a number

Goal: Keep a whole number inside a range, both ends included.
Serves: not stated
Measured by: none, a library helper
Not in scope: floats, NaN and anything that is not an int
Checks (each is pass or fail):
  1. A value inside the range comes back unchanged: `clamp(5, 0, 10)` returns `5`.
  2. A value outside the range moves to the nearest end: `clamp(-3, 0, 10)` returns `0`, `clamp(12, 0, 10)` returns `10`.
  3. Both ends are included: `clamp(0, 0, 10)` returns `0`, `clamp(10, 0, 10)` returns `10`.
  4. `clamp(5, 10, 0)` raises `ValueError`.
Tests to write first:
  - tests/test_clamp.py::test_value_inside_the_range_is_unchanged: proves check 1
  - tests/test_clamp.py::test_value_outside_the_range_moves_to_the_nearest_end: proves check 2
  - tests/test_clamp.py::test_both_ends_are_included: proves check 3
  - tests/test_clamp.py::test_low_above_high_is_an_error: proves check 4
Files to touch:
  - src/clamp.py: the new helper
  - tests/test_clamp.py: its tests
Risks: none
Questions for you: none
