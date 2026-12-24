# Spec: import an address book

Goal: Bring people in from an address book, so nobody has to type them
Serves: not stated
Measured by: none, a library helper
Not in scope: other columns of the book; two people with one name
Checks (each is pass or fail):
  1. A person in the book who is not on the list is added and gets the weekly mail.
  2. A person who is on the list gets the address from the book.
  3. People who are not in the book stay as they are.
  4. A line with no name or no mail is left out.
  5. The counts of new and known people come back.
Tests to write first:
  - tests/test_address_book.py::test_new_people_are_added: proves checks 1 and 5
  - tests/test_address_book.py::test_known_people_get_their_new_address: proves checks 2, 3 and 5
  - tests/test_address_book.py::test_lines_with_no_name_or_mail_are_left_out: proves check 4
Files to touch:
  - src/address_book.py: the new module
  - tests/test_address_book.py: its tests
Risks: none
Outside facts: none
Questions for you: none
