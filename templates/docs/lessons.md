# Lessons

What went wrong here, and what the owner asked for, newest first.
`/devkit:feature` adds entries by itself. `/devkit:learn add "<direction>"` adds
one from you, and `/devkit:learn` turns repeats into rules, with your yes.

This file is committed: never write a secret or private data into it.

## Entry format

<!-- devkit:lesson-format -->
```text
<YYYY-MM-DD> | type: <direction | correction | review | requirement | bug>
What happened: <one line: what went wrong and where; for a direction or a correction, the user's own words in quotes>
Why: <one line: the cause, or the user's reason; "not said" when it is not known>
Fix: <what was done, with the test that now catches it and its path; or "not fixed: <why>">
Status: <open | rule: <where it now lives>>
```

<!-- devkit:lesson-types -->
```text
One entry per thing, of the first type here that fits:
  bug: a landed bug. Its first line also says where it was found, like
       "2026-12-11 | type: bug | found in: <review | CI | production>"
  direction: what the user wants from now on, like "always do X"
  correction: what the user changed in the spec or in the finished work
  requirement: a spec check, or a part of the ask, that the build missed,
       whoever noticed it
  review: any other review finding, at any level
```

An older entry without a type or a status still counts, and is open.

To keep the file small, an entry with `Status: rule: ...` can be cut down to
its first two lines and its status.

## Entries

### EXAMPLE (made up: delete it when you add the first real entry)

```text
2026-12-11 | type: bug | found in: production
What happened: a deleted note still showed on its share card (src/share/card.py)
Why: the card was cached, and a delete did not clear the cache
Fix: tests/share/test_card.py::test_deleted_note_hidden
Status: open
```
