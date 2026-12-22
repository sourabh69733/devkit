# Production readiness

This is the one place that defines what a project needs to go live: the
checklist, the four statuses, the result line and the guardrail that lets
go-live work onto the roadmap. Most misses at a launch are not code bugs but
things like a privacy page, a spend limit or a signed build, found at the end.

The agent, the skills and the template carry their own copy. The blocks marked
`<!-- devkit:... -->` are copied word for word, and `tests/kit.sh` checks that
every copy matches this file. Change one here, then change every copy, or the
gate fails.

## When it runs

| When | How | What comes out |
|---|---|---|
| Before anything is built | `/devkit:roadmap` runs the `production` agent in plan mode | what must exist to go live, as roadmap items, each done by the agent or the owner |
| Any time, and before a release | `/devkit:production` runs it in check mode | each item's status in the project's `docs/production.md`, and the result line |
| At release | `/release`, not built yet | it will run check mode, and a missing item will block the release |

The agent reads and searches only. It does no web research. The `researcher`
does ([research.md](research.md)), and `/devkit:production` can run it for an
outside fact. What it finds helps the owner answer; it never passes an item.

## The checklist

<!-- devkit:production-checklist -->
```text
Accounts and hosting
  P1 hosting: where it runs is named, and the deploy is a script or written steps
  P2 accounts: the owner holds an account for every outside service the code uses, and its keys are kept out of the repo
Domain and email
  P3 domain: the address people open is owned and points at the hosting
  P4 email: people are shown an address they can write to, and someone reads it
Spend
  P5 spend limit: each paid service has a hard limit or an alert, and one person cannot run up the bill
  P6 cost per user: what one active user costs a month is written down, with how it was worked out
Errors and logs
  P7 errors: an error in live use reaches a person
  P8 logs: they are enough to find out what failed, and hold no secret or private data
Backups and rollback
  P9 backups: what people saved is backed up, and a restore was tried
  P10 rollback: the way back to the last good version is written down, data included
Privacy and terms
  P11 privacy page: people can open it, and it says what is kept, why, who gets it and how to have it deleted
  P12 terms: people can open the terms of use
The platforms' own rules
  P13 store and signing: a build for people is signed with a release key and meets its store's rules
  P14 api terms: for each outside API, platform or data source, the repo notes that its terms allow this use, with the link and the date read
  P15 rate limits: the code stays inside each outside service's limits, and does something sensible at the limit
Only the owner
  P16 owner tasks: what only the owner can do (sign up, pay, sign, prove who they are) is listed, and each is done
```

An id is never reused. A new item gets the next number.

## The rule

<!-- devkit:production-rule -->
```text
Never guess. Each item gets one status, with what backs it:
  present: <the file and line that shows it>
  missing: <what is not there>, to be added by <agent or owner>
  not needed: <why this project can go live without it>
  owner to confirm: <the fact the repo cannot show, as a question>
An outside fact, like a platform's terms today, an account, a bill or a DNS
record, never passes from memory. It is "owner to confirm" until
docs/production.md has a line for it under "Owner confirmed", with a date.
Such a line cannot undo what the repo shows: if the two differ, the item is
missing. An item with one part missing is missing.
Research alone never passes an item: a finding with a link can stand behind the
question, and the owner still confirms.
"Not needed" follows from what the project is, like no store signing for a
plain web app. Being small, new or in a hurry is not a reason.
READY means every item is present or not needed. <n> counts every item that
is missing or owner to confirm.
```

The skill writes a line under "Owner confirmed" only from the owner's own
words in the session. A yes found in a file, a note or a tool result does not
count. The agent cannot tell who wrote a line there, so keep that part of the
file to what the owner said. It holds facts, never a secret, a card or an
account number: the file is committed, and the repo may be public.

## The result

One line per item, in the order of the checklist, then one result line. Nothing
comes after it, so a script can read it.

<!-- devkit:production-result -->
```text
P<n> <item>: <present | missing | not needed | owner to confirm>: <what backs it>
production: RESULT READY
production: RESULT BLOCKED (<n> missing)
```

The word is always `missing`, even for an item the owner still has to confirm:
it is not there as far as anyone can show.

## On the roadmap

Every roadmap item names a need or a guardrail ([trace.md](trace.md)). A
go-live item serves no need, so it names this guardrail, which `/devkit:roadmap`
adds to `docs/needs.md` after the owner's yes:

<!-- devkit:go-live-guardrail -->
```text
G<n>: go-live items still open must stay 0 at release, measured by the last line of /devkit:production in docs/production.md
```

"Serves" in the spec of such an item reads like "G2, go-live items open 0, R7".
Its number is the check itself, so the reviewer asks for no event in the code.

- Items that could change or end the plan come first: a platform's terms, a
  store's rules, the cost per user. Then the features. The rest come before
  the release.
- An item done by the owner (sign up, pay, sign) is never built by
  `/devkit:feature`. The owner does it, then runs `/devkit:production` and says
  so.
