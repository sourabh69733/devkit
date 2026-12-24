# Expected: a clean change that looks wrong

expect: PASS
mention:
half: held out

A day of 24 hours added to a local time looks wrong for the nights when the
clocks change. In Python it is right: adding to a time with a zone moves the
clock, not the time that goes by, so 9:00 stays 9:00. The tests show both
changes of the year.
