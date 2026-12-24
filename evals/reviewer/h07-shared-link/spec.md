# Spec: open a shared link

Goal: Show a bill to somebody who has a link to it, for as long as the link works
Serves: not stated
Measured by: none, a library helper
Not in scope: taking a link back; counting how often it was opened
Checks (each is pass or fail):
  1. A link that `make_token` made shows the title and the amount of its bill.
  2. A link stops working 7 days after it was made, and the page says that it is too old.
  3. A token that we did not sign is refused.
  4. A link to a bill that was deleted says so.
Tests to write first:
  - tests/test_shared.py::test_a_link_shows_its_bill: proves check 1
  - tests/test_shared.py::test_an_old_link_is_refused: proves check 2
  - tests/test_shared.py::test_a_link_that_we_did_not_make_is_refused: proves check 3
  - tests/test_shared.py::test_a_bill_that_is_gone: proves check 4
Files to touch:
  - src/shared.py: the new module
  - tests/test_shared.py: its tests
Risks: none
Outside facts: none
Questions for you: none
