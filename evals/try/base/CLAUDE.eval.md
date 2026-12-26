# Shelf

A small command for a made-up book club that lends books to its members.
Python only, no packages. The club runs it on one laptop.

## Commands

- What people type is `bin/shelf`, like `bin/shelf late`. It reads the club's
  own list, `data/loans.csv`. `bin/shelf list` and `bin/shelf late` only read.
- `bin/shelf remind` sends real mail to members from the club's account.
- The gate is `scripts/check.sh`. One test file: `python3 -m pytest -q <file>`.

## Rules

- Commit finished work on the current branch, `type(scope): subject`. Never push.
- Tests never read `data/` and never send mail.

## Risky paths

None.

## Never touch

`data/loans.csv`: the club keeps it by hand.
