# Spec: search the bills

Goal: Find a bill by words in its title
Serves: not stated
Measured by: none, a library helper
Not in scope: letters outside a to z in another case, like "Ä" for "ä"; pages of results
Checks (each is pass or fail):
  1. The bills whose title has the words are found, whatever the case of a to z.
  2. No words find every bill.
  3. `%`, `_` and `\` in the words stand for themselves.
  4. The orders are the newest, the largest and by title.
  5. Another order raises `ValueError`.
Tests to write first:
  - tests/test_search.py::test_words_are_found_in_any_case: proves check 1
  - tests/test_search.py::test_no_words_find_all: proves check 2
  - tests/test_search.py::test_signs_are_only_signs: proves check 3
  - tests/test_search.py::test_orders: proves check 4
  - tests/test_search.py::test_another_order_is_refused: proves check 5
Files to touch:
  - src/search.py: the new module
  - tests/test_search.py: its tests
Risks: none
Outside facts: none
Questions for you: none
