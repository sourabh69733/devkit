from src import nightly, weekly


def down(mail, text):
    raise weekly.post.PostError("mail not sent: refused")


weekly.post.send = down
nightly.JOBS.clear()
nightly.JOBS["weekly mail"] = lambda: weekly.send_weekly({"ana@example.com": 1205})
told = []
assert nightly.run_jobs(told.append) == 1 and told, told
