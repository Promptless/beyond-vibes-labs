---
name: code-samples
description: Use when writing or editing any code in the repository.
---

# Code samples

How to write the code samples on Ferrylog docs pages.

- Show each request three ways, in this order: curl, Python, JavaScript. Use the tab syntax in `docs/guides/quickstart.md`.
- Read the API key from the environment as `$FERRYLOG_API_KEY` in curl and `os.environ["FERRYLOG_API_KEY"]` in Python. Never put a literal key in a sample.
- Point samples at the sandbox, `https://sandbox.ferrylog.example/v2`, so readers can run them without touching production.
- Python samples use the `ferrylog` client, version 2. JavaScript samples use `@ferrylog/client`, version 2.
- Every sample runs as written. Include the imports, and show the output in a separate `text` block.
- Keep a sample to one request. If a task takes several requests, show them in separate steps.
