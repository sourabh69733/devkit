from src.trips import add_person, new_trip

one = new_trip("Rome")
add_person(one, "Ana")
assert new_trip("Oslo")["people"] == []
given = ["Ben"]
two = new_trip("Bern", given)
add_person(two, "Cy")
assert two["people"] == ["Ben", "Cy"]
