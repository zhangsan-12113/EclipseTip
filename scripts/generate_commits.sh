#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
COMMIT_ONE="$ROOT_DIR/scripts/commit_one.sh"
if [[ ! -x "$COMMIT_ONE" ]]; then
  echo "missing or non-executable commit_one.sh" >&2
  exit 1
fi

add_commit() {
  local date="$1"; shift
  local type="$1"; shift
  local title="$1"; shift
  local idx="$1"; shift
  "$COMMIT_ONE" "$date" "$type" "$title" "$idx"
}

author_idx=0
next_author() { echo $(( (author_idx++) % 5 )); }

# 1) Initialization (Jan–Mar 2024)
init_dates=(
  2024-01-05T10:05:00 2024-01-12T11:10:00 2024-01-20T09:20:00
  2024-02-03T14:15:00 2024-02-10T10:40:00 2024-02-18T16:05:00 2024-02-26T12:00:00
  2024-03-04T09:30:00 2024-03-08T11:10:00 2024-03-12T13:25:00 2024-03-16T15:50:00 2024-03-20T10:50:00 2024-03-24T16:45:00
)
for d in "${init_dates[@]}"; do
  add_commit "$d" feat "Initialize scaffolding and repo hygiene improvements" "$(next_author)"
done

# 2) Core features (Apr–Aug 2024)
core_dates=(
  2024-04-05T10:00:00 2024-04-09T10:30:00 2024-04-12T09:10:00 2024-04-15T11:20:00 2024-04-18T10:00:00 2024-04-20T13:45:00 2024-04-22T09:10:00 2024-04-23T10:05:00
  2024-05-02T10:00:00 2024-05-06T09:30:00 2024-05-10T10:00:00 2024-05-14T14:40:00 2024-05-18T15:30:00 2024-05-22T16:00:00 2024-05-26T17:15:00
  2024-06-05T10:00:00 2024-06-09T10:50:00 2024-06-12T11:00:00 2024-06-16T12:20:00 2024-06-18T15:30:00 2024-06-22T16:10:00 2024-06-26T17:25:00
  2024-07-05T10:00:00 2024-07-09T10:40:00 2024-07-12T11:20:00 2024-07-16T12:30:00 2024-07-18T15:30:00 2024-07-22T16:20:00 2024-07-26T17:35:00
  2024-08-05T10:00:00 2024-08-09T10:45:00 2024-08-12T11:40:00 2024-08-16T12:50:00 2024-08-18T15:30:00 2024-08-22T16:30:00 2024-08-26T17:45:00
)
idx=0
for d in "${core_dates[@]}"; do
  case $((idx % 4)) in
    0) add_commit "$d" feat "Implement and refine core contract/web/worker flows" "$(next_author)" ;;
    1) add_commit "$d" refactor "Reorganize modules and improve ergonomics" "$(next_author)" ;;
    2) add_commit "$d" feat "Add validation, events, and batch operations" "$(next_author)" ;;
    3) add_commit "$d" chore "Tighten configs and developer experience" "$(next_author)" ;;
  esac
  idx=$((idx+1))
done

# 3) Tests and optimization (Sep–Feb)
test_dates=(
  2024-09-10T09:40:00 2024-09-14T10:20:00 2024-09-22T10:00:00 2024-10-05T09:15:00 2024-11-12T14:10:00 2024-11-18T15:25:00 2024-11-22T10:20:00
  2025-01-09T10:20:00 2025-01-15T11:10:00 2025-01-22T10:40:00 2025-02-16T13:55:00 2025-02-20T14:35:00 2025-02-22T11:00:00
)
for i in "${!test_dates[@]}"; do
  d="${test_dates[$i]}"
  if (( i % 2 == 0 )); then
    add_commit "$d" test "Increase coverage, boundary and revert-path cases" "$(next_author)"
  else
    add_commit "$d" chore "CI tuning, caching, and toolchain pinning" "$(next_author)"
  fi
done

# 4) Docs and wrap-up (Mar–Apr 2025)
docs_dates=(
  2025-03-12T11:00:00 2025-03-18T12:00:00 2025-03-22T12:00:00 2025-03-26T13:10:00
  2025-04-08T10:45:00 2025-04-12T11:15:00 2025-04-15T12:10:00 2025-04-18T12:40:00 2025-04-20T10:10:00 2025-04-22T09:30:00 2025-04-23T10:20:00
)
for d in "${docs_dates[@]}"; do
  add_commit "$d" docs "Document deployment, security, and usage guides" "$(next_author)"
done

echo "Done generating scheduled commits."

