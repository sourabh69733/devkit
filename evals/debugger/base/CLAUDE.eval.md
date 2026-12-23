# Kitty

Rules for anyone, person or agent, working in this repo.

## What this is

A made-up Python library for people who share costs, used to try devkit's
debugger. Stack: Python 3.11, pytest.

## The gate

`scripts/check.sh` is the one gate. Never skip, weaken or edit it.

## Rules

- Code lives in `src/`. Tests live in `tests/`, one file per module, named
  `test_<module>.py`.
- Money is always whole cents in an `int`.
- Every public function has a one-line docstring.

## Commits

- Commit as you go, on the current branch. Never push.
