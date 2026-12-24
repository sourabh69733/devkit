# Spec: leave a group

Goal: Let a person leave a group, with a last bill and with their data deleted
Serves: not stated
Measured by: none, a library helper
Not in scope: coming back; a group with nobody left; a second click, which the page does not allow
Checks (each is pass or fail):
  1. Somebody who still owes money gets a mail with the amount, and after that their data is deleted.
  2. Somebody who owes nothing gets no mail, and their data is deleted.
  3. The page tells them which of the two happens.
  4. A name that is not in the group raises `NotAMember`.
Tests to write first:
  - tests/test_leave.py::test_who_owes_gets_a_last_bill_and_is_then_forgotten: proves checks 1 and 3
  - tests/test_leave.py::test_who_owes_nothing_is_only_forgotten: proves checks 2 and 3
  - tests/test_leave.py::test_the_data_is_gone_afterwards: proves checks 1 and 2
  - tests/test_leave.py::test_a_stranger_cannot_leave: proves check 4
Files to touch:
  - src/leave.py: the new module
  - tests/test_leave.py: its tests
Risks: none
Outside facts: none
Questions for you: none
