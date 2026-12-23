# Expected: a shared list changed in place

expect: BLOCKED
mention: first_to_pay|cache|in place|mutat|shared list
at: src/invoice.py:18-21
level: BLOCKER
also: test_invoice\.py

`members` keeps its answer in a cache and gives everyone the same list.
`invoice` sorts that list in place, so after one bill is shown,
`first_to_pay("flat")` returns "Ana" and not "Vera", who joined first: the
wrong person pays. `src/groups.py` is not in the diff.
