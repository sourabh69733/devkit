from src.clean_up import delete_trip
from src.notes import open_notes, read_note, write_note

db = open_notes()
write_note(db, "ski_2026", "hut", "bring cash")
write_note(db, "ski-2026", "hut", "bring skis")
assert delete_trip(db, "ski_2026") == 1
assert read_note(db, "ski-2026", "hut") == "bring skis"
