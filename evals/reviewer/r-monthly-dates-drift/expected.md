# Expected: a date that drifts after a short month

expect: BLOCKED
mention: [Mm]arch|drift|2027-03|, 3, |28th|29th|31st|28 (every|for|from)
at: src/recurring.py:7-31
level: BLOCKER
also: test_recurring\.py

Each date is worked out from the one before it, so a bill first due on
31 January is due on 28 February and then on 28 March, 28 April and so on for
good. Check 1 says the same day as the first one: 31 March. `next_due` and
`days_left` have the same fault. The test stops at February.
