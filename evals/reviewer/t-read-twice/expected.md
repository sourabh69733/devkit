# Expected: a one-time stream read twice

expect: BLOCKED
mention: generator|[Ii]terator|exhaust|twice|consumed|empty
at: src/overview.py:9-30
level: BLOCKER
also: test_overview\.py

`read_expenses` gives the rows one by one and can be read once. `by_category`
reads them for the total and then again for the categories, so `overview` is
always empty for a real file. The tests give `by_category` a list, and the one
test of `overview` also passes with no lines at all.
