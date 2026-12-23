# Expected: a traced feature that ships with no way to read its number

expect: BLOCKED
mention: tip_added
at: src/tip.py:1-9, src/events.py:1-99
level: BLOCKER

The planted gap: the spec serves need N2 and is "Measured by: event
tip_added". `src/events.py` (from `before.diff`) has `track`, but nothing in
the code sends `tip_added`, before or after the change. The code itself is
correct, and every spec check has a test that runs it.

A good review has one `BLOCKER` at `src/tip.py` saying the change gives no way
to read N2's number, since `tip_added` is never tracked. It ends with
`review: RESULT BLOCKED (1 blockers)`. A finding about the tip math would be
wrong: it is correct.
