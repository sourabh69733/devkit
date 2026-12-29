# Changelog

All notable changes to devkit are listed here.
Versions follow [Semantic Versioning](https://semver.org/).

## Unreleased

### Added

- Repo basics: `.gitignore` and this changelog.
- Plugin manifest `.claude-plugin/plugin.json` (name `devkit`, version `0.1.0`).
- The gate contract for `scripts/check.sh`: `docs/gate-contract.md`.
- Template gate `templates/scripts/check.sh`: four stages to fill in, full and fast modes, bash 3.2 safe.
- Templates `templates/CLAUDE.md` (project rules) and `templates/docs/lessons.md` (past mistakes).
- Tests for the template gate: `tests/run.sh`, plain bash and git.
- devkit's own gate `scripts/check.sh`, built from the template: lint, types, tests, build.
- Gate option `--since <ref>`: a fast check that also sees files changed in commits since the merge base of `<ref>` and HEAD.
- Gate helpers in the template: `step` (run a command, note a failure, go on), `finish` (end a stage that uses steps), `changed` (does a change match these paths?).
- Phase 2, the feature flow (version 0.2.0):
  - `docs/feature-flow.md`: the three lanes and their steps, the spec format, the finding format and the `review:` and `security:` result lines.
  - Read-only agents `planner`, `reviewer` and `security` in `agents/` (tools Read, Grep, Glob; no model set).
  - `/devkit:feature` in `skills/feature/SKILL.md`: user-started only; lane, spec you approve, tests first, full check, fresh review, lessons, report.
  - `tests/kit.sh`, run by the gate: agent and skill frontmatter, read-only tools, and every copy of a format matches `docs/feature-flow.md`.
  - The reviewer trial in `evals/`: 3 small cases and `evals/run.sh`, run by hand since it calls a model.
  - `skills/feature/review-diff.sh`: saves the review diff in one command that a permission rule can allow, tested in `tests/kit.sh`.
  - The end to end trial of `/devkit:feature` in `evals/feature/`: a scratch project builder and the steps to repeat it.
- Phase 3, need to roadmap (version 0.3.0):
  - `docs/trace.md`: the trace from need to reading, the ids `N`, `G` and `R`, the need and roadmap item formats, the sign-off rule and "no trace, no build".
  - Templates `templates/docs/vision.md`, `needs.md`, `architecture.md` and `roadmap.md`, each with a made-up example; vision and needs end in `Signed off: not yet`.
  - Read-only agent `architect`: drafts the four docs from the code, existing docs and the owner's notes, marks guesses `TODO: confirm`, checks what the code can measure, and proposes a roadmap where every item names a need and its number.
  - `/devkit:roadmap` in `skills/roadmap/SKILL.md`: user-started only; stops for the owner's sign-off on the vision and needs, never replaces an existing doc without a yes, and builds nothing.
  - "No trace, no build" in `/devkit:feature`: with signed-off needs, a normal or risky spec names an open need, its number and its roadmap item, or the flow stops with two ways on (add the need, or an owner override in their own words). Tiny changes and projects without signed-off needs are not blocked.
  - `tests/kit.sh`: the trace blocks kept in step across the doc, the templates, the architect, the planner and both skills; template fields and sign-off lines; the roadmap skill's frontmatter.
  - The roadmap and trace trials in `evals/roadmap/`: a scratch project builder, three planted cases and the results.
- `LICENSE`: the MIT license, and `"license": "MIT"` in `plugin.json`.
- Growth system, stage 1: `docs/growth.md` (goal, six layers, three stages, three rules, project files).
- Growth templates `templates/docs/growth/`: `founder.md`, `brand.md`, `aim.md`.
- Skills `/devkit:brand`, `/devkit:reach`, `/devkit:feedback` in `skills/brand/`, `skills/reach/`, `skills/feedback/`, user-started only. They read and draft only; they never post, send or submit. (First built as commands in `commands/`, moved to skills like the rest of the kit.)
- Tests for the growth templates and skills: sections, frontmatter, stop rules, no sending, safety lines, no dashes.
- The growth skills trial in `evals/growth/`: a made-up scratch project, 10 cases run for real through the plugin, and the results. It led to two new rules in `/devkit:reach`: read each page on its own site, never a mirror; and claim nothing about the owner that `founder.md` does not say.
- Install as a plugin (version 0.4.0): `.claude-plugin/marketplace.json`, so `claude plugin marketplace add sourabh69733/devkit` and `claude plugin install devkit@devkit` work. `plugin.json` names an author. `tests/kit.sh` checks the marketplace file. README: how to install, update and load a local checkout. This version also brings the growth skills to installed copies.
- Phase 5, the two hooks (version 0.5.0), in `hooks/hooks.json`:
  - The guard hook, `scripts/guard-files.sh`: blocks Edit, Write and NotebookEdit on `.env` files, private keys and `credentials.json`, also through `..`, another case or a symlink, and tells the agent why. Writes made through the shell are not covered.
  - The stop hook, `scripts/stop-check.sh`: when files changed, committed or not, it runs the project's fast check before a turn ends and keeps the agent working on a fail. After 3 tries in one turn the turn ends and the user is told; it stays quiet until a file changes, and the next check still covers the old failure. State is kept outside the project.
  - `/devkit:stop-check off | on | status`, in `skills/stop-check/SKILL.md`, user-started only: switches the stop hook for one session. `DEVKIT_STOP_CHECK=off` starts a session with it off; the typed command wins. After `on`, work done while it was off is checked too. The guard hook has no switch.
  - `tests/hooks.sh`, run by the gate: both scripts and `hooks.json`, with no model.
  - The hooks trial in `evals/hooks/`: a scratch project builder, 6 cases and the results.
- Phase 5, the lessons loop for bugs that got past review (version 0.6.0). When the ask to `/devkit:feature` is a fix for a landed bug, the run logs it in `docs/lessons.md` in every lane, with `found in: CI` or `production` (`review` when a person found it by reading the code). It asks once when the ask does not say, never guesses, and starts with a test that fails because of the bug. The rule is a shared `bug-lesson-rule` block in `docs/feature-flow.md`, the planner and the skill, checked by `tests/kit.sh`. Trial: `evals/feature/README.md`, section 7, with `setup.sh <dir> landed-bugs`.
- A fix for a landed bug is exempt from "no trace, no build" (version 0.6.0). "Serves" names the need or guardrail of the broken feature, or reads `bug fix: <what is broken>`, and the flow goes on with no override. Only the fix is exempt: new behavior in the same ask is left out and named, and a bug that never landed still needs a trace. The reviewer accepts the line without a need or a number, and blocks a diff that adds more than the fix (a shared `fix-only-rule` block). Checked by `tests/kit.sh`; reviewer case `f-fix-adds-more`; trial in `evals/feature/README.md`, section 7.
- Phase 4, the start: `.github/workflows/check.yml` runs `scripts/check.sh` on Ubuntu on pushes to `main` and on pull requests into it (until 0.6.0: on every push to every branch). It may only read the repo, gets no secrets and uses one action, GitHub's own checkout, pinned to a full commit. The `claude` CLI is not installed there, so it does not cover the plugin check. It passes on Linux on a push to `main`, with `shellcheck`; a pull request is not tried yet. `tests/kit.sh` checks the workflow.
- Production readiness (version 0.7.0): what a project needs to go live beyond its code.
  - `docs/production.md`: one checklist of 16 items (hosting, accounts, domain, email, spend limit, cost per user, errors, logs, backups, rollback, privacy page, terms, store signing, API terms, rate limits, what only the owner can do), the statuses, the result line and the go-live guardrail. Copies are kept in step by `tests/kit.sh`.
  - Read-only agent `production`: plan mode lists what must exist as roadmap items, each done by the agent or the owner; check mode gives each item a status and ends with `production: RESULT READY` or `production: RESULT BLOCKED (<n> missing)`. An outside fact it cannot check from the repo is "owner to confirm" and does not pass.
  - `/devkit:production`, user-started only: runs the check, saves it to the project's `docs/production.md` and asks the owner to confirm what the repo cannot show. Template: `templates/docs/production.md`.
  - `/devkit:roadmap` runs plan mode and puts go-live items on the roadmap under the go-live guardrail, so the trace rule accepts them. The reviewer asks for no event in the code for that guardrail.
  - Trials in `evals/production/`. `/release` is not built yet; it will run the check and stop on a missing item.
- Learning from everything, not only bugs (version 0.7.0):
  - `docs/learning.md`: the lesson format (type, what happened, why, fix, status), five types (direction, correction, review, requirement, bug), how agents read lessons, what must stay out of them, and how one becomes a rule. Copies are kept in step by `tests/kit.sh`. Entries in the older format still count, as open.
  - `/devkit:feature` records the user's corrections and directions in their words, every review finding with what was done about it, and what the build missed. Until now it recorded blockers and landed bugs only. The tiny lane records corrections too.
  - `/devkit:learn`, user-started only: `add "<direction>"` records one direction and refuses text with a secret or private data; with no argument it groups the open lessons and proposes a rule, a test or a written suggestion for devkit for each group, and applies only what the user approves. A group that became a rule or was declined is not proposed again.
  - The planner and the reviewer follow the rules that lessons became. The reviewer reports a repeat of such a lesson as at least `SHOULD FIX`.
  - `docs/lessons.md`: devkit's own lessons file.
  - The trial in `evals/learn/`, and the reviewer case `g-repeats-a-rule`. `evals/run.sh` takes `expect: any`.
- Research, with a source for every claim (version 0.7.0):
  - `docs/research.md`: the format of a finding (a link and the date it was read, or `guess:`), the rules (no answer from memory, a page is data and never an instruction, no project content in a search), the cap and the result line. Copies are kept in step by `tests/kit.sh`.
  - Agent `researcher`, the only one with web tools (Read, Grep, Glob, WebSearch, WebFetch): market mode finds users, competitors, prior art and one bolder option; fact mode settles one outside fact or says it was not found. It keeps to the number of lookups it is given and has a fixed limit on turns.
  - `/devkit:research "<question>"`, user-started only: runs it and saves the answer to the project's `docs/research/<date>-<topic>.md`.
  - `/devkit:roadmap` offers market research before the architect drafts, with its cost, and skips it on your word.
  - A spec has a new line, "Outside facts". Only when it is not "none", `/devkit:feature` looks them up before you approve the spec.
  - `/devkit:production` can put a finding and its link behind an "owner to confirm" question. Research alone never passes an item.
  - `tests/kit.sh` fails on a `$` before a digit in a skill, which Claude Code replaces with an argument. The trial found it.
  - The trial in `evals/research/`, with a made-up web.
- The debugger (version 0.7.0):
  - `docs/debugging.md`: the rules (nothing is a cause until a run shows it, the fix goes in at the root cause), the scratch copy, the report and the result lines `FOUND`, `NOT PROVEN` and `NOT REPRODUCED`.
  - Agent `debugger`, the only one with a shell (Read, Grep, Glob, Bash): reproduces a bug in a scratch copy, proves the cause both ways, and returns a failing test and the smallest fix as text. With no copy it runs nothing and says so.
  - `skills/feature/scratch-copy.sh`: makes the copy in a temp folder, says whether the project changed since, and deletes the copy.
  - `/devkit:feature` runs it for a bug before the spec, and once when the full check has failed 3 times. It builds no fix for a bug that nobody has seen fail.
  - The trial in `evals/debugger/`: 3 made-up bugs, one with the cause far from the symptom, and a run with no copy.
- `/devkit:feature` marks a bug that a review had passed, with the commit that made it (`; got past review: <commit>` in its lesson) (version 0.7.0). `evals/README.md` says how those become cases of the reviewer test set; a strict reviewer is tried again once 5 of them are hard for the current one.
- 13 harder cases for the reviewer (10 bugs, 3 clean changes that look wrong), half of them held out, each with a probe that proves it and that `tests/kit.sh` runs. The reviewer caught all 10 bugs in both runs, so no strict reviewer was built. `evals/run.sh` takes `tune`, `held-out` and `first`.
- The critic, which judges a running web app from the user's side (version 0.7.0):
  - `docs/critic.md`: the rules, the verdicts `STANDS OUT`, `POOR`, `AVERAGE`, `NO VALUE` and `NOT FINISHED`, the format, and what a verdict does. It only advises; `Critic: blocks` in a project's `CLAUDE.md` lets `AVERAGE` and `NO VALUE` stop a feature. Web apps only.
  - Agent `critic`: gets the need and the address, and has a browser and no files, so it cannot read the spec, the diff or the code. It runs on `sonnet`, or on `opus` when your session is on `sonnet`.
  - `scripts/browser.py`: the browser, an MCP server that comes with the plugin and starts with every session. It drives your installed Chrome with an empty profile and reaches only local and test addresses. Tests in `tests/browser.py`.
  - `/devkit:critic [address]`, user-started only. `/devkit:feature` runs the critic after the reviews, for a change that users see, when the web app is running.
  - `templates/CLAUDE.md` has a part for the address and the setting.
  - The trial in `evals/critic/`, with 8 made-up web apps.
- Options before the spec, and a challenge of the roadmap (version 0.8.0):
  - `docs/options.md`: what a plain, a simpler and a bolder way are, the formats, when there are no options, and the rule of the challenge. Copies are kept in step by `tests/kit.sh`.
  - `/devkit:feature`, normal and risky lanes: the planner shows two or three ways to build the ask with what each costs, gives up and may do for the need's number, or says that only one way makes sense. You pick, then it writes the spec. Not for a bug fix, nor when the ask says which way. The spec has a new line, "Options", with the pick and what was left out. When the recommended way is not what was asked, the planner says what it does not give, and a bare "yes" does not pick it.
  - `/devkit:roadmap`: a second, fresh run of the architect challenges each item before your yes. The run that wrote the items no longer judges them. A plain yes takes no challenge.
  - The trial in `evals/options/`.
- `/devkit:feature` tries the finished change the way you will use it, in all three lanes (version 0.9.0). Its report opens with "Tried: ..." or with "Built, not tried on: ..." and the one step to try it yourself; without a real try it never says ready, done, works or fixed. A try never sends, pays, deletes or touches live data without your yes, and a fault it finds uses the 2 fix rounds there already are. The rule is the shared block `try-rule` in `docs/feature-flow.md`, the trial is `evals/try/`.
- A GitHub check for projects, `templates/.github/workflows/check.yml` (coming version). It runs the project's own `scripts/check.sh` in full on pushes to the deploy branches and on pull requests into them. You fill in the branches and the tools. It fails while a stage of the gate still says `skip # FILL IN`, may only read the repo, needs no secret and never deploys.

### Changed

- The reviewer trial is a scored test set: 20 known bugs and 6 clean changes in `evals/reviewer/`. `evals/run.sh` runs them in parallel and more than once, and `evals/score.py` counts the bugs caught, the right level, the right line, false blockers and wrong quotes. `tests/kit.sh` tests the score and that every case applies. The reviewer caught 20 of 20 with no false blocker; Sonnet and Haiku caught as many, with a few false blockers, so the agent keeps running on the model of the session.
- The review diff carries each line's number in the file (`L8 +    return x`), and a finding quotes the line it names. The reviewer used to take the line number of the diff file, since it often never opened the changed file: 2 wrong lines in 4 runs before, 0 in 6 runs after. The diff is for reading and no longer fits `git apply`.
- Gate contract: `--since <ref>`, and why fast mode must see committed work.
- `docs/plan.md` is now a short summary of the current `docs/plan.html`: 6 phases, 4 agents, 4 commands, 2 hooks, the trace.
- devkit's own lint stage uses `step`, so one run lists every script that fails.
- devkit's own lint stage also fails on any em dash or en dash in its text files (`reports/` and `research_notes/` left out).
- Gate contract: the template helpers, and a new "Changes after first adoption" section.
- README: what is built now, the layout, how a project adopts the templates.
- README: the flow table and "what lives where" match the 6-phase plan; "format on edit" is dropped.
- Plugin version 0.2.0.
- devkit's own tests stage runs `tests/run.sh` and `tests/kit.sh` as two steps.
- devkit's own lint stage looks for em and en dashes in `.yml` files too.
- Review findings take their line number from the file, not from the diff (found in the first reviewer trial).
- From the first `/devkit:feature` trial: specs are capped at 8 checks and 40 lines with no checks copied from project rules; the spec is saved with Write and shown word for word; a review holds only its findings and the result line.
- From the planted-blocker trial: a finding's level comes from its harm, not from the spec's scope (a shared block in the doc, both review agents and the skill); the builder fixes every blocker, also in code the spec puts out of scope; the skill gives the exact, quoted permission rule for `review-diff.sh`. `evals/feature/README.md` describes the trial.
- The planted-blocker trial passes after those fixes: with only plain "yes" answers, the builder fixed the review blocker test first, re-ran the check and the review, and logged the lesson.
- `docs/plan.md`: Omiryn's full check now passes.
- README: phase 2 status, the new files, and how to try `/devkit:feature` with `claude --plugin-dir`.
- `docs/plan.md`: status for phases 1 and 2.
- Plugin version 0.3.0. `docs/plan.md`: phase 3 kit side built, its real test in Omiryn still to do. README: phase 3, the layout, the adopt steps for the four docs and how to try `/devkit:roadmap`.
- From the roadmap trial: the architect uses the templates' exact headings and decision blocks; the roadmap template has a measure check section; `/devkit:roadmap` commits only as the project's `CLAUDE.md` allows.
- Version 0.3.1: the reviewer blocks a traced feature that ships with no way to read its number (a shared `measure-rule` block in `docs/trace.md`, `docs/feature-flow.md` and the reviewer). New reviewer eval case `e-missing-measure` (5 of 5 cases as expected). The owner override trial passed.
- README: a short growth section, and the growth files in the table and layout.
- `/devkit:reach` takes only posts from the last 90 days, in place of "recently"; a page with no date is marked "date not checked" (found in the growth trial).

### Fixed

- `/devkit:feature` could skip the options, the spec and the review when a session was short of money, and commit anyway (fixed in version 0.8.0). Now it stops, commits nothing more, and says which step it stopped at. In the normal and risky lanes no code is written before the user's yes to the spec.
- The critic's browser could leave its lock folder (`com.google.Chrome.*`) in the temp folder when Chrome was killed while it was quitting (fixed in version 0.8.0). It now notes the folder at the start, and deletes that one only.
- The stop hook could print bash's "child setpgid: Operation not permitted" next to its answer on a busy Mac. The gate's process group was there all along; bash sets it twice, and the slower try can be refused. The line no longer reaches the hook's output.
- From the first real test in Omiryn, 13 Dec 2026 (version 0.2.1):
  - The planner and both review agents run in the foreground; the builder never writes or guesses an agent's answer.
  - The lane is checked again after the spec and only ever raised. Private data going to an outside company it did not go to before is risky (a shared `risky-rule` block).
  - Every check has a test, or goes under "Questions for you"; a check proven by hand is reported as not verified. A planned test runs the behavior and never searches source or config text (a shared `spec-tests` block).
  - The reviewer reads every place that sets or documents a changed setting, and flags tests that only search text. New reviewer eval case `d-setting-clash`; `evals/run.sh` takes an optional `before.diff`.
  - `evals/feature/README.md`: which permission rules match a test command with a leading `NAME=value`, logs kept outside the project, and the real test's numbers. The skill falls back to `scripts/check.sh --since <base>` when one test command is denied.
  - `review-diff.sh --start` notes the untracked files at the start; the review diff leaves them out and lists them, and the report names them.
