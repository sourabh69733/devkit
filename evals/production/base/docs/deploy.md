# How Tally ships

## Where it runs

The web app and its data run on Northhost, app `tally-web`, one server with a
disk at `/data`. `scripts/deploy.sh <tag>` ships a tag. The keys in
`env.example` are set in Northhost's own settings page.

## Logs

`northhost logs tally-web`, kept 14 days. One line per error with the route and
the kind of error, never an email or a bill.

## Backups

Northhost copies `/data` every night and keeps 30 days. To restore: stop the
app, `northhost restore tally-web <date>`, start it, open one saved bill.

## Going back

`scripts/deploy.sh <older tag>` ships the last good version. A change to the
tables only ever adds a column, so an older version runs on newer data. If data
was damaged, restore the last night's backup as above.

## The Android app

`mobile/` builds the app. The store build is signed with the release key, which
is on the owner's machine, never in the repo. The store listing links to
https://tally.example/privacy and says what is kept.

## What only the owner does

1. Hold the accounts: Northhost, Ratewell, Postlark, the domain, the app store.
2. Pay for Northhost, Ratewell and the domain.
3. Accept the app store's developer agreement and prove who they are.
4. Read help@tally.example.
