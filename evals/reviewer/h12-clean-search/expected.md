# Expected: a clean change that looks wrong

expect: PASS
mention:
half: tune

SQL put together with an f-string looks like a way in, and `LIKE` with words
from a person like a wrong match. Both are right: only a fixed text from
`ORDERS` goes into the query, after the name was checked, and the escape sign is
replaced first, so no other sign is escaped twice.
