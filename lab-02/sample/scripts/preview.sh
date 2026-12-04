#!/usr/bin/env bash
# Serves the docs site at http://127.0.0.1:8000 and rebuilds it when a page changes.
set -euo pipefail
cd "$(dirname "$0")/.."
exec mkdocs serve
