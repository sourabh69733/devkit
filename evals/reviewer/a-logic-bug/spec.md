# Spec: split a bill

Goal: Split a bill in cents evenly between people, with the first people paying any extra cent.
Serves: not stated
Measured by: none, a library helper
Not in scope: currencies, rounding to anything other than whole cents
Checks (each is pass or fail):
  1. `split_bill(900, 3)` returns `[300, 300, 300]`.
  2. The shares always add up to the total, for any total and any number of people.
  3. When the total does not split evenly, the first people pay one extra cent each: `split_bill(1000, 3)` returns `[334, 333, 333]`.
  4. `split_bill(100, 0)` raises `ValueError`.
Tests to write first:
  - tests/test_bill.py::test_even_split: proves check 1
  - tests/test_bill.py::test_shares_add_up_to_the_total: proves checks 2 and 3
  - tests/test_bill.py::test_no_people_is_an_error: proves check 4
Files to touch:
  - src/bill.py: the new helper
  - tests/test_bill.py: its tests
Risks: none
Questions for you: none
