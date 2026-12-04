<!-- Generated from openapi.yaml by scripts/gen-reference.sh. Don't edit this file; edit openapi.yaml and rerun the script. -->

# API reference

Ferrylog API 2.4.0. Base URL: `https://api.ferrylog.example/v2`.

## Accounts

### `POST /v2/accounts`

Create an account.

Creates an account and sends the owner an email to recieve their first API key.

## Jobs

### `GET /v2/jobs`

List jobs.

### `POST /v2/jobs`

Create a job.

### `GET /v2/jobs/{jobId}`

Get a job.

### `DELETE /v2/jobs/{jobId}`

Cancel a job.

### `GET /v2/jobs/{jobId}/runs`

List a job's runs.

## Deprecated

### `POST /v1/users`

Create a user. Deprecated in 2.3; use `POST /v2/accounts` instead.
