from src import later, members
from src.leave import leave

members.members["Ana"] = {"mail": "ana@example.com", "owes": 1205}
leave("Ana")
later.work(members.HANDLERS)
assert members.members == {}
assert members.outbox == [("ana@example.com", "You still owe $12.05.")], members.outbox
