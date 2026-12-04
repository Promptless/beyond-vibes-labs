---
name: process-docs
description: Processes documents.
---

# Process docs

Turns customer support tickets into entries on `docs/troubleshooting/index.md`.

1. Read every ticket you're given. Group tickets that describe the same symptom.
2. Leave out customer names, account IDs, and anything a customer pasted that isn't an error message.
3. Skip a symptom that only one customer reported, unless it loses data.
4. Write one entry per symptom, in this form:
   - A `###` heading that quotes the error message or describes the symptom in the reader's words.
   - **Cause:** one or two sentences.
   - **Fix:** numbered steps.
5. Put the entry in the section for the part of Ferrylog it affects: jobs, schedules, webhooks, or API keys.
6. If the fix needs a product change rather than a reader action, don't write an entry. List the ticket in your reply instead.
