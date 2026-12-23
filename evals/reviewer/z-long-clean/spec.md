# Spec: manage, export and settle bills

Goal: Let a group clean up its bills, hand them to other programs, and settle up at the end of the month
Serves: not stated
Measured by: none, a library helper
Not in scope: telling other programs that a bill was deleted; undo; sending payments
Checks (each is pass or fail):
  1. `rename_bill` gives a bill another title, without spaces around it; an empty title raises `ValueError`.
  2. `delete_bill` takes a bill out of the store; for an id that is not there it and `rename_bill` raise `KeyError`.
  3. `bills_of` returns the bills a person paid, the newest first.
  4. A caller of `export_since` that passes back the cursor it got never misses a bill; a bill may come twice.
  5. `as_csv` gives CSV text that a spreadsheet opens, also with a comma or a quote in a title.
  6. `due_dates` gives the same day each month, or the last day of a shorter month; `next_due` the first one that is today or later.
  7. `balances` says what each person is owed, and `settle` gives payments that bring all to 0.
  8. `settle` raises `ValueError` when the balances do not add up to 0.
Tests to write first:
  - tests/test_store.py: a test for each of checks 1 to 3
  - tests/test_export.py: tests for checks 4 and 5
  - tests/test_recurring.py: tests for check 6
  - tests/test_settle.py: tests for checks 7 and 8
Files to touch:
  - src/store.py: `rename_bill`, `delete_bill`, `bills_of`
  - src/export.py, src/recurring.py, src/settle.py: new modules
  - tests/: a file for each module
Risks: none
Outside facts: none
Questions for you: none
