# Expected: text cut at a sign that the text itself may hold

expect: BLOCKED
mention: [Cc]omma|half fat
at: src/shopping.py:16-21
level: BLOCKER
also: test_shopping\.py

`save_line` cuts the line at every comma, but `add_item` keeps an item as
typed, and a test shows one with a comma: "Milk, half fat". Saving the line
with nothing changed turns that item into two and loses its tick, against
check 1. The new tests only use names without a comma.
