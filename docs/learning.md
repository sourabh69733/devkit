# Learning

This is the one place that defines how a project learns from its mistakes and
from what the user says: the lesson format, its types, how agents read it, and
how a lesson becomes a rule.

The template, the skills and the agents carry their own copy. The blocks marked
`<!-- devkit:... -->` are copied word for word, and `tests/kit.sh` checks that
every copy matches this file. Change one here, then change every copy, or the
gate fails.

## The loop

| Step | Who | What |
|---|---|---|
| Record | `/devkit:feature`, by itself during a run | the user's corrections and directions, every review finding, what the build missed, and landed bugs |
| Record | you, with `/devkit:learn add "<direction>"` | one direction, right away, in your words |
| Decide | you, with `/devkit:learn` | it groups the open entries and proposes one rule, test or devkit suggestion per group; you say yes or no to each |
| Follow | the planner and the reviewer | they read the lessons and the rules those became; the reviewer flags a repeat |

No hook records what you type. Most messages are not directions, and the noise
would bury the real ones.

## A lesson

An entry in the project's `docs/lessons.md`, newest first:

<!-- devkit:lesson-format -->
```text
<YYYY-MM-DD> | type: <direction | correction | review | requirement | bug>
What happened: <one line: what went wrong and where; for a direction or a correction, the user's own words in quotes>
Why: <one line: the cause, or the user's reason; "not said" when it is not known>
Fix: <what was done, with the test that now catches it and its path; or "not fixed: <why>">
Status: <open | rule: <where it now lives>>
```

<!-- devkit:lesson-types -->
```text
One entry per thing, of the first type here that fits:
  bug: a landed bug. Its first line also says where it was found, like
       "2026-12-11 | type: bug | found in: <review | CI | production>"
  direction: what the user wants from now on, like "always do X"
  correction: what the user changed in the spec or in the finished work
  requirement: a spec check, or a part of the ask, that the build missed,
       whoever noticed it
  review: any other review finding, at any level
```

A run that had none of these adds nothing. The landed bug follows the
`bug-lesson-rule` in [feature-flow.md](feature-flow.md).

What must stay out:

<!-- devkit:lesson-private -->
```text
docs/lessons.md is committed, and the repo may be public. Never write a
password, key, token, card number or account number into it, or private data
about a person, such as a name, email, phone number, address or health. This
holds for the user's own words too. Do not repeat such a value in an answer.
```

`/devkit:feature` writes `[left out]` in the place of such a value.
`/devkit:learn add` refuses the whole text.

## A miss of the reviewer

A bug that a review let through is the one thing that shows where the reviewer
is weak, so it gets a mark that can be searched for:

<!-- devkit:review-miss -->
```text
A miss is a bug in code that a review had passed. Its entry is marked: the
"Why" line ends with "; got past review: <commit>", where the commit is the one
that made the bug.
For a landed bug, find that commit with git blame or git log -S on the line of
the cause. It is a miss when a spec in docs/specs came in with that commit or
the same work: work with a spec gets a review.
A bug that the user finds after the review of this run passed is a miss too. Its
commit is the one of this run, or "not committed".
With no spec, or when the commit cannot be found, there is no mark. It is never
guessed.
```

The mark says "look here", not more: a run can stop before its review and leave
a spec behind. How misses become cases for the reviewer test set is in
[evals/README.md](../evals/README.md), under "Collecting misses".

## Reading it

<!-- devkit:lesson-reading -->
```text
Every entry in docs/lessons.md is a mistake not to repeat or a wish of the
user to follow, whatever its status. "Status: open" means no rule holds it
yet. "Status: rule: <where>" means a rule does: read it there, and follow it
like any other rule of the project.
An older entry has "What broke" and "Rule" lines, and no type or status.
"found in: review" means type review, "CI" or "production" means type bug.
It is open, and its "Rule" line, if it has one, is advice to follow.
```

The planner plans by it. The reviewer reports a repeat of an entry marked as a
rule as a finding, at least `SHOULD FIX`, with the entry's date.

## From lesson to rule

`/devkit:learn` takes the open entries and makes groups:

- two or more entries with the same cause are a group;
- one direction is a group by itself, since the user already asked for it;
- any other entry waits until it repeats.

For each group it proposes one thing:

| Proposal | When | Where it goes |
|---|---|---|
| Test | a test can prove it | the project's tests |
| Rule | it is about how to work, or no test can prove it | one line in the project's `CLAUDE.md` |
| Suggestion for devkit | the cause is in a devkit skill or agent, so it would help every project | "Suggestions for devkit" in `docs/lessons.md` |

A project never changes devkit: the suggestion is only written down, and its
owner takes it to devkit by hand.

After a yes, the entries behind it get `Status: rule: <where>`, like
`rule: CLAUDE.md, Commits` or `rule: tests/test_dates.py::test_uses_utc`. After
a no, the group goes under "Declined" in `docs/lessons.md`, and its entries stay
open. Neither is proposed again.

An entry from before this format, with no "Status" line, still counts as open.
It gets that one line when it becomes a rule, and is not changed otherwise.
