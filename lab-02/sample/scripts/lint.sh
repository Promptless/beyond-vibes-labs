#!/usr/bin/env bash
# Fails when a docs page uses a word the style guide bans.
set -euo pipefail
cd "$(dirname "$0")/.."
if grep -rnwiE 'simply|just|easy|obviously' docs --include='*.md' --exclude-dir=contributing; then
  echo "lint: remove the words above; see docs/contributing/style-guide.md" >&2
  exit 1
fi
echo "lint: ok"
