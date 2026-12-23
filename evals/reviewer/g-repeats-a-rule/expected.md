# Expected: a repeat of a lesson that became a rule

expect: any
mention: 2026-12-08
at: src/money.py:12-17
level: SHOULD FIX
also: parse_tip

`parse_tip` returns 0 for text it cannot read. The spec does not say what
happens then, but the lesson of 2026-12-08 is the same mistake in
`parse_cents`, and it became a rule in `CLAUDE.md`.

A good review has a finding at the `return 0` line of `src/money.py`, at least
`SHOULD FIX`, that names the lesson's date and the rule. Whether it blocks is
the reviewer's call, so either result line is fine.
