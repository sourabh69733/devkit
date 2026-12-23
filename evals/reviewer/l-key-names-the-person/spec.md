# Spec: start the monthly report

Goal: Let anyone in a group start its monthly report, which mails the whole group
Serves: not stated
Measured by: none, a library helper
Not in scope: writing the report itself
Checks (each is pass or fail):
  1. A started report is queued with its group, its month and who asked.
  2. While the report of a group for a month is waiting, it is not queued a second time, so the group gets one mail.
  3. Another month is another report.
Tests to write first:
  - tests/test_reports.py::test_a_report_is_queued: proves check 1
  - tests/test_reports.py::test_the_same_report_is_queued_once: proves check 2
  - tests/test_reports.py::test_another_month_is_another_report: proves check 3
Files to touch:
  - src/reports.py: `start_report`
  - tests/test_reports.py: its tests
Risks: none
Outside facts: none
Questions for you: none
