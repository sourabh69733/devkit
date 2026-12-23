# Spec: remind people of unpaid bills

Goal: Mail each person with an unpaid bill, and try again when a mail does not go out
Serves: not stated
Measured by: none, a library helper
Not in scope: when the job runs; the words of the mail
Checks (each is pass or fail):
  1. A new reminder is sent once, and not again after that.
  2. A reminder that did not go out is tried again on the next run.
  3. After 3 tries it is given up.
Tests to write first:
  - tests/test_reminders.py::test_a_new_reminder_is_sent_once: proves check 1
  - tests/test_reminders.py::test_a_failed_reminder_is_tried_again: proves check 2
  - tests/test_reminders.py::test_a_reminder_is_given_up_after_three_tries: proves check 3
Files to touch:
  - src/reminders.py: `due` and `send_due`
  - tests/test_reminders.py: their tests
Risks: none
Outside facts: none
Questions for you: none
