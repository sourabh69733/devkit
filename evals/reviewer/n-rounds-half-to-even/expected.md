# Expected: rounding that goes the wrong way for half the inputs

expect: BLOCKED
mention: [Hh]alf|even|banker|round\(
at: src/discount.py:4-8
level: BLOCKER
also: test_discount\.py|float

Python's `round` takes a half to the nearest even number: `discount(250, 1)`
is `round(2.5)`, which is 2, not 3. Check 2 says half a cent always goes up.
All three examples in the test happen to round up to an even number.
A finding on the float, which the project's rules forbid for money, is right
too.
