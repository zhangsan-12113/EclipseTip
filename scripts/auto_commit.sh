#!/usr/bin/env bash
set -euo pipefail
CSV_PATH="/Users/xinyuwang/Desktop/github_accounts.csv"
if [[ ! -f "$CSV_PATH" ]]; then
  echo "Accounts CSV not found: $CSV_PATH" >&2
  exit 1
fi
# usage: set_author_by_index 0-based-index
set_author_by_index() {
  local idx="$1"
  local n line
  n=$((idx+2))
  line=$(sed -n "${n}p" "$CSV_PATH")
  # Parse CSV (username,email,token)
  local username email token
  username=$(printf '%s' "$line" | cut -d, -f1)
  email=$(printf '%s' "$line" | cut -d, -f2)
  token=$(printf '%s' "$line" | cut -d, -f3)
  if [[ -z "${username:-}" || -z "${email:-}" ]]; then
    echo "Failed to parse author at index $idx (line: $line)" >&2
    exit 1
  fi
  git config user.name "$username"
  git config user.email "$email"
}
# usage: do_commit "commit message" "ISO_DATE" author_index
do_commit() {
  local message="$1"
  local date="$2"
  local author_index="$3"
  set_author_by_index "$author_index"
  GIT_AUTHOR_DATE="$date" GIT_COMMITTER_DATE="$date" git add -A
  GIT_AUTHOR_DATE="$date" GIT_COMMITTER_DATE="$date" git commit -m "$message"
}

if [[ ${1:-} != "" && ${2:-} != "" && ${3:-} != "" ]]; then
  do_commit "$1" "$2" "$3"
fi
