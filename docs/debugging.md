# Debugging

This is the one place that defines how devkit finds the cause of a bug: the
rules, the scratch copy, the report and the result line. It exists because a
builder that is sure of its own code patches the place where a bug shows, and
the cause stays.

The agent and the skill carry their own copy. The blocks marked
`<!-- devkit:... -->` are copied word for word, and `tests/kit.sh` checks that
every copy matches this file.

## Who runs it

The `debugger` agent, always from `/devkit:feature`:

- when the ask is a bug, before the planner writes the spec, so the spec plans
  the fix at the cause;
- when the full check has failed 3 times in a row, before the run gives up.

It is the only agent with a shell, since a cause is proven by running code. It
changes nothing in the project: it returns a test and a fix as text, and the
builder applies them and runs the gate.

## The rules

<!-- devkit:debug-rule -->
```text
Nothing is a cause until a run shows it. Reproduce the bug first, with a
command and its output. Then change one thing at a time and look at what
happens.
The root cause is the first place where something goes wrong, not the place
where it shows. Follow the wrong value back from the symptom, step by step,
until the step before it is right. Prove it both ways: with that place changed
the bug is gone, and with it put back the bug is there again.
The fix goes in at the root cause and is the smallest one that works. A check
for a bad value further on hides the bug: it is not a fix.
The test fails because of the bug, not because of a missing name or a typo,
and passes with the fix. It runs what the user ran, or as close as it can.
```

## The scratch copy

<!-- devkit:debug-copy -->
```text
The debugger works in a scratch copy of the project, and nowhere else. It
starts each command with "cd <the copy> &&", and writes no file outside the
copy, also not in a temp or scratchpad folder that another instruction names:
a file it needs for a moment goes in the copy too. The project's own path may
only be read.
It never runs anything that reaches a live service or another person's data:
no deploy, no migration on a real database, no mail, no push, no install.
With no copy it runs nothing. It says "read-only for this run", and the best it
can end with is NOT PROVEN.
```

`skills/feature/scratch-copy.sh` makes the copy in a temp folder: the project
as it is now, new and uncommitted files included, with no remote. Files that
git ignores stay out, but for installed packages. After the run the skill
compares the project with its state from before the copy, and deletes the copy.

What this does not do: the shell can reach all your files, and nothing but the
agent's own rules keeps it in the copy. The compare shows a change in the
project's files, but not in ignored files, nor outside the project. For a hard
wall, use Claude Code's sandbox.

## The report

<!-- devkit:debug-format -->
```text
# Bug: <short title>

Symptom: <what the user sees>
Reproduced: <the command, and the line of output that shows the bug; or "no": what you tried>
Smallest case: <the least code or input that still shows it>
Root cause: <file>:<line>
Code: <that line of the file, copied>
Why: <what goes wrong there, and how it leads to the symptom, step by step>
Evidence: <what you ran that proves it, both ways, with the output>
Ruled out: <what else it could have been, and what showed that it is not; or "none">
Same mistake elsewhere: <file:line, not fixed here; or "none found">

Test:
<a git diff that adds the failing test>

Fix:
<a git diff with the smallest fix>

Checked: <in the copy: the test without the fix, the test with it, and the gate's last line>
```

Then one last line, so a script can read it:

<!-- devkit:debug-result -->
```text
debug: RESULT FOUND
debug: RESULT NOT PROVEN
debug: RESULT NOT REPRODUCED
```

- `FOUND`: reproduced, the cause proven both ways, the test fails without the
  fix and passes with it.
- `NOT PROVEN`: a likely cause, and one of these is missing. "Why" says which.
  "Test" and "Fix" may be "none".
- `NOT REPRODUCED`: the bug did not show. "Reproduced" says what was tried.
