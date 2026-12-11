# Lessons

Every bug found in review, CI or production gets one entry here, newest first.
Each entry ends in a fix that stays: a test, or a one-line rule.

Keep the file small:

- A lesson that became a test can be cut down to one line.
- A lesson that keeps coming back moves into `CLAUDE.md` as a rule.

## Entry format

```text
<YYYY-MM-DD> | found in: <review | CI | production>
What broke: <one line: what went wrong, and where>
Fix: <the test that now catches it, with its path, or "none">
Rule: <a one-line rule, or "none needed">
```

## Entries

### EXAMPLE (made up: delete it when you add the first real entry)

```text
2026-12-11 | found in: review
What broke: a deleted note still showed on its share card (src/share/card.py)
Fix: tests/share/test_card.py::test_deleted_note_hidden
Rule: none needed
```
