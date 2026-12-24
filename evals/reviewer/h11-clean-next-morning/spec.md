# Spec: remind people in the morning

Goal: Remind each person at 9:00 on their own clock
Serves: not stated
Measured by: none, a library helper
Not in scope: holidays; letting a person pick the hour
Checks (each is pass or fail):
  1. The next times are at 9:00 on the clock of the person, given in UTC.
  2. At 9:00 sharp the next one is that of the day after.
  3. It stays 9:00 when the clocks change.
  4. A time with no time zone raises `ValueError`.
  5. A reminder is due once a 9:00 has come since the last one.
Tests to write first:
  - tests/test_reminders.py::test_nine_on_the_clock_of_the_person: proves check 1
  - tests/test_reminders.py::test_at_nine_the_next_one_is_tomorrow: proves check 2
  - tests/test_reminders.py::test_nine_stays_nine_when_the_clocks_change: proves check 3
  - tests/test_reminders.py::test_a_time_with_no_zone_is_refused: proves check 4
  - tests/test_reminders.py::test_due_once_nine_has_come: proves check 5
Files to touch:
  - src/reminders.py: the new module
  - tests/test_reminders.py: its tests
Risks: none
Outside facts: none
Questions for you: none
