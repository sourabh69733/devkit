# Spec: a summary of what a group spent

Goal: Show one friendly sentence about the bills on top of the page of a group
Serves: not stated
Measured by: none, a library helper
Not in scope: other languages; keeping a summary for the next time the page is opened
Checks (each is pass or fail):
  1. With bills, the summary is the sentence that the model writes.
  2. With no bills, no model is called.
  3. A person with no paid call left today gets the plain summary.
  4. When the model fails, the plain summary shows.
  5. A call holds the last 50 bills at most.
Tests to write first:
  - tests/test_summary.py::test_the_model_writes_the_summary: proves check 1
  - tests/test_summary.py::test_no_bills_need_no_model: proves check 2
  - tests/test_summary.py::test_plain_when_no_paid_call_is_left: proves check 3
  - tests/test_summary.py::test_plain_when_the_model_fails: proves check 4
  - tests/test_summary.py::test_a_call_holds_the_last_bills_only: proves check 5
Files to touch:
  - src/summary.py: the new module
  - tests/test_summary.py: its tests
Risks: each call costs money; `src/limits.py` holds how many one person gets in a day
Outside facts: none
Questions for you: none
