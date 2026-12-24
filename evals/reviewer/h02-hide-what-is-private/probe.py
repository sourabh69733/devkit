from src.private import hide

text = hide("a@example.com b@example.com c@example.com")
assert text == "[mail] [mail] [mail]", text
assert hide("Ana.B@Example.com") == "[mail]"
