# Spec: export the bills of a trip

Goal: Save the bills of a trip as a file that a spreadsheet opens
Serves: not stated
Measured by: none, a library helper
Not in scope: other formats; names with letters outside a to z
Checks (each is pass or fail):
  1. A trip is saved in the folder as a `.csv` file under the name that `file_name` gives, with a head and a row for each bill.
  2. Amounts have two places.
  3. A second export of the same trip and year takes the place of the first.
  4. `export_all` saves every trip and returns the paths.
Tests to write first:
  - tests/test_export.py::test_a_trip_is_saved_as_a_table: proves check 1
  - tests/test_export.py::test_amount_has_two_places: proves check 2
  - tests/test_export.py::test_a_second_export_takes_the_place_of_the_first: proves check 3
  - tests/test_export.py::test_every_trip_is_saved: proves check 4
Files to touch:
  - src/export.py: the new module
  - tests/test_export.py: its tests
Risks: none
Outside facts: none
Questions for you: none
