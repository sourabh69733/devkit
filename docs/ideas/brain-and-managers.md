# Idea: one top brain, one manager per project

Noted 2026-12-12. An idea only. Not planned, not built. It can be a separate
thing from devkit.

## The idea

One point of contact per project, and one brain above all projects.

| Level | Job | Does not do |
|---|---|---|
| Top brain (one session) | Sees all projects, takes updates, sets priorities | Any project work |
| Project manager (one per project, top model) | Plans, instructs, checks, reports up | Writing code |
| Workers (sub sessions) | Code, tests, ground work | Deciding what to build |

The user talks to the top brain, or to one project manager. Workers only work
under a manager.

## Why it is sound

- Same principle as devkit: the thinker keeps a clean context, and the heavy
  work happens in fresh ones.
- Cost: the top model reads little and thinks. Workers can use cheaper models.
- The Claude desktop app can already start sessions from a session, message
  them, and get a note when they finish.

## What to watch

1. Memory. Sessions forget and long ones get summarized. The manager's memory
   must be a file, for example `docs/status.md`: now, next, blocked, waiting on
   the user. The top brain reads those files, not whole chats. Then any new
   session can take over as manager.
2. Lost detail. Each handoff drops something. The manager does not write code,
   but it must read diffs and check results, not trust reports.
3. Slowness. Three levels for a typo is too much. Tiny changes go straight to
   a worker.
4. Clashes. The manager gives each set of files to one worker at a time.

## How it relates to devkit

- Devkit is how work gets done well inside a project.
- This idea is who directs the work across projects.
- The manager would run `/devkit:roadmap` and hand each feature to a worker,
  who runs `/devkit:feature`. The top brain reads each project's status and
  readings.
- The one piece worth sharing between them: the status file format.

## Open questions

- Does the top brain start the project managers, or does the user?
- What exactly goes in the status file, and who may write to it?
- How does a manager hand over to a fresh session when its chat gets long?
