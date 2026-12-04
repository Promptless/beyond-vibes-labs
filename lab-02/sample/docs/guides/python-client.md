# Python client

Schedule, list, and cancel Ferrylog jobs from Python with the `ferrylog` client.

## Install the client

```bash
pip install "ferrylog>=2,<3"
```

## Cancel a job that keeps failing

This script cancels a job after three failed runs in a row.

```python
import os
import ferrylog

client = ferrylog.Client(api_key=os.environ["FERRYLOG_API_KEY"])

def cancel_if_failing(job_id, limit=3):
  runs = client.jobs.runs(job_id, limit=limit)
  if len(runs) == limit and all(run.status == "failed" for run in runs):
    client.jobs.cancel(job_id)
    return True
  return False

for job in client.jobs.list():
  if cancel_if_failing(job.id):
    print(f"cancelled {job.name}")
```

The script prints the name of each job it cancels:

```text
cancelled hourly-report
```

## List a job's runs

```python
for run in client.jobs.runs("job_123"):
  print(run.started_at, run.status)
```

Each line shows when a run started and how it ended.

```text
2026-03-03T09:00:00Z succeeded
2026-03-03T10:00:00Z failed
```
