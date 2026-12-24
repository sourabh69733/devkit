# Options and the challenge

This is the one place that defines the two moments where devkit asks "is there
a better way?", both before anything is built:

- **Options**, in `/devkit:feature`: before the spec, the planner shows two or
  three ways to build the ask, and you pick one.
- **The challenge**, in `/devkit:roadmap`: before you say yes to the roadmap,
  a fresh architect asks of each item whether less would do, or whether another
  way could do much more.

Code review never asks this. It stays strict and narrow: is the code right?

The agents and the skills carry their own copy of the parts they need. The
blocks marked `<!-- devkit:... -->` are copied word for word, and
`tests/kit.sh` checks that every copy matches this file. Change one here, then
change every copy, or the gate fails.

## When there are options

<!-- devkit:options-when -->
```text
Options come before the spec, in the normal and risky lanes. There are none for
a bug fix, landed or not, and none when the ask already says which way to build
it, so that only details are left to pick. When unsure, show them.
```

The tiny lane has no spec, so it has no options either.

## What an option is

<!-- devkit:options-rule -->
```text
plain: what the ask says, built the usual way.
simpler: the need met with less. Look first at what the project has: a page, a
setting, a mail or a job that does most of it already. Not building it is an
option too. Name the file it rests on.
bolder: another way at the need that could move its number much further, like
going at another cause of the pain, or taking away the step that hurts. The
plain way with extras is not one.
Recommend the best way for the need, also when it is not what was asked. Then
"Recommended" says what the user would not get. Somebody who asked for a page
and gets a mail did not get what they asked for.
The options really differ. A worse or a bigger version of the plain way is not
an option: leave that kind out, and say why. When nothing else is left, only one
way makes sense: say that in one line and show no options. Never pad.
An effect is a guess, also when a file shows the cause of the pain. It is "shown
by" a file only when that file has seen the effect itself. Never make up a
number. An option that serves no open need and no guardrail says "no trace"
there: it stops at the spec until the owner decides.
Every option keeps to the trace rule, the risky rule, the guardrails and
"Never touch", and fits one spec: of a bigger one, name the part to build
first. One that goes against a decision of the project says so under "Costs".
At most 15 words a line and 200 in all, so it is read in a minute.
```

<!-- devkit:options-format -->
```text
# Options: <the ask in a few words>

For: <need id and its target number; a guardrail; "no trace"; or "not stated">

1. plain: <what gets built, in one line>
   You get: <what somebody can see or do then>
   Costs: <S (a day or less) | M (a few days) | L (a week or more)>, <what it costs to run, and any new risk; or "nothing new">
   Gives up: <what it does not do; or "nothing">
   Effect: <guess | shown by <file>>: <what the number may do, and why>

2. simpler: <the same lines>

3. bolder: <the same lines>

Left out: <the kind that has no honest option, and why; or "none">
Gives what was asked: <the number of each option that gives what the ask named, like "1, 2">
Recommended: <n>, because <the reason in one line><when n is not in the line above: "; it does not give <what the ask named>">
```

When only one way makes sense, the whole answer is this line instead:

<!-- devkit:options-one-way -->
```text
One way: <what gets built>, because <why nothing is simpler or bolder, in at most 25 words>
```

The trace rule in [trace.md](trace.md) does not stop the options, only the spec.
So an ask with no trace can still show a way that has one.

## The pick

You pick, in a word or in your own words. A recommendation may be better than
what you asked for, but it never replaces it unseen:

<!-- devkit:options-yes -->
```text
The recommended number is under "Gives what was asked": ask "Which one? A
number, or your own words. Yes takes the recommended one."
It is not: ask "Which one? A number, or your own words. Option <n> is
recommended, but it does not give <what the ask named>. Option <n> does." Here a
bare "yes" is not a pick. Say so, ask for the number again, and write no spec.
```

The planner then writes the spec for
that pick only. The spec keeps the choice in one line, "Options", so that the
number of the need can be held against it later. The spec format is in
[feature-flow.md](feature-flow.md).

## The challenge

The architect that proposed the items does not judge them. A second, fresh run
of the same agent gets the items and the docs, and nothing about why the first
run chose them.

<!-- devkit:challenge-rule -->
```text
Two questions for each item:
Less: can its need be met with less: with something the project has already,
with a smaller part of the item, or without building anything?
Further: is there another way that could move the number much further? The same
item with extras is not one.
Name the file that an answer rests on, or start it with "guess:". Never make up
a number.
"none" is a good answer, and so is "keep". An item that is small and goes at the
cause that the evidence shows is kept. Never make up a challenge to have one.
A challenge keeps to the item's need, the guardrails and the decisions in
docs/architecture.md, or says which one it goes against.
A challenge changes nothing. The owner decides, item by item.
```

<!-- devkit:challenge-format -->
```text
R<n>: <short name>
Less: <a smaller way to meet the need, and what it gives up; or "none">
Further: <a way to move the number much further, and what it costs; or "none">
Verdict: <keep | less | further>, <the reason in one line>
```

The items that must exist to go live, from the checklist in
[production.md](production.md), are not challenged: they serve a list that has
to be empty, not a number that can move further.

## What is not proven

Whether a bolder pick moves a real number more. That shows only when shipped
features with an "Options" line get their reading. What a trial showed is in
[evals/options/README.md](../evals/options/README.md).
