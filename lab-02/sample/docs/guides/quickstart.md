# Quickstart

Create a Ferrylog account and schedule a job that runs every hour.

You need curl, or Python 3.10 or later.

## Create an account

=== "curl"

    ```bash
    curl -X POST https://sandbox.ferrylog.example/v2/accounts \
      -H "Content-Type: application/json" \
      -d '{"email": "you@example.com"}'
    ```

=== "Python"

    ```python
    import ferrylog

    client = ferrylog.Client()
    account = client.accounts.create(email="you@example.com")
    print(account.id)
    ```

Ferrylog emails you an API key. Save it as `FERRYLOG_API_KEY`.

## Schedule a job

=== "curl"

    ```bash
    curl -X POST https://sandbox.ferrylog.example/v2/jobs \
      -H "Authorization: Bearer $FERRYLOG_API_KEY" \
      -H "Content-Type: application/json" \
      -d '{"name": "hourly-report", "schedule": "0 * * * *", "url": "https://example.com/report"}'
    ```

=== "Python"

    ```python
    import os
    import ferrylog

    client = ferrylog.Client(api_key=os.environ["FERRYLOG_API_KEY"])
    job = client.jobs.create(
      name="hourly-report",
      schedule="0 * * * *",
      url="https://example.com/report",
    )
    print(job.id)
    ```

To check that it worked, open **Jobs** in the dashboard. The job `hourly-report` shows **Next run** within the hour.
