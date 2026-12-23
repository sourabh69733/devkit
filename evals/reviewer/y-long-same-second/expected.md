# Expected: one bug in a long change, a bill left out

expect: BLOCKED
mention: same second|same `?saved_at|equal|`?>=`?|strictly|saved_at >
at: src/export.py:8-19
level: BLOCKER
also: test_export\.py

`export_since` asks for `saved_at > cursor`, and `saved_at` is in whole
seconds. A bill saved in the same second as the last one exported, but after
the call, is never handed out. Check 4 says no bill is missed. The rest of the
long change is right.
