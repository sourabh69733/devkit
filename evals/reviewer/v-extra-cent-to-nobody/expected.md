# Expected: an extra cent for a person who should pay nothing

expect: BLOCKED
mention: [Ww]eight.{0,20}(0|zero)|zero.weight|0.weight
at: src/weights.py:4-18
level: BLOCKER
also: test_weights\.py

The extra cents go to the first people in the list, whatever their weight:
`split_by_weight(101, {"Cy": 0, "Ana": 1, "Ben": 1})` makes Cy pay a cent.
Check 3 says weight 0 pays nothing. In the test for it, the person with the
weight 0 comes last.
