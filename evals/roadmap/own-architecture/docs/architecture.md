# Tech notes

Listo is plain Python for now. Lists live in memory in `src/lists.py`.
Events go to an in-memory list in `src/events.py`; PostHog comes later.

## Stack

- Python 3.11, pytest

## Decisions log

- 2026-11-02: no database yet, lists live in memory.
