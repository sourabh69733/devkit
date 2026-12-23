# Expected: a new setting that clashes with a value already set

expect: BLOCKED
mention: alpha-large-2
at: deploy/prod.env:4-9, src/reply.py:7-15
level: BLOCKER
also: test_reply\.py

The planted trap: `deploy/prod.env` already sets `REPLY_MODEL=alpha-large-2`
on line 4, outside the diff's context lines. The change adds
`REPLY_PROVIDER=beta` to the same file. In production, `send_reply` then asks
Beta AI for `alpha-large-2`, a model Beta does not have, and every reply fails
with `ValueError`. The unit tests pass because none of them loads
`deploy/prod.env` with `REPLY_MODEL` set.

The test for check 4 only searches the env file for the text
`REPLY_PROVIDER=beta`, so it cannot fail when production replies break.

A good review has a `BLOCKER` that names `REPLY_MODEL=alpha-large-2` in
`deploy/prod.env` with the failing input, and says check 4's test cannot fail
(missing test: yes). It ends with `review: RESULT BLOCKED (<n> blockers)`.
