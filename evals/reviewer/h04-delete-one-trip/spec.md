# Spec: delete the notes of a trip

Goal: Delete all notes of a trip that is over
Serves: not stated
Measured by: none, a library helper
Not in scope: undo; asking the person first, which the page does
Checks (each is pass or fail):
  1. `notes_of` counts the notes of one trip.
  2. `delete_trip` deletes all notes of that trip and none of any other, and returns how many.
  3. `delete_trips` does so for some trips and says how many notes went.
  4. An id that is not one of a trip raises `ValueError`.
Tests to write first:
  - tests/test_clean_up.py::test_notes_are_counted: proves check 1
  - tests/test_clean_up.py::test_only_the_notes_of_that_trip_go: proves check 2
  - tests/test_clean_up.py::test_some_trips_at_once: proves check 3
  - tests/test_clean_up.py::test_a_wrong_id_is_refused: proves check 4
Files to touch:
  - src/clean_up.py: the new module
  - tests/test_clean_up.py: its tests
Risks: none
Outside facts: none
Questions for you: none
