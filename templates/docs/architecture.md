# Architecture: <PRODUCT NAME>

How the product is built today: the parts, how data moves, the rules between
parts, and the risky areas. One page. Drafted from the code; anything not yet
confirmed is marked `TODO: confirm`. Fill every `<...>` blank.

## Main parts

| Part | Does | Code |
|---|---|---|
| <name> | <one line> | <path> |

## How data flows

<!-- One common path, step by step, from the user's action to what they see. -->
1. <...>

## Boundaries and rules

<!-- What may call what, where data may go, what must never happen. -->
- <...>

## Risky areas

<!-- Login, private data, payments, database changes, outside companies.
Keep in step with "Risky paths" in CLAUDE.md. -->
- <area>: <paths>, <what could go wrong>

## Decisions

Each choice names the need (`N<n>`), guardrail (`G<n>`) or limit behind it. A
choice with none is a guess and is marked `TODO: confirm`.

```text
Decision: <what we chose>
Because: <need, guardrail or limit>
Costs us: <what it makes harder>
Look again when: <what would change the answer>
```

## EXAMPLE (made up: delete it when you add the first real decision)

```text
Decision: stream replies to the chat window
Because: N2, first word in under 2 s
Costs us: a harder client
Look again when: full replies take under 1 s
```
