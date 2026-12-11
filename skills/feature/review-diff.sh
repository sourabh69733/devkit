#!/usr/bin/env bash
# review-diff.sh <base>: saves every change since <base> for the reviewers,
# committed or not, new untracked files included, and prints the file's full
# path. Run from inside the project. Used by /devkit:feature.
#
# The file goes under git's own folder, so it is never committed, and in a
# normal clone the agents can read it without a permission prompt:
#   <git dir>/devkit/review.diff
#
# Exit code: 0 saved, 2 usage error (no base, or git cannot find it).

base=${1:-}
[ -n "$base" ] || {
  printf 'usage: review-diff.sh <base commit>\n' >&2
  exit 2
}
git rev-parse --verify --quiet "$base^{commit}" >/dev/null || {
  printf "review-diff.sh: git cannot find the commit '%s'\n" "$base" >&2
  exit 2
}

top=$(git rev-parse --show-toplevel) || exit 2
cd "$top" || exit 1
git_dir=$(git rev-parse --absolute-git-dir) || exit 2
diff_file="$git_dir/devkit/review.diff"
mkdir -p "$git_dir/devkit" || exit 1

{
  # Tracked files: committed, staged and unstaged changes since the base.
  git diff "$base" || exit 1
  # New files git does not track yet. --no-index exits 1 when files differ.
  git ls-files --others --exclude-standard -z |
    while IFS= read -r -d '' f; do
      git diff --no-index -- /dev/null "$f"
      [ $? -le 1 ] || exit 1
    done
} >"$diff_file" || {
  printf 'review-diff.sh: could not write %s\n' "$diff_file" >&2
  exit 1
}

printf '%s\n' "$diff_file"
