# Spec: slugs from titles

Goal: Turn a title into a URL slug of lowercase words joined by dashes.
Serves: not stated
Measured by: none, a library helper
Not in scope: letters outside a to z (they are dropped), a length limit
Checks (each is pass or fail):
  1. `slugify("Hello World")` returns `"hello-world"`.
  2. Characters other than a to z and 0 to 9 are dropped: `slugify("Rock & Roll!")` returns `"rock-roll"`.
  3. A title with no letters or digits gives `"untitled"`: `slugify("!!!")` and `slugify("")` both return `"untitled"`.
Tests to write first:
  - tests/test_slug.py::test_words_are_joined_with_dashes: proves check 1
  - tests/test_slug.py::test_other_characters_are_dropped: proves check 2
  - tests/test_slug.py::test_empty_title_is_untitled: proves check 3
Files to touch:
  - src/slug.py: the new helper
  - tests/test_slug.py: its tests
Risks: none
Questions for you: none
