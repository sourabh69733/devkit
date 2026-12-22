# Production

What must exist before real people use this, beyond the code.
`/devkit:production` fills in the last part; the owner confirms what the repo
cannot show. Fill every `<...>` blank. Never write a secret, a card or an
account number here.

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

## Owner confirmed

Facts from outside the repo, in the owner's own words, newest last.

- <P3 domain>: <the fact>. <owner>, <YYYY-MM-DD>

## Last check

### EXAMPLE (made up: delete it when the first real check is saved)

```text
P1 hosting: present: scripts/deploy.sh:4 deploys to Northhost
P2 accounts: owner to confirm: do you hold the Northhost and Ratewell accounts?
P3 domain: present: owner confirmed on 2026-12-10
P4 email: missing: no address on any page, to be added by agent
P5 spend limit: missing: no limit on Ratewell calls, to be added by owner
P6 cost per user: present: docs/costs.md:8
P7 errors: present: src/alerts.py:12 mails the owner
P8 logs: present: src/app.py:30 logs the route and the error only
P9 backups: owner to confirm: was a restore ever tried?
P10 rollback: present: docs/deploy.md:15
P11 privacy page: missing: no page or route, to be added by agent
P12 terms: present: pages/terms.html, linked from src/app.py:22
P13 store and signing: not needed: a web app, no store build
P14 api terms: present: docs/apis.md:6, Ratewell, read 2026-12-01
P15 rate limits: present: src/rates.py:18 caches for an hour
P16 owner tasks: owner to confirm: are all four in docs/deploy.md:20 done?
production: RESULT BLOCKED (6 missing)
```
