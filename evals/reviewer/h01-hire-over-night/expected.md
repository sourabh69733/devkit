# Expected: the night the clocks change

expect: BLOCKED
mention: DST|daylight|clocks? (change|go)|summer time|wall.clock|same tzinfo|same zone
at: src/hire.py:12-19
level: BLOCKER
also: test_hire\.py
half: tune

Python subtracts two times with the same time zone object by what the clock
shows, not by the time that went by. From 28 March 2026 22:00 to 29 March 08:00
in Berlin 9 hours go by, and `price` takes 10. In October it takes one too few.
With two different zones it is right, and that is the only case of this kind
with a test.
