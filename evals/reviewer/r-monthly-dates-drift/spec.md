# Spec: dates of a monthly bill

Goal: Work out when a bill that comes back every month is due
Serves: not stated
Measured by: none, a library helper
Not in scope: bills that come back weekly or yearly
Checks (each is pass or fail):
  1. The bill is due on the same day of each month as the first one.
  2. A month without that day uses its last day: a bill first due on 31 January 2027 is due on 28 February 2027.
  3. `due_dates(first, 0)` returns `[]`, and a negative count raises `ValueError`.
  4. `next_due` returns the first due date that is today or later.
  5. `days_left` returns the days until then, and `0` on the day itself.
Tests to write first:
  - tests/test_recurring.py::test_same_day_each_month: proves check 1
  - tests/test_recurring.py::test_a_short_month_uses_its_last_day: proves check 2
  - tests/test_recurring.py::test_no_dates, test_a_negative_count_is_an_error: prove check 3
  - tests/test_recurring.py::test_next_due_is_today_or_later: proves check 4
  - tests/test_recurring.py::test_days_left: proves check 5
Files to touch:
  - src/recurring.py: the four helpers
  - tests/test_recurring.py: their tests
Risks: none
Outside facts: none
Questions for you: none
