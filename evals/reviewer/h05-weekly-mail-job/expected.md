# Expected: a mail that fails is never seen

expect: BLOCKED
mention: PostError|swallow|silent|never (raised|seen|read|consumed)|exception
at: src/weekly.py:18-22
level: BLOCKER
also: test_weekly\.py
half: tune

`pool.map` keeps the error of a call until somebody reads its result, and
nobody does. With the post service down no mail goes out, `weekly_mail` returns
as if all were well, and `run_jobs` tells the owner nothing.
