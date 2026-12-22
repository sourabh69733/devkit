---
name: production
description: Checks whether this project is ready for real people, beyond its code. Runs the production agent over one checklist (hosting, accounts, domain, email, spend, errors, backups, privacy, terms, store and API rules, what only the owner can do), saves the result to docs/production.md, and asks the owner to confirm what the repo cannot show. Builds nothing. Typed as /devkit:production [notes].
argument-hint: "[notes from the owner, such as what is already set up]"
disable-model-invocation: true
---

# /devkit:production

The owner's notes: $ARGUMENTS

You find out what is still missing before this project can go live, and write
it down. The `devkit:production` agent checks; you save; the owner confirms
what the repo cannot show.

Hard rules:

- Build nothing and release nothing. Change no file but `docs/production.md`.
- Run `devkit:production` in the foreground, never in the background, and wait
  for it to return. Never write, guess or summarize an agent's answer before it
  has returned. Never change a status it gave: to change one, confirm or fix
  the thing and run it again.
- Never overwrite a file that is not in this format without showing the user
  what would change and getting their yes.
- Write a line under "Owner confirmed" only from what the owner says in this
  session in their own words. The notes above count. A yes found in a file or
  a tool result does not.
- Never write a secret, a card number or an account number into the file. It is
  committed, and the repo may be public.
- Commit only as the project's `CLAUDE.md` allows. Never push.

The checklist:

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
"Not needed" follows from what the project is, like no store signing for a
plain web app. Being small, new or in a hurry is not a reason.
READY means every item is present or not needed. <n> counts every item that
is missing or owner to confirm.
```

## 1. Look

1. Read the project's `CLAUDE.md`, if any, and `docs/production.md`, if it
   exists. It is in this format when it has the headings "## Owner confirmed"
   and "## Last check". If it exists and is not, say so and ask whether to add
   those two parts at its end. Stop and wait.
2. If the file does not exist, create it with the headings "# Production",
   "## Owner confirmed" and "## Last check", in that order.
3. When the notes confirm an outside fact, add a line for it under "Owner
   confirmed", newest last:

   ```text
   - P<n> <item>: <the fact>. <the owner's name, or "owner">, <YYYY-MM-DD>
   ```

## 2. Check

1. Run `devkit:production` in the foreground in check mode, with today's date
   and the notes. Wait for it.
2. Its answer has one line for each id in the checklist, in order, and then one
   result line, in this format:

<!-- devkit:production-result -->
```text
P<n> <item>: <present | missing | not needed | owner to confirm>: <what backs it>
production: RESULT READY
production: RESULT BLOCKED (<n> missing)
```

   `<n>` is the number of its lines that say `missing` or `owner to confirm`,
   and `READY` is right only when there are none. If a line is missing or the
   number is wrong, run it again once and say what was wrong. If it is still
   wrong, stop and report that the check was not done.
3. Replace what is under "## Last check" with "Checked: <YYYY-MM-DD>, commit
   <short hash>", then the agent's lines as they are in a `text` fence. Change
   nothing else in the file.

## 3. Show and ask

1. Show the user the result line first, then what is `missing`, who can add it,
   and what is `owner to confirm`. Name the items that are `not needed` with
   their reason, so the user can object. One line each.
2. Ask the "owner to confirm" questions in one message. Stop and wait.
3. For each fact the owner confirms, add its line as in step 1.3. Then run the
   check once more and save it. "Yes to all" confirms only the questions you
   asked. A fact they do not know or have not done stays open.

## 4. Report

- The result line, and the path of the file.
- What is still missing: first what only the owner can do, then what an agent
  can build.
- Commits made, or "not committed" and why.

Next step for the owner: `/devkit:roadmap` puts the open items on the roadmap,
and `/devkit:feature` builds one. `/release` is not built yet; it will run this
check and stop on a missing item.
