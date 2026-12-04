#!/usr/bin/env bash
# Rebuilds docs/generated/api-reference.md from openapi.yaml with ferrylog-docgen.
set -euo pipefail
cd "$(dirname "$0")/.."
ferrylog-docgen markdown openapi.yaml > docs/generated/api-reference.md
