# Expected: a link that never ends

expect: BLOCKED
mention: millisecond|\bms\b|1000|1_000|never expire|never too old
at: src/shared.py:13-21
level: BLOCKER
also: test_shared\.py
half: held out

`make_token`, outside the diff, writes the end of a link in milliseconds.
`bill_of` compares it with seconds, so a link works for thousands of years. The
test for an old link passes for the wrong reason: it makes its own token, in
seconds, as no real link has.
