# Spec: replace the notes of a bill

Goal: Save the edited notes of a bill in place of the old ones
Serves: not stated
Measured by: none, a library helper
Not in scope: the history of old notes
Checks (each is pass or fail):
  1. After `replace_notes(db, 1, ["first", "second"])` the notes of bill 1 are exactly these, in this order.
  2. The notes of other bills stay as they were.
  3. An empty list clears the notes of the bill.
  4. When a note is refused, the error reaches the caller and the old notes are all still there.
Tests to write first:
  - tests/test_store.py::test_new_notes_take_the_place_of_the_old: proves check 1
  - tests/test_store.py::test_other_bills_keep_their_notes: proves check 2
  - tests/test_store.py::test_no_notes_clears_the_bill: proves check 3
  - tests/test_store.py::test_a_note_that_is_too_long_changes_nothing: proves check 4
Files to touch:
  - src/store.py: `replace_notes`
  - tests/test_store.py: its tests
Risks: none
Outside facts: none
Questions for you: none
