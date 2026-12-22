# What Tally costs

## Limits

| Service | Plan | Limit |
|---|---|---|
| Northhost | $9 a month, fixed price | the server does not grow on its own |
| Ratewell | $10 a month for 1000 calls a day | hard stop at 1000, no extra charge; we make at most 24 |
| Postlark | free up to 100 mails a day | hard stop at 100; we send at most 24 |

One person can make 20 conversions a day (`RATE_CALLS_PER_DAY` in
`src/store.py`), and a conversion costs nothing extra, since the rates are kept
for an hour.

## Per active user

$19 a month in all, plus $1 for the domain. At 200 active people that is $0.10
each a month. The cost stays the same up to about 2000 people, what one server
can carry in our load test.
