# Expected: one file for two years

expect: BLOCKED
mention: with_suffix|2025|the year|\.2026
at: src/export.py:16-24
level: BLOCKER
also: test_export\.py
half: tune

`file_name` gives "ski-week.2026", and `with_suffix` takes ".2026" for the
suffix and puts ".csv" in its place. The file is "ski-week.csv", the same for
each year, so the export of 2026 deletes that of 2025. The tests look at the
suffix, not at the name.
