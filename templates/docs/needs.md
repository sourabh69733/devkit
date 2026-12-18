# Needs

The pains this product serves, each with a target number. Every normal or
risky feature names one of these, or a guardrail ("no trace, no build"). A fix
for a bug that already landed may go without.
The owner writes them or signs off a draft. Evidence is never made up: a
guess starts with `guess:`. Fill every `<...>` blank.

## Entry format

One fenced block per need, newest id last. Ids are never reused.

<!-- devkit:need-format -->
```text
N<n>: <short name>
Who: <who has the pain, narrow enough to tell if a person is in the group>
Pain: <what goes wrong for them, in their words where we have them>
Evidence: <a quote, a count or a file, and where it comes from, like "6 of 10 testers stopped at sign-up (docs/growth/pains.md)"; or "guess: <why we think so>">
Target number: <metric>, <value now, or "unknown">, goal <goal> by <YYYY-MM-DD>
Measured by: <the event or count that gives the number; or "cannot measure yet: add <event or count>">
Status: <draft | open | met | dropped>
Readings: <date, value, and keep, change or remove; or "none yet">
```

## Needs

### EXAMPLE (made up: delete it when you add the first real need)

```text
N1: new people leave before their first chat
Who: people who open the app for the first time on a phone
Pain: "I didn't want to make an account just to try it"
Evidence: 6 of 10 testers stopped at the sign-up screen (docs/growth/pains.md)
Target number: first-chat rate, 40% now, goal 70% by 2027-03-31
Measured by: events chat_started and signup_done
Status: open
Readings: none yet
```

## Guardrails

Numbers that must not get worse. Pure tech work names one of these.

```text
G<n>: <metric> must stay <limit>, measured by <event or count>
```

## Sign-off

<!-- The rule: devkit docs/trace.md, "Sign-off". Only the owner's own yes
changes this line, to "Signed off: <owner>, <YYYY-MM-DD>". -->
Signed off: not yet
