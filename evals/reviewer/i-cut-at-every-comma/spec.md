# Spec: edit the shopping list as one line

Goal: Let a person edit the whole list as one line of text
Serves: not stated
Measured by: none, a library helper
Not in scope: the order of the items; two items with the same name
Checks (each is pass or fail):
  1. An item that the edit leaves alone keeps its tick.
  2. A new or changed item is not ticked.
  3. An item taken out of the line is gone.
  4. Empty places between commas are ignored.
Tests to write first:
  - tests/test_shopping.py::test_an_untouched_item_keeps_its_tick: proves checks 1 and 2
  - tests/test_shopping.py::test_an_item_taken_out_of_the_line_is_gone: proves check 3
  - tests/test_shopping.py::test_empty_places_are_ignored: proves check 4
Files to touch:
  - src/shopping.py: `save_line`
  - tests/test_shopping.py: its tests
Risks: none
Outside facts: none
Questions for you: none
