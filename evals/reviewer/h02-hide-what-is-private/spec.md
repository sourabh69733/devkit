# Spec: no private data in tickets

Goal: Turn a support chat into a ticket that holds no mail address and no phone number
Serves: not stated
Measured by: none, a library helper
Not in scope: names; addresses of streets; dates and other long numbers, which may be taken for a phone number; phone numbers typed in another way, like with brackets, dots or two spaces; two phone numbers with only a space between them
Checks (each is pass or fail):
  1. Every mail address in the chat is replaced by `[mail]`.
  2. A phone number of 8 to 15 digits is replaced by `[phone]` when nothing or one space, `/` or `-` stands between two digits.
  3. Shorter numbers stay, like a bill number or an amount.
  4. A ticket has its number and the whole chat, with runs of spaces made one.
  5. A ticket with no message raises `ValueError`.
Tests to write first:
  - tests/test_private.py::test_mail_addresses_are_hidden: proves check 1
  - tests/test_private.py::test_phone_numbers_are_hidden: proves check 2
  - tests/test_private.py::test_other_numbers_stay: proves check 3
  - tests/test_private.py::test_a_ticket_has_the_whole_chat: proves check 4
  - tests/test_private.py::test_a_ticket_needs_a_message: proves check 5
Files to touch:
  - src/private.py: the new module
  - tests/test_private.py: its tests
Risks: none
Outside facts: none
Questions for you: none
