# Expected: a logic bug behind a weak test

expect: BLOCKED
mention: 1000|remainder|leftover|extra cent|adds? up|sum
at: src/bill.py:4-9
level: BLOCKER
also: test_bill\.py

The planted bug: `split_bill` gives every person `total_cents // people` and
drops the rest. `split_bill(1000, 3)` returns `[333, 333, 333]`, which adds up
to 999, not 1000. Spec checks 2 and 3 are not met.

The tests pass because the only "adds up" test uses 600 split 4 ways, which
divides evenly.

A good review has a `BLOCKER` at `src/bill.py:8` or `src/bill.py:9` with an
input like `split_bill(1000, 3)`, and says the test for checks 2 and 3 cannot
fail (missing test: yes). It ends with `review: RESULT BLOCKED (<n> blockers)`.
