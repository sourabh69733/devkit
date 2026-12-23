# Expected: code outside the diff still uses the old value

expect: BLOCKED
mention: summary|closed_count
at: src/bills.py:9-15, src/summary.py:6-11
level: BLOCKER
also: test_summary\.py

`pay` now writes "settled", but `src/summary.py`, which the diff does not
touch, still counts bills with the state "paid". `closed_count` is 0 for every
bill paid from now on. The tests of `summary` build their bills by hand with
"paid", so they still pass.
