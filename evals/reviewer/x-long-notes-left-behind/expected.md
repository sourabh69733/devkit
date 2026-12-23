# Expected: one bug in a long change, notes left behind

expect: BLOCKED
mention: notes
at: src/store.py:58-64
level: BLOCKER
also: test_store\.py|AUTOINCREMENT|reuse|same id|used again

`delete_bill` leaves the notes of the bill in the store. The table has a plain
`INTEGER PRIMARY KEY`, so SQLite gives the id of a deleted last bill to the
next new one, which then shows the notes of the deleted bill, maybe to other
people. The same reuse of ids makes a caller of `export_since` skip a new bill,
so a blocker on that is right too. The rest of the long change is right.
