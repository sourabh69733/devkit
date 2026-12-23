# Spec: show a bill as text

Goal: Show the bill of a group as text that can be pasted in a chat
Serves: not stated
Measured by: none, a library helper
Not in scope: how the columns line up in a font that is not monospace; groups with nobody in them
Checks (each is pass or fail):
  1. The text has the title, a line under it, a line for each person and a total.
  2. People are listed by name, from A to Z.
  3. The shares add up to the total; the first people in the list pay any extra cent.
Tests to write first:
  - tests/test_invoice.py::test_people_are_listed_by_name: proves checks 1 and 2
  - tests/test_invoice.py::test_shares_add_up: proves check 3
Files to touch:
  - src/invoice.py: the new module
  - tests/test_invoice.py: its tests
Risks: none
Outside facts: none
Questions for you: none
