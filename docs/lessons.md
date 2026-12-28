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
2026-12-28 | type: correction
What happened: "why deleting my project replies?": a clean-up session listed the owner's own product links next to junk, and one yes to three groups deleted them too
Why: the question named the groups by code only, so it did not say that one of them was the owner's own work
Fix: from now on a question before a delete says in plain words what each group holds, and the owner's own work is never in a group to delete; not tested
Status: open
```

```text
2026-12-25 | type: bug | found in: CI
What happened: the critic's browser left a folder com.google.Chrome.<six letters> behind when it was killed while quitting; the gate caught it on a busy Mac, not on GitHub (scripts/browser.py)
Why: a Chrome that quits deletes the link to its lock folder about 30 ms before the folder, and the script read that link only after the kill, so it found nothing to delete
Fix: the path is noted when Chrome starts; tested by test_a_chrome_killed_while_it_quits_leaves_no_lock in tests/browser.py
Status: open
```

```text
2026-12-25 | type: review
What happened: a session on haiku with a cap of 0.05 USD skipped the options, the spec and the review of /devkit:feature, then built and committed (skills/feature/SKILL.md)
Why: it saw that the money would not last, and the skill did not say to stop then
Fix: the hard rules say to stop at the step that no longer fits, and to write no code before the yes to the spec; tested by test_catches_a_skill_that_drops_steps in tests/kit.sh, and in 8 runs in evals/options/README.md
Status: open
```

```text
2026-12-25 | type: review
What happened: the first fix for a swapped ask had a line "As asked: yes" or "no", and a run wrote "yes, option 1 gives the owner page" while it recommended option 3 (docs/options.md)
Why: the line asked for a judgement and did not say about which option
Fix: it lists the numbers of the options that give what was asked, and the skill compares; tested by test_catches_options_that_drifted in tests/kit.sh
Status: open
```

```text
2026-12-25 | type: review
What happened: for an ask for a page, the planner recommended a mail instead, and "yes" would have taken it, so the user would get no page (skills/feature/SKILL.md, agents/planner.md)
Why: the trial asked if the recommended way is better, not if somebody who says "yes" gets what they asked for
Fix: the options list the numbers that give what was asked, and a bare "yes" is no pick when the recommended one is not among them; tested by test_catches_options_that_drifted in tests/kit.sh
Status: open
```

```text
2026-12-25 | type: review
What happened: in the first real run of /devkit:roadmap with the challenge, a session on haiku told it in its own words and left out the line "Further" (skills/roadmap/SKILL.md)
Why: the step said "word for word" but did not name the lines
Fix: the step names them; tests/kit.sh sees that it still says so, tested by test_the_user_picks_between_options_and_challenges
Status: open
```

```text
2026-12-25 | type: review
What happened: in one run the planner showed options that missed the main cause of the pain, which the project had written down (agents/planner.md)
Why: it read the need and never opened the file that the need's "Evidence" names
Fix: the options start with that file; tests/kit.sh sees that the agent still says so
Status: open
```

```text
2026-12-24 | type: bug | found in: CI
What happened: every run of the critic's browser left a folder of Chrome's lock in the temp folder (scripts/browser.py)
Why: Chrome was killed at once, and only a Chrome that quits by itself deletes that folder, which lies next to the profile, not in it
Fix: Chrome is asked to quit, killed after 3 seconds, and what is left is deleted, fixed in 60e9ecf, tested by test_a_stop_leaves_nothing_behind in tests/browser.py
Status: open
```

```text
2026-12-24 | type: review
What happened: the first real run of /devkit:feature with the critic skipped it, though the app was running (skills/feature/SKILL.md)
Why: the step said to skip when the app does not answer, so the builder tried curl, which had no permission
Fix: the builder no longer checks; the critic opens the address itself. Tested by test_critic_judges_the_app_and_only_advises in tests/kit.sh
Status: open
```

```text
2026-12-24 | type: review
What happened: a session on haiku gave the critic to opus, which it should do only on sonnet, at about three times the cost (skills/feature/SKILL.md)
Why: the step pointed at the model in the agent's file, which the session does not see
Fix: the skills name the model themselves; tests/kit.sh sees that it is the one in agents/critic.md, tested by test_catches_a_critic_that_drifted
Status: open
```

```text
2026-12-24 | type: review
What happened: the critic's made-up apps lost what was typed when the page was opened again, so a run called an average app NO VALUE (evals/critic)
Why: their author tried each page once and never came back to it, as a user would
Fix: the apps keep what is typed, fixed in bfaf322; no test, the critic itself found it
Status: open
```

```text
2026-12-24 | type: review
What happened: two made-up apps meant to stand out had real bugs: the wrong currency, no way to set who shares a payment, and only a practice clock (evals/critic)
Why: their author checked the idea, not the whole path with other data
Fix: fixed in 608fcc9, the labels stayed; no test, the critic itself found it
Status: open
```

```text
2026-12-24 | type: review
What happened: text typed by the critic's browser did not always reach the page (scripts/browser.py)
Why: a page may wait for the change event, which a person causes by leaving the field, and the browser never sent it
Fix: it sends the event after typing, fixed in bdce243, tested by test_a_page_hears_that_a_field_was_left in tests/browser.py
Status: open
```

```text
2026-12-24 | type: review
What happened: /devkit:critic told the user "about 0.10 USD", and its first real run cost 0.36 (skills/critic/SKILL.md)
Why: the number came from the agent alone on sonnet, without the session around it and the opus case
Fix: the skill says 0.10 to 0.40; no test, a price is not a behavior
Status: open
```

```text
2026-12-24 | type: review
What happened: a new reviewer case had a second bug that nobody planted: phone numbers typed with brackets, dots or two spaces were not hidden (evals/reviewer/h02-hide-what-is-private)
Why: its spec said "every phone number" and its probe tried only the planted bug
Fix: the spec names the ways of typing a number that it means; no test, since a probe finds only what its author thought of
Status: open
```

```text
2026-12-24 | type: review
What happened: test_stop_lets_go_when_the_check_is_too_slow failed once on a busy machine: the made-up gate ran 0 times (tests/hooks.sh)
Why: bash counts SECONDS in whole clock seconds, so a limit of 1 can be over after a few milliseconds, before the gate has started
Fix: the test moves the hook's clock past the limit once the gate has started, so no real time counts; 40 runs at once pass
Status: open
```

```text
2026-12-23 | type: review
What happened: a local git clone failed while git packed the repo by itself after a commit; scratch-copy.sh cloned the same way
Why: a local clone copies git's files one by one, and packing deletes some of them meanwhile
Fix: --no-local, tested by test_scratch_copy_holds_while_git_packs in tests/kit.sh
Status: open
```

```text
2026-12-23 | type: review
What happened: the debugger kept a file outside its copy, in Claude Code's own scratchpad folder (agents/debugger.md)
Why: Claude Code tells every agent to use that folder, and our rule did not name it
Fix: the rule names such folders; evals/debugger/outside.py looks for them, tested by test_debugger_trial_reads_reports_and_logs in tests/kit.sh
Status: open
```

```text
2026-12-23 | type: review
What happened: three "clean" cases of the reviewer set were not clean: paging that never ends, an id used twice, and a test that cannot fail (evals/reviewer)
Why: their author checked that the tests pass, not that the change is right
Fix: the cases are right now; a probe with random input found the first, the reviewer the other two
Status: open
```

```text
2026-12-23 | type: review
What happened: evals/run.sh scored a sign-in that had expired as two missed bugs
Why: it took an empty answer for a review
Fix: it stops and shows the error when a run has no cost; no test, since that needs the claude CLI
Status: open
```

```text
2026-12-22 | type: review
What happened: the reviewer named line 14 or 15 of a 9 line file in 2 of 4 runs, though its rules said to open the file for the number
Why: it never opened the file, since a new file is whole in the diff, and took the number its Read tool puts in front of each line of the diff
Fix: the review diff carries the file's line numbers and a finding quotes its line; tests/kit.sh::test_review_diff_numbers_lines_as_in_the_file
Status: rule: skills/feature/review-diff.sh
```

```text
2026-12-22 | type: review
What happened: the research skill told the model its cap as "$0.30", and Claude Code put an argument in place of the "$0", so the cap arrived garbled
Why: in a skill, a "$" before a digit is an argument, also inside a code block
Fix: amounts read "0.30 USD"; caught by tests/kit.sh::test_skills_have_no_dollar_before_a_digit
Status: rule: tests/kit.sh::test_skills_have_no_dollar_before_a_digit
```

```text
2026-12-22 | type: direction
What happened: the user said: "also we should have some research agent"
Why: not said
Fix: plan part 7, built in e29b555
Status: open
```

```text
2026-12-22 | type: direction
What happened: the user said: "user focused review also, like does it create enough value for end user, that indepandent review also we must have"
Why: not said
Fix: plan part 6, the critic is built (agents/critic.md, docs/critic.md); it only advises until the user agrees with its verdicts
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
Fix: plan part 4, built: options before the spec and a challenge of each roadmap item (docs/options.md); that they move a number is not proven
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
Fix: the debugger is built (agents/debugger.md, docs/debugging.md); the strict reviewer is not, since the current one catches all 30 bugs of its test set with no false blocker, so nothing can beat it there (evals/README.md)
Status: open
```

```text
2026-12-22 | type: direction
What happened: the user said: "CI runs for every push, will be too much, it can be deploy branch CI, not all branchs"
Why: a run on every push is too much
Fix: plan part 1, built in a6f5036
Status: rule: tests/kit.sh::test_workflow_runs_the_gate_and_can_only_read
```
