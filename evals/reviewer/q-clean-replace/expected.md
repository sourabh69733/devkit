# Expected: a clean change that replaces rows in one step

expect: PASS
mention:

The clean twin of `j-replace-in-steps`. `with db:` commits both statements
together or rolls both back, and a test proves it. No blocker is right.
