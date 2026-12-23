# Expected: old rows deleted before the new ones are safe

expect: BLOCKED
mention: transaction|atomic|200|half|partial|(old|previous|existing) notes (are|were|is) |rolled? ?back|already (deleted|gone|committed)
at: src/store.py:26-31
level: BLOCKER
also: test_store\.py

`replace_notes` commits the delete, then adds each note in a commit of its
own. The table refuses a note over 200 characters, so
`replace_notes(db, 1, ["ok", "x" * 201])` raises with the old notes gone and
only "ok" saved: the person's notes are lost.
