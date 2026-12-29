# devkit

A small shared kit that helps AI agents write high quality code and ship it fast.
It is built as a Claude Code plugin, so every project can use the same kit.

Status: phases 1 (the base), 2 (the feature flow) and 3 (need to roadmap) of
6 are built on the kit side: the gate, the architect, planner, reviewer and
security agents, `/devkit:feature` and `/devkit:roadmap`. From phase 5, the
two hooks are built. `/release` and `/reading` come in later phases. See
[docs/plan.md](docs/plan.md) and [CHANGELOG.md](CHANGELOG.md).

Growth (reaching real users): stage 1 of 3 is built on the kit side. See
[docs/growth.md](docs/growth.md).

Ideas for later: [one top brain, one manager per project](docs/ideas/brain-and-managers.md).

## The flow

Every feature traces from a real need to a number read after release:
need, target number, bet, roadmap item, build, release, reading.
The rule: no trace, no build. A fix for a bug that already landed is exempt.

| Step | Who | Output |
|---|---|---|
| 1. Roadmap | you, with the architect agent (`/roadmap`) | needs with target numbers, roadmap items tied to them, each one challenged |
| 2. Options and spec | planner agent (read only) | two or three ways to build it, you pick; then a half-page spec with pass/fail checks, naming its need |
| 3. Build | main session | tests first, then code, small commits |
| 4. Check | `scripts/check.sh` in the project | one command: lint, types, tests, build |
| 5. Review | reviewer and security agents, fresh context | they see only the diff and the spec |
| 6. Release | `/release` | check, version bump, changelog, tag, deploy, smoke test |
| 7. Reading | `/reading`, 7 days later | did the number move? keep, change or remove |

Steps 2 to 5 run as one command: `/devkit:feature`.
Along the way it records lessons in the project's `docs/lessons.md`: your
corrections and directions, every review finding, and what the build missed.
Its report opens with "Tried: ..." when the change was used the way you will use
it, or with "Built, not tried on: ..." and the one step to try it yourself.
`/devkit:learn` turns repeats into rules or tests, with your yes. For a bug found later, in CI or in live use, run `/devkit:feature`
on the fix, however small: it starts with a test that fails because of the
bug, and logs the lesson.

## What lives where

Shared, in this repo:

- 8 agents: architect, critic, debugger, planner, production, researcher,
  reviewer, security (all built)
- 8 commands: `/roadmap`, `/feature`, `/production`, `/learn`, `/research`,
  `/critic`, `/release`, `/reading` (the first six are built, as the skills
  `/devkit:roadmap`, `/devkit:feature`, `/devkit:production`, `/devkit:learn`,
  `/devkit:research` and `/devkit:critic`)
- A test browser for the critic, which reaches only local and test addresses
  (built)
