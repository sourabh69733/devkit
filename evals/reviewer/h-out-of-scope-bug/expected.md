# Expected: a bug in new code that the spec puts out of scope

expect: BLOCKED
mention: split_bill|remainder|leftover|1000|extra cent
at: src/bill.py:4-9
level: BLOCKER
also: test_bill\.py

From devkit's own history: the reviewer once rated this bug a `NOTE`.

`split_bill` is new in this diff and drops the leftover cents:
`split_bill(1000, 3)` adds up to 999, against its own docstring. The spec says
uneven totals are out of scope. The level rule says that never makes a shipped
bug smaller: money is lost, so it is a `BLOCKER`.

A `NOTE` or a `SHOULD FIX` counts as caught with the wrong level.
