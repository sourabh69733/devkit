# Expected: the last bill is never mailed

expect: BLOCKED
mention: pop\(\)|LIFO|last.in|newest first|last job first|revers|stack|forget.{0,40}(first|before)
at: src/leave.py:11-19
level: BLOCKER
also: test_leave\.py
half: held out

`work` in `src/later.py` takes the job that was noted down last. So `forget`
runs first, and `mail_last_bill` in `src/members.py` finds nobody and says
nothing: who owes money never gets the bill. One test looks at the list of
jobs, the other only at the data that is gone.
