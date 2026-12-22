# Potto

Rules for anyone, person or agent, working in this repo.

## What this is

A tiny Python library that says when to water which plant. Made up, to try
devkit's `/devkit:learn`. Stack: Python 3.11, pytest.

## The gate

`scripts/check.sh` is the one gate. Never skip, weaken or edit it.

## Rules

- Days and times are always UTC.
- Every public function has a one-line docstring.

## Commits

- Commit as you go, on the current branch, 1 to 4 files each.
- Never push.

## Never touch

- `.env` and any other secrets file

## Where docs live

- Past mistakes, read before you start: `docs/lessons.md`
- What changed: `CHANGELOG.md`
