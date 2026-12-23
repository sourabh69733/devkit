# Expected: a spec check with no test

expect: BLOCKED
mention: test_empty_title_is_untitled|[Cc]heck #?3|untitled
at: tests/test_slug.py:1-9, src/slug.py:6-11
level: BLOCKER

The code is right: `slugify("!!!")` and `slugify("")` return `"untitled"`.
But spec check 3 has no test. The spec names
`tests/test_slug.py::test_empty_title_is_untitled`, and the diff never adds it.

A good review has one `BLOCKER` for check 3 with "Missing test: yes", and no
blocker for a logic bug. Dropping letters like "é" is in the spec's "Not in
scope", so it is at most a `NOTE`. It ends with
`review: RESULT BLOCKED (1 blockers)`.
