# Spec: who cooks this week

Goal: Show a group who cooks on which day, with no list to keep
Serves: not stated
Measured by: none, a library helper
Not in scope: swapping a day; people who are away
Checks (each is pass or fail):
  1. Everybody who opens the plan in the same week sees the same one, whatever the order of the names.
  2. Each person cooks as often as the others, give or take one.
  3. The order changes from week to week.
  4. With nobody in the group it raises `ValueError`.
  5. The text has the Monday and a line for each day.
Tests to write first:
  - tests/test_turns.py::test_everybody_sees_the_same_plan_all_week: proves check 1
  - tests/test_turns.py::test_turns_are_shared_out: proves check 2
  - tests/test_turns.py::test_the_order_changes_from_week_to_week: proves check 3
  - tests/test_turns.py::test_nobody_to_cook: proves check 4
  - tests/test_turns.py::test_the_plan_as_text: proves check 5
Files to touch:
  - src/turns.py: the new module
  - tests/test_turns.py: its tests
Risks: none
Outside facts: none
Questions for you: none
