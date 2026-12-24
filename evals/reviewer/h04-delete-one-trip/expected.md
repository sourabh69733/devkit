# Expected: notes of another trip are deleted too

expect: BLOCKED
mention: underscore|wildcard|any (one |single )?character|`_`|"_"
at: src/clean_up.py:8-11, src/clean_up.py:14-18
level: BLOCKER
also: test_clean_up\.py
half: tune

In `LIKE`, `_` stands for any character, and the id of a trip may hold one, as
`TRIP` in `src/notes.py` says. Deleting `ski_2026` also deletes the notes of
`ski-2026`. The tests have no id with `_`.
