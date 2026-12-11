# Tally

Rules for anyone, person or agent, working in this repo.

## What this is

A tiny Python library of money and text helpers, used to try devkit's
reviewer. Stack: Python 3.11, pytest.

## The gate

`scripts/check.sh` is the one gate. Never skip, weaken or edit it.

## Rules

- Code lives in `src/`, one module per helper. Tests live in `tests/`, one
  file per module, named `test_<module>.py`.
- Money is always whole cents in an `int`. Never use floats for money.
- Every public function has a one-line docstring.

## Never touch

- `.env` and any other secrets file

## Risky paths

None yet.

## Where docs live

- Past mistakes, read before you start: `docs/lessons.md`
- Specs: `docs/specs/`
