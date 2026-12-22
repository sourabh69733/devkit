# Lessons

What went wrong in devkit itself, and what its owner asked for, newest first.
[learning.md](learning.md) says how an entry is made and how it becomes a rule.
This file is public: no secret and no private data.

## Entry format

<!-- devkit:lesson-format -->
```text
<YYYY-MM-DD> | type: <direction | correction | review | requirement | bug>
What happened: <one line: what went wrong and where; for a direction or a correction, the user's own words in quotes>
Why: <one line: the cause, or the user's reason; "not said" when it is not known>
Fix: <what was done, with the test that now catches it and its path; or "not fixed: <why>">
Status: <open | rule: <where it now lives>>
```

## Entries

The plan these entries name is
[ideas/review-and-learning.md](ideas/review-and-learning.md). Lessons from before
2026-12-22 are in [CHANGELOG.md](../CHANGELOG.md).

```text
2026-12-22 | type: direction
What happened: the user said: "also we should have some research agent"
Why: not said
Fix: not fixed: plan part 7, being built
Status: open
```

```text
2026-12-22 | type: direction
What happened: the user said: "user focused review also, like does it create enough value for end user, that indepandent review also we must have"
Why: not said
Fix: not fixed: plan part 6, the user value critic, not started
Status: open
```

```text
2026-12-22 | type: direction
What happened: the user said: "production level also"
Why: not said
Fix: plan part 5, built in 8656719; the block at release waits for /release
Status: open
```

```text
2026-12-22 | type: direction
What happened: the user said: "also what is about creativity or innovation part review"
Why: not said
Fix: not fixed: plan part 4, options and a challenger at plan time, not started
Status: open
```

```text
2026-12-22 | type: direction
What happened: the user said: "learning must be recordede for whatever i give or whatever issue it found in review adn requirement wise also it should see about fixing and all whatever points or direction should be recorded for learning"
Why: not said
Fix: plan part 3, built in 1fc490b
Status: rule: docs/learning.md
```

```text
2026-12-22 | type: direction
What happened: the user said: "debugging and fixing agent should be there and critic or very indepandent or strict review must be there"
Why: not said
Fix: not fixed: plan part 2, the debugger and the strict reviewer, not started
Status: open
```

```text
2026-12-22 | type: direction
What happened: the user said: "CI runs for every push, will be too much, it can be deploy branch CI, not all branchs"
Why: a run on every push is too much
Fix: plan part 1, built in a6f5036
Status: rule: tests/kit.sh::test_workflow_runs_the_gate_and_can_only_read
```
