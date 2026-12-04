# Troubleshooting

Fix the problems Ferrylog users report most often.

## Jobs

### A job stays in "queued" and never runs

**Cause:** the job's schedule is in the past, or the account has hit its limit of running jobs.

**Fix:**

1. In **Jobs**, open the job and check **Next run**.
2. If **Next run** is empty, edit the schedule.
3. If it isn't, open **Usage** and check **Running jobs** against your plan's limit.

## Webhooks

## API keys

### `401 Unauthorized` on every request

**Cause:** the request has no API key, or the key was revoked.

**Fix:**

1. Check that the request sends `Authorization: Bearer $FERRYLOG_API_KEY`.
2. In **Settings**, open **API keys** and confirm the key is active.
