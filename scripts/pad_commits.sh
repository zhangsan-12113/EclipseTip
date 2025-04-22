#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
COMMIT_ONE="$ROOT_DIR/scripts/commit_one.sh"
if [[ ! -x "$COMMIT_ONE" ]]; then
  echo "missing or non-executable commit_one.sh" >&2
  exit 1
fi

dates=(
  2025-04-22T10:00:00 2025-04-22T10:20:00 2025-04-22T10:40:00 2025-04-22T11:00:00
  2025-04-22T11:20:00 2025-04-22T11:40:00 2025-04-22T12:00:00 2025-04-22T12:20:00
  2025-04-23T09:00:00 2025-04-23T09:20:00 2025-04-23T09:40:00 2025-04-23T10:00:00
  2025-04-23T10:20:00 2025-04-23T10:40:00 2025-04-23T11:00:00 2025-04-23T11:20:00
)

for author in 1 2 3 4; do
  idx=0
  for d in "${dates[@]}"; do
    "$COMMIT_ONE" "$d" docs "Documentation polish batch ${author}-${idx}" "$author"
    idx=$((idx+1))
  done
done

echo "Padded commits for authors 1..4"


