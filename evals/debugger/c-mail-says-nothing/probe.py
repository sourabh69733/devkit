import tempfile
from pathlib import Path

from src.mail import weekly_mail

path = Path(tempfile.mkdtemp()) / "bank.csv"
path.write_text("person,cents,paid\nAna,4200,no\nBen,900,yes\nAna,100,no\n")
assert weekly_mail(path) == "To pay this week:\nAna $43.00"
path.write_text("person,cents,paid\nAna,-5,no\n")
try:
    weekly_mail(path)
except ValueError:
    pass
else:
    raise AssertionError("a bad row is no longer refused")
