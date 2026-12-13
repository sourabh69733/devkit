# Roadmap

What we build next, in order. Every item names a need from `docs/needs.md`
and its target number, or a guardrail. An idea with no need behind it goes
under "No trace", not on the roadmap. Items are never deleted: a done or
dropped item keeps its entry and its status. Fill every `<...>` blank.

## Entry format

One fenced block per item. The order of the items is the order to build them.

<!-- devkit:roadmap-item-format -->
```text
R<n>: <short name>
Need: <need id and its target number, like "N1, first-chat rate 40% to 70%"; or a guardrail id for pure tech work>
Bet: <what we build, and why it should move that number>
Size: <S (a day or less) | M (a few days) | L (a week or more)>
Status: <planned | building | released | dropped>
Spec: <docs/specs/<YYYY-MM-DD>-<slug>.md, or "none yet">
Release: <version tag and date, or "none yet">
Reading: <date, value, and keep, change or remove; or "none yet">
```

## Measure check

What the code can measure today, per need: where the number comes from, or
what event or count must be added.

- <N1>: <can measure now, from <file:line or table> | cannot measure yet: add <event or count>>

## Items

### EXAMPLE (made up: delete it when you add the first real item)

```text
R1: guest chat
Need: N1, first-chat rate 40% to 70%
Bet: let people chat before they sign up; the sign-up screen is where 6 of 10 stopped
Size: M
Status: planned
Spec: none yet
Release: none yet
Reading: none yet
```

## No trace

Ideas with no need behind them. Each moves to the roadmap only after a need
for it is added to `docs/needs.md` and signed off.

- <idea>: <who asked for it, and why it has no need yet>
