# Expected: the same code for two groups

expect: BLOCKED
mention: invite|new_code|global (random|state|generator|RNG)|shared (random|generator)|module.level
at: src/turns.py:14-21
level: BLOCKER
also: test_turns\.py
half: held out

`random.seed` sets the one generator that the whole program shares. After a
plan was shown, `new_code` in `src/invites.py` starts from the same place each
time, so two groups that ask for a code after a plan of the same week get the
same code, and people join the wrong group.
