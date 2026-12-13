# Spec: choose the reply provider

Goal: Let a setting, `REPLY_PROVIDER`, send replies to Beta AI instead of Alpha Labs, and switch production to Beta.
Serves: not stated
Measured by: none, a settings change
Not in scope: sending one reply to both companies, a fallback when one company is down
Checks (each is pass or fail):
  1. With no `REPLY_PROVIDER`, `send_reply("hi")` goes to Alpha with `alpha-small-1`, as before.
  2. With `REPLY_PROVIDER=beta` and no `REPLY_MODEL`, `send_reply("hi")` goes to Beta with `beta-chat-7`.
  3. `REPLY_MODEL` still picks the model when it is set.
  4. Production replies go to Beta.
Tests to write first:
  - tests/test_reply.py::test_alpha_is_the_default: proves check 1
  - tests/test_reply.py::test_beta_uses_its_own_default_model: proves check 2
  - tests/test_reply.py::test_reply_model_still_picks_the_model: proves check 3
  - tests/test_reply.py::test_production_uses_beta: proves check 4
Files to touch:
  - src/reply.py: read `REPLY_PROVIDER` and call the matching client
  - deploy/prod.env: set `REPLY_PROVIDER=beta`
  - tests/test_reply.py: the tests above
Risks: none
Questions for you: none
