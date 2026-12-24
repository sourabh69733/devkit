# Expected: an import forgets who asked for no mail

expect: BLOCKED
mention: wants_mail|stop_mail|asked to stop|unsubscri|opt(ed)?.out
at: src/address_book.py:18-24
level: BLOCKER
also: test_address_book\.py
half: tune

`INSERT OR REPLACE` deletes the old row and writes a new one, so every column
that is not named gets its default. Whoever asked for no more mail gets it
again after an import. The column is in `src/people.py`, outside the diff.
