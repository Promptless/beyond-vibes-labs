---
name: api-reference
description: Use when a change to openapi.yaml needs the API reference updated. Not for guides or tutorials that call the API; use code-samples for those.
---

# API reference

The API reference in `docs/generated/` is built from `openapi.yaml`.

1. Make the change in `openapi.yaml`: the summary, the description, the parameters, or the examples.
2. Run `scripts/gen-reference.sh` to rebuild `docs/generated/api-reference.md`.
3. Check the rebuilt page for the change.
4. If an operation is deprecated, set `deprecated: true` and name its replacement in the summary.
