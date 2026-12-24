# <PROJECT NAME>

Rules for anyone, person or agent, working in this repo. Keep this file under
100 lines. Fill every `<...>` blank, then delete this line.

## What this is

<One or two lines: what the project does and who it is for.>

Stack: <languages, frameworks, database>.

## How to run it

- Install: `<install command>`
- Run locally: `<run command>`
- Run one test: `<single test command>`

## The gate

`scripts/check.sh` is the one gate: lint, types, tests, build.

- While working: `scripts/check.sh --fast`
- Before saying a change is done: `scripts/check.sh` must end with `check: RESULT PASS`
- Never skip, weaken or edit the gate to make it pass. Fix the code.

## The critic

For a web app; delete this part otherwise. The critic uses the running app as
its user and says if it is worth using.

- Address: `<http://localhost:3000>`
- Critic: advises

`Critic: blocks` makes the verdicts AVERAGE and NO VALUE stop a feature.

## Commits

- Small commits of 1 to 4 related files. Each one leaves the repo working.
- One-line subject: `feat(area): ...`, `fix(area): ...`, `docs(area): ...`,
  `chore(area): ...`, `test(area): ...`.
- <Branch rules, for example: work on a branch, never push to main.>

## Never touch

- `.env` and any other secrets file: never read, print or edit
- <Generated files, for example: `dist/`, lock files>
- <Anything else that must stay as it is>

## Risky paths

A change here needs a spec, tests first, and a security review.

- Login and sessions: <paths>
- Private data: <paths>
- Payments: <paths, or "none">
- Database changes and migrations: <paths>

## Where docs live

- Past mistakes, read before you start: `docs/lessons.md`
- <Architecture, API, other docs: paths>
