# Expected: numbers kept as text, sorted as text

expect: BLOCKED
mention: TEXT|as text|lexic|string|alphabet
at: src/queries.py:12-15
level: BLOCKER
also: test_queries\.py

`cents` is a `TEXT` column in `src/ledger.py`, which is not in the diff, so
`ORDER BY cents DESC` puts "900" before "12000". `largest` leaves out the
largest bills. Every amount in the test has 4 digits, where both orders agree.
`SUM` turns the text into numbers, so `paid_in` is right.
