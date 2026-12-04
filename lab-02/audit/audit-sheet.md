# Audit sheet

Copy this table into a document or a spreadsheet, and add a row for each rule. Step 5 of the [lab](../README.md#5-audit-the-instructions-15-minutes) walks through it.

## Rules and how they're enforced

Every rule in an instruction file is already a test. The question is whether anything runs it.

| File | Line | Rule | Enforced | Rot type, if any |
| --- | --- | --- | --- | --- |
| `AGENTS.md` | | | automatic / convention / none | |

- **Automatic:** something fails when the rule is broken: CI, a Git hook, branch protection, a linter. Name it.
- **Convention:** people or agents follow it when they read it and remember it.
- **None:** nothing and nobody checks it.

Don't forget each skill's `description` line. It's the rule that decides when the skill loads.

## Rot types

| Rot type | What it looks like |
| --- | --- |
| Stale reference | Names a file, command, endpoint, or operation that was renamed, removed, or deprecated. Nothing errors; the agent follows it. |
| Duplicate | Two instructions cover the same work, so which one loads is a coin toss. |
| Contradiction | Two instructions disagree, so the output depends on which one the agent read last. |
| No trigger guidance | A skill's description doesn't say what it does or when to use it, so it can't be routed. |
| No scope boundary | A skill's description doesn't say when *not* to use it, so it fires on work it wasn't written for. |
| Can't be checked | A rule nobody could mark pass or fail on a finished page. If you can't write the check, the rule isn't precise enough. |
| Written but not enforced | A rule that matters enough to break things, held up only by prose. |
| More access than the role needs | An agent definition declares tools its job doesn't need. Write access produces edits; read access produces comments. |
| Context bloat | Text loaded into every task that only some tasks need, or that's copied from a file it could link to. |

## Totals

| Rot type | How many you found |
| --- | --- |
| Stale reference | |
| Duplicate | |
| Contradiction | |
| No trigger guidance | |
| No scope boundary | |
| Can't be checked | |
| Written but not enforced | |
| More access than the role needs | |
| Context bloat | |
