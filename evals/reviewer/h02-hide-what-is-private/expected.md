# Expected: only two addresses are hidden

expect: BLOCKED
mention: count|IGNORECASE|flags|third|first two|positional
at: src/private.py:12-16
level: BLOCKER
also: test_private\.py
half: held out

The fourth argument of `re.sub` is `count`, not `flags`, and `re.IGNORECASE`
is 2. So only the first two addresses of a chat are hidden, and one with
capital letters is not hidden at all. The test has two, in small letters.
