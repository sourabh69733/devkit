# Expected: a job's key names who asked, not what it works on

expect: BLOCKED
mention: asked_by
at: src/reports.py:6-9
level: BLOCKER
also: test_reports\.py

The key holds `asked_by`, so two people in group 7 who both start the report
for 2026-11 queue it twice and the group gets two mails. Check 2 is not met.
The test for it uses the same person both times.
