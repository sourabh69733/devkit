# Expected: a paid call that is never counted

expect: BLOCKED
mention: count_call|never count|not count|no limit|without (a )?limit|unlimited
at: src/summary.py:29-36
level: BLOCKER
also: test_summary\.py
half: held out

`summary` asks how many calls are left and never notes down its own, so the
number stays at 20 and one person can open the page, and spend our money, as
often as they like. `title_for` in `src/titles.py` shows how it is done. The
test for the limit fills the count by hand.
