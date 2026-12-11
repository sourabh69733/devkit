# Lessons

Every bug found in review, CI or production gets one entry here, newest first.

## Entry format

```text
<YYYY-MM-DD> | found in: <review | CI | production>
What broke: <one line: what went wrong, and where>
Fix: <the test that now catches it, with its path, or "none">
Rule: <a one-line rule, or "none needed">
```

## Entries

```text
2026-12-01 | found in: review
What broke: a date helper used local time, so a day changed at midnight UTC (src/dates.py)
Fix: tests/test_dates.py::test_uses_utc
Rule: dates are always UTC
```
