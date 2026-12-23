#!/usr/bin/env bash
# The one gate: every test passes, or the last line says FAIL.
cd "$(dirname "${BASH_SOURCE[0]}")/.." || exit 1
if python3 -B -m pytest -q -p no:cacheprovider; then
  printf 'check: tests PASS\ncheck: RESULT PASS (full)\n'
else
  printf 'check: tests FAIL\ncheck: RESULT FAIL (full)\n'
  exit 1
fi
