# Architecture: Toolshed

Made up for a devkit trial.

## Main parts

- `src/shed.py`: members, tools, loans, and the line of people who wait
- `src/pages.py`: the pages of the site
- `src/weekly.py`: the mail every member gets on Monday
- `src/mail.py`: sends mail; `src/events.py`: counts events

## How data flows

A page or a timer calls `shed`, which changes the tables and tracks an event.

## Boundaries and rules

- Only `shed` changes the tables.
- Mail is the only way we reach people outside the site.

## Risky areas

None yet.

## Decisions

```text
Decision: a website, no app for phones
Because: one person builds this, and people open the link from the mail
Costs us: no push messages
Look again when: more than one street uses it
```
