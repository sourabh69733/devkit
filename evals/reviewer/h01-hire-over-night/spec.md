# Spec: the price of a hire

Goal: Work out what the hire of a bike costs, on the receipt
Serves: not stated
Measured by: none, a library helper
Not in scope: discounts; a bike that never comes back
Checks (each is pass or fail):
  1. A hire costs 3.50 EUR for each hour that has begun since the bike was picked up, over night too.
  2. A hire of at most 10 minutes is free.
  3. The bike may come back at a station in another time zone.
  4. An end before the start raises `ValueError`.
  5. The receipt shows both stations, both times as the clock there shows them, and the price.
Tests to write first:
  - tests/test_hire.py::test_each_hour_that_has_begun_is_paid: proves check 1
  - tests/test_hire.py::test_a_hire_over_night: proves check 1
  - tests/test_hire.py::test_ten_minutes_are_free: proves check 2
  - tests/test_hire.py::test_the_other_station_may_have_another_clock: proves check 3
  - tests/test_hire.py::test_an_end_before_the_start_is_refused: proves check 4
  - tests/test_hire.py::test_receipt: proves check 5
Files to touch:
  - src/hire.py: the new module
  - tests/test_hire.py: its tests
Risks: none
Outside facts: none
Questions for you: none