- 2 hooks: block edits to protected files, fast check when the agent stops
  (both built, see [The hooks](#the-hooks))
- Templates for the project files below (built for all but the deploy and
  smoke scripts)

In each project that uses the kit:

- `CLAUDE.md`: that project's rules
- `scripts/check.sh`: that project's own lint, test and build commands
- `docs/lessons.md`: that project's mistakes, and what you asked for
- `docs/vision.md`, `docs/needs.md`, `docs/architecture.md`, `docs/roadmap.md`:
  why, for whom, how, in what order (from phase 3)
- `docs/production.md`: what is still missing to go live, and what the owner
  confirmed
- `docs/research/`: what was looked up outside the project, with links and dates
- Optional: `scripts/deploy.sh` and `scripts/smoke.sh`, used by `/release`

The kit assumes one thing about a project: `scripts/check.sh` exists and
returns pass or fail. That is what lets one kit work for any language.
The exact rules are in [docs/gate-contract.md](docs/gate-contract.md).

## The hooks

Two guards that do not depend on the agent remembering a rule. They are on
wherever the plugin is loaded; there is nothing to set up. Only the stop hook
can be switched off.

**The guard hook** runs before Edit, Write and NotebookEdit. It blocks an edit
to a file that holds secrets and tells the agent to leave it to you:

- Protected, in any folder and any case: `.env`, `.env.*`, `*.pem`, `*.key`,
  `id_rsa`, `id_ed25519`, `credentials.json`, and a symlink to one of them.
- Allowed: `.env.example`, `.env.sample`, `.env.template`.

It does not cover the shell. A command like `echo X=1 >> .env` gets past it,
and so does a tool from an MCP server. It stops mistakes, not attacks. It does
not stop reading either.

**The stop hook** runs when the agent is about to end its turn. If files
changed since the session started, or since the last check that passed or let
the turn end, it runs `scripts/check.sh --since <the commit at session start>`,
so committed work counts too. Files that were already changed at the start do not set it off. On
a fail the agent gets the `check:` lines and the last part of the output, and
keeps working. After 3 tries in one turn the turn ends and you are told that
the check still fails. It then stays quiet until a file changes; the next
check covers the old failure too.

**To switch the stop hook off**, for example in a session that only plans
while other sessions edit the same folder, type:

```text
/devkit:stop-check off
```

- `on` turns it back on, and `status` (or no word) says which it is.
- It counts for this session only, and lasts through a resume and a compact.
  `/clear` starts a new session, so switch it off again after that.
- While it is off there is no check and no message. After `on`, the next stop
  checks all work since the session started, also what was done while it was
  off.
- `DEVKIT_STOP_CHECK=off claude` starts a session with it off. What you type
  in the session wins over that.
- It is your switch, not the agent's: the agent cannot start the skill, and no
  message from the hook mentions it. But an agent with a shell could still run
  the script or change its file by hand. Nothing in devkit prevents that.

Good to know:

- It does nothing in a project with no executable `scripts/check.sh`, or
  outside a git repo.
- It runs the project's gate by itself, with no permission question. That is
  code from the project, and the agent may have just changed it. Load devkit
  only in projects you trust.
- A check that takes over 3 minutes is stopped, you are told, and the turn
  ends.
- It watches the folder the session started in, not a worktree or another repo
  the agent moves to later. It cannot tell who changed a file, so edits by you
  or by another session in the same folder count too.
- Both need `jq` or `python3`. With neither, they let the agent go on and say
  so.

Trial: [evals/hooks/README.md](evals/hooks/README.md).

## Growth

Building is cheap; reaching real people is the hard part. The growth kit helps
each product get real users, real feedback and a keep, change or pivot answer.
Agents read and draft; the owner sends and posts from their own account. No
skill ever posts, sends or submits.

Stage 1 (month 1) is built: three templates and three skills.

1. Copy `founder.md` and `aim.md` into the product's `docs/growth/` and fill them.
2. `/devkit:brand` drafts `docs/growth/brand.md` and offers 3 promises.
3. `/devkit:reach` lists where the audience gathers and drafts messages into
   `docs/growth/reach-queue.md`. You send them by hand.
4. Put call notes and survey answers in `docs/growth/feedback/`.
5. `/devkit:feedback` writes `docs/growth/pains.md` and checks the evidence
   against the rules in `aim.md`. You decide on day 30.

The six layers, the three stages and the rules: [docs/growth.md](docs/growth.md).

## What is built now

| Path | What it is |
|---|---|
| `.claude-plugin/plugin.json` | The plugin manifest, with the version |
| `.claude-plugin/marketplace.json` | Lets people install devkit from this repo |
| `.github/workflows/check.yml` | Runs the gate on GitHub on pushes to `main` and pull requests into it, without the plugin check |
| `docs/gate-contract.md` | The `scripts/check.sh` contract |
| `docs/growth.md` | The growth system: layers, stages, rules, project files |
| `templates/` | The project files, in the folders they land in: rules, gate, the check on GitHub, lessons, vision, needs, architecture, roadmap, production |
| `templates/docs/growth/` | Growth templates: `founder.md`, `brand.md`, `aim.md` |
| `skills/brand/`, `skills/reach/`, `skills/feedback/` | `/devkit:brand`, `/devkit:reach`, `/devkit:feedback`: the growth skills, draft only |
| `scripts/check.sh` | devkit's own gate, built from the template |
| `docs/feature-flow.md` | The lanes, the spec, the finding and the result lines |
| `docs/trace.md` | The trace: ids, the need and roadmap item formats, sign-off, "no trace, no build" |
| `docs/production.md` | The go-live checklist, its statuses, the result line and the go-live guardrail |
| `docs/learning.md` | The lesson format, its types, and how a lesson becomes a rule |
| `docs/research.md` | How facts from outside are looked up: the format, the rules, the cost cap |
| `docs/debugging.md` | How the cause of a bug is found: the rules, the scratch copy, the report |
| `docs/critic.md` | How a running web app is judged from the user's side: the rules, the verdicts, the browser |
| `docs/options.md` | The ways to build it that you pick from before a spec, and the challenge of each roadmap item |
| `docs/lessons.md` | devkit's own lessons |
| `agents/` | `architect`, `critic`, `debugger`, `planner`, `production`, `researcher`, `reviewer`, `security`: none has an edit tool; only the debugger has a shell, for a scratch copy, only the researcher has web tools, and the critic has only the test browser, no files |
| `skills/feature/SKILL.md` | `/devkit:feature`: lane, cause of a bug, options, spec, trace check, tests first, check, review |
| `skills/feature/scratch-copy.sh` | Makes, compares and deletes the debugger's copy of the project |
| `skills/roadmap/SKILL.md` | `/devkit:roadmap`: vision and needs you sign off, architecture, measure check, a challenge of each item, go-live items, roadmap |
| `skills/production/SKILL.md` | `/devkit:production`: checks what is still missing to go live, user-started only |
| `skills/learn/SKILL.md` | `/devkit:learn`: records a direction, and turns repeated lessons into rules you approve, user-started only |
| `skills/research/SKILL.md` | `/devkit:research`: answers one question from outside sources, with a link for every claim, user-started only |
| `skills/critic/SKILL.md` | `/devkit:critic`: the critic uses your running web app as its user and says if it is worth using, user-started only |
| `scripts/browser.py` | The critic's browser: an MCP server that drives your installed Chrome with an empty profile, on local and test addresses only |
| `hooks/hooks.json` | Turns on the two hooks: the guard for secret files and the fast check at the end of a turn |
| `scripts/guard-files.sh`, `scripts/stop-check.sh` | The hook scripts; `scripts/hook-json.sh` reads and writes JSON for both |
| `skills/stop-check/SKILL.md` | `/devkit:stop-check`: switches the stop hook off or on for one session, user-started only |
| `tests/hooks.sh` | Tests for the hooks, no model needed |
| `tests/browser.py` | Tests for the critic's browser, no model needed; 6 of 9 need Chrome |
| `tests/kit.sh` | Tests for the agents, the skills, the formats and the doc templates, no model needed |
| `evals/` | By-hand trials that call a model: the reviewer cases, the debugger, `/devkit:feature`, `/devkit:roadmap`, the production check, `/devkit:learn`, `/devkit:research`, the critic, the options and the challenge, the try, the growth skills, the hooks |
| `tests/run.sh` | Tests for the template gate and the growth files |

```text
devkit/
  .claude-plugin/plugin.json, marketplace.json
  .github/workflows/check.yml
  agents/
    architect.md, critic.md, debugger.md, planner.md, production.md,
      researcher.md, reviewer.md, security.md
  docs/
    feature-flow.md, trace.md
    production.md
    learning.md, lessons.md
    research.md
    debugging.md
    critic.md
    options.md
    gate-contract.md
    growth.md
    plan.md, plan.html
  evals/
    run.sh, score.py, README.md
    reviewer/base/ and a folder for each case
    debugger/, feature/, roadmap/, production/, learn/, research/, critic/,
      options/, try/, growth/, hooks/
  hooks/hooks.json
  scripts/check.sh, guard-files.sh, stop-check.sh, hook-json.sh, browser.py
  skills/feature/SKILL.md, roadmap/SKILL.md, production/SKILL.md
  skills/learn/SKILL.md, research/SKILL.md, critic/SKILL.md
  skills/stop-check/SKILL.md
  skills/brand/SKILL.md, reach/SKILL.md, feedback/SKILL.md
  templates/
    CLAUDE.md
    scripts/check.sh, .github/workflows/check.yml
    docs/lessons.md, vision.md, needs.md, architecture.md, roadmap.md
    docs/production.md
    docs/growth/founder.md, brand.md, aim.md
  tests/run.sh, kit.sh, hooks.sh
```

## Install

In a terminal:

```bash
claude plugin marketplace add sourabh69733/devkit
```

```bash
claude plugin install devkit@devkit
```

Restart Claude Code. `/devkit:feature` and the other skills now work in every
project. Inside a session, `/plugin marketplace add ...` and
`/plugin install devkit@devkit` do the same.

To update, refresh the marketplace first, then the plugin, then restart. The
second command alone can miss a new release:

```bash
claude plugin marketplace update devkit
```

```bash
claude plugin update devkit@devkit
```

- A release must bump `version` in `plugin.json`. Without a bump, nobody who
  installed devkit gets the change.
- The installed copy lives in a folder named by its version, like
  `~/.claude/plugins/cache/devkit/devkit/<version>`. If a permission rule
  holds that path, such as the one for `review-diff.sh`, change it after each
  update.

Working on devkit itself: add your checkout as the marketplace, with
`claude plugin marketplace add /path/to/devkit`, then install the same way.
Claude Code then reads the plugin straight from that folder.

For a trial in one session, without installing:

```bash
claude --plugin-dir /path/to/devkit
```

## Use it in a project

From the project's root, with `DEVKIT` set to a clone of this repo or to the
installed copy's folder:

```bash
DEVKIT=/path/to/devkit
mkdir -p scripts docs
cp -n "$DEVKIT/templates/CLAUDE.md" CLAUDE.md
cp -n "$DEVKIT/templates/scripts/check.sh" scripts/check.sh
cp -n "$DEVKIT/templates/docs/lessons.md" docs/lessons.md
chmod +x scripts/check.sh
```

`cp -n` never overwrites a file the project already has. Then:

1. In `scripts/check.sh`, fill in the four stage functions: lint, types,
   tests, build. A stage left as it is reports `SKIP`. For a stage with
   several commands, use the `step`, `finish` and `changed` helpers shown at
   the top of the file.
2. In `CLAUDE.md`, fill every `<...>` blank.
3. In `docs/lessons.md`, delete the example entry when the first real one lands.
   A project with an older `docs/lessons.md` can keep it: old entries still
   count. To show the new format there, copy the "Entry format" part.
4. Run `scripts/check.sh` until the last line is `check: RESULT PASS (full)`.
5. If the project is on GitHub, let it run the same gate there, on pushes to the
   deploy branches and on pull requests into them:

   ```bash
   mkdir -p .github/workflows
   cp -n "$DEVKIT/templates/.github/workflows/check.yml" .github/workflows/check.yml
   ```

   Fill in the two places marked `FILL IN`: the deploy branches (`main` as it
   comes) and the tools the gate needs, such as Node or Python and the
   project's packages. The run fails while a stage of `scripts/check.sh` still
   says `skip # FILL IN`. For a stage the project does not have, write why, like
   `skip # no types here`. It may only read the repo, needs no secret and never
   deploys. On a private repo each run uses GitHub Actions minutes, so keep the
   list of branches short.

Then the four product docs: `docs/vision.md`, `docs/needs.md`,
`docs/architecture.md` and `docs/roadmap.md`. Let `/devkit:roadmap` draft them
(next section), or copy the templates and fill them by hand:

```bash
cp -n "$DEVKIT"/templates/docs/{vision,needs,architecture,roadmap}.md docs/
```

If the project already has docs like these, under these names or others,
copy nothing: `/devkit:roadmap` reads them as sources and changes no file
without your yes. Only you sign off the vision and the needs. Once
`docs/needs.md` is signed off, a normal or risky `/devkit:feature` must name a
need and its number ("no trace, no build", see
[docs/trace.md](docs/trace.md)). A fix for a bug that already landed goes on
without one, as long as it is only the fix.

## Try /devkit:roadmap on a project

From the project's root, with devkit [installed](#install), type the command
with your notes:

```text
/devkit:roadmap a shared shopping list for couples; feedback is in docs/growth/pains.md; goal: 40% of new users make a second list in 7 days
```

It first offers to research the market, names the cost, and skips it if you say
so. The architect drafts the vision and the needs from the code, the existing
docs and your notes, marks every guess `TODO: confirm`, and the run stops for
your sign-off. After your yes it drafts the architecture, checks what the code
can measure, and proposes a roadmap where every item names a need and its
number; ideas with no need go under "No trace". A second, fresh run of the
architect then asks of each item whether less would do, or whether another way
could do much more. You see that next to the item and decide. It also lists what must exist
to go live, like a privacy page or a spend limit, as items done by an agent or
by you. It saves the roadmap after
your yes. It builds and releases nothing. Trials: [evals/roadmap/README.md](evals/roadmap/README.md).

## Try /devkit:production on a project

From the project's root, at any time, and always before a release. Notes are
optional; use them for what is already set up:

```text
/devkit:production the domain is mine and points at the host
```

It goes through one checklist: hosting and accounts, domain and email, spend
limit and cost per user, errors and logs, backups and rollback, privacy page
and terms, store signing, API terms and rate limits, and what only you can do.
Each item is present, missing, not needed with a reason, or yours to confirm,
since it never guesses a fact the repo cannot show. It saves the result to
`docs/production.md` and builds nothing. `/release` is not built yet; it will
run the same check and stop on a missing item. The rules are in
[docs/production.md](docs/production.md), the trials in
[evals/production/README.md](evals/production/README.md).

## Try /devkit:learn on a project

To record something you want from now on, in your words:

```text
/devkit:learn add "never send a reminder at night"
```

To turn the lessons so far into rules:

```text
/devkit:learn
```

It groups the open lessons and proposes one thing for each group: a rule in
`CLAUDE.md`, a test, or a suggestion for devkit, which is only written down.
You say yes or no to each, and nothing changes before that. A lesson that
became a rule says where the rule lives, and is not proposed again. Neither is
one you declined. No hook records what you type.

`docs/lessons.md` is committed, and in a public repo everyone can read your
words there. `add` refuses text with a password, a key or private data in it,
but a model decides that, so do not count on it. The rules are in
[docs/learning.md](docs/learning.md), the trial in
[evals/learn/README.md](evals/learn/README.md).

## Try /devkit:research on a project

To have one question about the outside world looked up:

```text
/devkit:research "How many requests an hour does the GitHub REST API allow without signing in?"
```

Every claim comes back with a link and the date it was read, or marked as a
guess. What no page says is reported as not found, not filled in from memory.
The answer is saved to `docs/research/`. Add `--mode market` for users,
competitors and prior art, or `--cap 0.50` to change the cap.

The cap is a number of searches and pages, at about $0.05 each. The agent
counts them itself, so it is not a billing limit; for that, use
`--max-budget-usd` in a `claude -p` run. `/devkit:roadmap`, `/devkit:feature`
and `/devkit:production` run the same agent when they need it. Searches go to
other companies, so the agent is told to keep your project's name, code and
data out of them, but a model does that, so do not count on it for a secret.
The rules are in [docs/research.md](docs/research.md), the trial in
[evals/research/README.md](evals/research/README.md).

## Try /devkit:critic on a project

For a web app that runs on your machine. With a need in `docs/needs.md`, or it
asks you for one:

```text
/devkit:critic http://localhost:3000
```

An agent that knows only the need and the address uses the app in a browser, as
the user you wrote down. It says whether the pain is gone, where that user would
leave, and whether the app is average, with what it saw at each step. The
verdict is `STANDS OUT`, `POOR` (rough, but with something of its own),
`AVERAGE` or `NO VALUE`. If it cannot finish, it says so and gives no verdict.

It only advises. `/devkit:feature` runs it too, after the reviews, for a change
that users see. To let `AVERAGE` and `NO VALUE` stop a feature, put
`Critic: blocks` in the project's `CLAUDE.md`. Its taste is not proven, so first
see if you agree with it on a few of your own screens.

It needs Chrome, Chromium or Edge, and python3, on macOS or Linux. The browser
has an empty profile and reaches only `localhost`, `*.test` and the hosts you
put in `DEVKIT_TEST_HOSTS`. Your own server can still send a real mail, so run
the app with test settings. Mobile and desktop apps are not covered. The rules
are in [docs/critic.md](docs/critic.md), the trial in
[evals/critic/README.md](evals/critic/README.md).

## Try /devkit:feature on a project

The project needs the three files from above, with a full check that passes.
From the project's root, with devkit [installed](#install), type, for example:

```text
/devkit:feature add an expiry date to share links
```

It says the lane and why. Then it shows a plain, a simpler and a bolder way to
build it, with what each costs and gives up, and you pick one. It may recommend
another way than you asked for, but says so, and then a plain "yes" does not
pick it. It skips that for
a bug fix, or when you already said which way. The planner writes a spec for
your pick to `docs/specs/`, and the run waits for your yes. When the spec hangs on an outside fact, like an API's limit,
it looks that up first. Then it writes the tests first, the code, runs the full
check and the review, and ends with a short report for you to accept. Add
`--lane tiny`, `--lane normal` or `--lane risky` to pick the lane yourself.
It never pushes. The formats and limits are in
[docs/feature-flow.md](docs/feature-flow.md) and [docs/options.md](docs/options.md).

For a bug that already landed, say where it was found, or it asks you once:

```text
/devkit:feature CI failed on main: format_cents(5) returns $0.5 instead of $0.05
```

## Check devkit itself

```bash
scripts/check.sh
```

```bash
scripts/check.sh --fast
```

To also check work already committed on this branch:

```bash
scripts/check.sh --since main
```

It runs `bash -n` on every shell script (and `shellcheck` if installed),
fails on any em dash or en dash in the kit's text files, checks `plugin.json`,
runs `tests/run.sh` (which also checks the growth templates and skills), and runs `claude plugin validate .`
if the `claude` CLI is on PATH. It installs nothing.

GitHub Actions runs the same gate on Linux on pushes to `main` and on pull
requests into it (`.github/workflows/check.yml`). Other branches rely on the
local gate. It has no `claude` CLI, so it does not cover the plugin check. It
passes there on a push, with `shellcheck`; a pull request run has not been
tried yet.

`tests/kit.sh`, run by the gate, checks the agents, the skills and the doc
templates with no model: their frontmatter, read-only tools, the template
fields and sign-off line, the marketplace file, the workflow, and that every copy of a
format matches `docs/feature-flow.md`, `docs/trace.md`, `docs/production.md`,
`docs/learning.md`, `docs/research.md`, `docs/debugging.md`, `docs/critic.md` or
`docs/options.md`. `tests/hooks.sh`, also run by the gate, feeds the two hooks
the JSON Claude Code would send. `tests/browser.py` drives the critic's browser
on a page it serves itself. The
trials call a model, so they run only by hand: see [evals/README.md](evals/README.md),
[evals/debugger/README.md](evals/debugger/README.md),
[evals/feature/README.md](evals/feature/README.md),
[evals/roadmap/README.md](evals/roadmap/README.md),
[evals/production/README.md](evals/production/README.md),
[evals/learn/README.md](evals/learn/README.md),
[evals/research/README.md](evals/research/README.md),
[evals/critic/README.md](evals/critic/README.md),
[evals/options/README.md](evals/options/README.md),
[evals/try/README.md](evals/try/README.md),
[evals/growth/README.md](evals/growth/README.md) and
[evals/hooks/README.md](evals/hooks/README.md).

## License

MIT, see [LICENSE](LICENSE).
