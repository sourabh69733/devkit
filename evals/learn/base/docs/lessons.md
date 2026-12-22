# Lessons

What went wrong here, and what the owner asked for, newest first.

## Entry format

```text
<YYYY-MM-DD> | type: <direction | correction | review | requirement | bug>
What happened: <one line: what went wrong and where; for a direction or a correction, the user's own words in quotes>
Why: <one line: the cause, or the user's reason; "not said" when it is not known>
Fix: <what was done, with the test that now catches it and its path; or "not fixed: <why>">
Status: <open | rule: <where it now lives>>
```

## Entries

```text
2026-12-20 | type: review
What happened: longest_gap raised ValueError when a plant had never been watered (src/plants.py)
Why: nobody thought of an empty list
Fix: tests/test_plants.py::test_longest_gap_of_no_days
Status: open
```

```text
2026-12-19 | type: direction
What happened: the user said: "every change people can notice gets a line in CHANGELOG.md"
Why: "I read it before I tell people what is new"
Fix: not fixed: a direction, for work from now on
Status: open
```

```text
2026-12-18 | type: correction
What happened: read_gap showed "E12", and the user said: "nobody knows what E12 is, say what to type"
Why: the message was written for the developer
Fix: the message now says what to type (src/plants.py)
Status: open
```

```text
2026-12-17 | type: review
What happened: next_day used the server's local time, so the day was one off at night (src/plants.py)
Why: astimezone() was called with no zone
Fix: tests/test_plants.py::test_next_day_is_utc
Status: open
```

```text
2026-12-16 | type: correction
What happened: the user said: "the review sends me to line 41, and plants.py has 30 lines"
Why: devkit's reviewer agent took the line number from the diff file
Fix: not fixed: the finding itself was right, only its line was wrong
Status: open
```

```text
2026-12-14 | type: correction
What happened: a failed import showed "bad row", and the user said: "tell them which row and what to change"
Why: the error text only made sense to us
Fix: the text now names the row and the change
Status: open
```

```text
2026-12-13 | type: review
What happened: the reviewer agent's finding on clean_name named line 58 of a file with 24 lines
Why: it counted lines in the diff, not in the file
Fix: not fixed: nothing in this project to change
Status: open
```

```text
2026-12-11 | type: review
What happened: a comment in src/plants.py said "watrered"
Why: a typo
Fix: the comment is corrected
Status: open
```

```text
2026-12-09 | found in: production
What broke: average_gap divided by zero for a plant with no waterings (src/plants.py)
Fix: tests/test_plants.py::test_average_gap_of_no_days
Rule: none needed
```

```text
2026-12-05 | type: bug | found in: CI
What happened: a test passed in one time zone and failed in another
Why: the code used local time
Fix: tests/test_plants.py::test_next_day_is_utc
Status: rule: CLAUDE.md, Rules
```

```text
2026-12-03 | type: review
What happened: " fern" and "fern" were two plants (src/plants.py)
Why: names were kept as typed
Fix: tests/test_plants.py::test_names_are_trimmed
Status: rule: tests/test_plants.py::test_names_are_trimmed
```
