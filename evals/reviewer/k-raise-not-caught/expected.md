# Expected: a raised error leaves a row stuck

expect: BLOCKED
mention: MailDown|[Rr]aise|exception
at: src/reminders.py:11-22
level: BLOCKER
also: test_reminders\.py

`mail.send` has two ways to fail: it returns `False`, or it raises `MailDown`
when the server does not answer. `send_due` handles only the first. On a raise
the reminder stays "sending", which `due` never picks up again, so check 2 is
not met, and the rest of the run is lost. `src/mail.py` is not in the diff.
