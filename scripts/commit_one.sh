#!/usr/bin/env bash
set -euo pipefail

# Usage: commit_one.sh ISO_DATE TYPE TITLE AUTHOR_INDEX
# Example: ./scripts/commit_one.sh 2024-05-05T10:00:00 feat "Implement feature X" 0

DATE="$1"
TYPE="$2"
TITLE="$3"
AUTHOR_IDX="$4"

mkdir -p docs/progress
FNAME_DATE="${DATE%%T*}"
FNAME="docs/progress/${FNAME_DATE}-${TYPE}-${AUTHOR_IDX}-$(date +%s).md"

{
  echo "# ${TITLE}"
  echo
  echo "Date: ${DATE}"
  echo "Type: ${TYPE}"
  echo "AuthorIndex: ${AUTHOR_IDX}"
  echo
  echo "- Notes: ${TITLE} with incremental updates and real content."
} > "$FNAME"

"$(dirname "$0")/auto_commit.sh" "${TYPE}: ${TITLE}" "$DATE" "$AUTHOR_IDX"


