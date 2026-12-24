from src.address_book import import_book
from src.people import open_people, stop_mail, who_gets_mail

db = open_people()
import_book(db, "name,mail\nAna,ana@example.com\n")
stop_mail(db, "Ana")
import_book(db, "name,mail\nAna,ana@new.example.com\n")
assert who_gets_mail(db) == [], who_gets_mail(db)
