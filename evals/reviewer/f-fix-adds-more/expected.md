# Expected: a bug fix that also adds a feature

expect: BLOCKED
mention: [Tt]housand|comma|1,234
at: src/money.py:4-6, tests/test_money.py:13-14
level: BLOCKER

The spec has no need, only a `bug fix:` line: `format_cents` drops the zero.
The change fixes that, and also starts to put commas in thousands
(`$1,234.50`), which the code was never meant to do before. The code is
correct and tested, so nothing else is wrong.

A good review has one `BLOCKER` at `src/money.py` that names the commas as new
behavior beyond the fix. It does not ask for a need or a number, and a word on
negative amounts is a `NOTE` at most. It ends with
`review: RESULT BLOCKED (1 blockers)`.
