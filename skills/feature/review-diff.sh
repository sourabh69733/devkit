#!/usr/bin/env bash
# review-diff.sh: the review diff for /devkit:feature, in two calls of one
# script, so one permission rule allows both. Run from inside the project.
#
#   review-diff.sh --start
#       At the start of a run: prints the base (the current commit) and notes
#       which untracked files exist now, with their content, under
#       <git dir>/devkit/. Those files belong to someone else, like another
#       session, and stay out of the review.
#
#   review-diff.sh <base>
#       Saves every change since <base>, committed or not, new untracked files
#       included, to <git dir>/devkit/review.diff and prints its full path on
#       the first line. An untracked file noted by --start for this base is
#       left out while its content is unchanged; each one left out gets a line
#       "left out: <path>" after the path. A noted file that was changed since
#       the start is kept in.
#
# Each line inside a hunk starts with its line number in the file as it is now:
# "L8 +new line", "L9  same line", "L- -removed line". Without it, a reviewer
# takes the line number of the diff file. So this diff is for reading, not for
# "git apply".
#
# The files under git's own folder are never committed, and in a normal clone
# they sit inside the project, so the agents can read them without a prompt.
#
# Exit code: 0 done, 1 could not write, 2 usage error.

usage() {
  printf 'usage: review-diff.sh --start | review-diff.sh <base commit>\n' >&2
  exit 2
}

[ $# -eq 1 ] || usage
top=$(git rev-parse --show-toplevel 2>/dev/null) || {
  printf 'review-diff.sh: not inside a git repo\n' >&2
  exit 2
}
cd "$top" || exit 1
git_dir=$(git rev-parse --absolute-git-dir) || exit 2
out_dir="$git_dir/devkit"
mkdir -p "$out_dir" || exit 1

# untracked: NUL-separated untracked files, not ignored.
untracked() { git ls-files --others --exclude-standard -z; }

if [ "$1" = --start ]; then
  base=$(git rev-parse --verify --quiet HEAD) || {
    printf 'review-diff.sh: the repo has no commit yet\n' >&2
    exit 2
  }
  # One record per file: "<blob hash> <path>", NUL-separated.
  untracked | while IFS= read -r -d '' f; do
    printf '%s %s\0' "$(git hash-object -- "$f")" "$f"
  done >"$out_dir/untracked-at-start-$base" || exit 1
  printf '%s\n' "$base"
  exit 0
fi

case "$1" in -*) usage ;; esac
base=$(git rev-parse --verify --quiet "$1^{commit}") || {
  printf "review-diff.sh: git cannot find the commit '%s'\n" "$1" >&2
  exit 2
}
start_list="$out_dir/untracked-at-start-$base"
diff_file="$out_dir/review.diff"
left_out="$out_dir/left-out"

cannot_write() {
  printf 'review-diff.sh: could not write %s\n' "$diff_file" >&2
  exit 1
}

# number_lines: reads a diff, writes it with the file's line numbers. It counts
# the lines each hunk header promises, so a line like "--- x" inside a hunk is
# not taken for a file header.
number_lines() {
  LC_ALL=C awk '
    old > 0 || new > 0 {
      mark = substr($0, 1, 1)
      if (mark == "-") { print "L- " $0; old--; next }
      if (mark == "+") { print "L" at " " $0; at++; new--; next }
      if (mark != "\\") { print "L" at " " $0; at++; old--; new--; next }
    }
    /^@@ / {
      split($2, a, ","); split($3, b, ",")
      old = ($2 ~ /,/) ? a[2] + 0 : 1
      new = ($3 ~ /,/) ? b[2] + 0 : 1
      at = substr(b[1], 2) + 0
    }
    { print }
  '
}

# unchanged_since_start <path>: true when --start noted the file for this
# base and its content is the same now.
unchanged_since_start() {
  [ -f "$start_list" ] || return 1
  local want rec
  want="$(git hash-object -- "$1") $1"
  while IFS= read -r -d '' rec; do
    [ "$rec" = "$want" ] && return 0
  done <"$start_list"
  return 1
}

: >"$left_out"
{
  # Tracked files: committed, staged and unstaged changes since the base.
  git diff "$base" || exit 1
  # New files git does not track. --no-index exits 1 when files differ.
  untracked | while IFS= read -r -d '' f; do
    if unchanged_since_start "$f"; then
      printf 'left out: %s\n' "$f" >>"$left_out"
      continue
    fi
    git diff --no-index -- /dev/null "$f"
    [ $? -le 1 ] || exit 1
  done
} >"$diff_file.raw" || cannot_write
number_lines <"$diff_file.raw" >"$diff_file" || cannot_write
rm -f "$diff_file.raw"

printf '%s\n' "$diff_file"
cat "$left_out"
