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
  # Skip header, get line idx+2
  local line
  line=$(awk -F, -v n=$((idx+2)) NR==n