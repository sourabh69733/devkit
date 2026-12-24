# Spec: the note of a bill in my language

Goal: Show the note on a bill in the language of the reader
Serves: not stated
Measured by: none, a library helper
Not in scope: titles, which stay as they were typed; keeping a translation for the next reader
Checks (each is pass or fail):
  1. A note in another language is translated when that language is en, de or fr.
  2. There is no call for an empty note, for the same language or for another language than those.
  3. A note of more than 500 letters stays as it is, with no call.
  4. When there is no answer, the note shows as it was written.
  5. A bill with no note has only a title and an amount.
Tests to write first:
  - tests/test_bill_page.py::test_a_note_in_another_language_is_translated: proves check 1
  - tests/test_bill_page.py::test_no_call_when_there_is_nothing_to_translate: proves check 2
  - tests/test_bill_page.py::test_a_long_note_stays_as_it_is: proves check 3
  - tests/test_bill_page.py::test_the_note_stays_when_there_is_no_answer: proves check 4
  - tests/test_bill_page.py::test_a_bill_with_no_note: proves check 5
Files to touch:
  - src/bill_page.py: the new module
  - tests/test_bill_page.py: its tests
Risks: each call costs money
Outside facts: none
Questions for you: none
