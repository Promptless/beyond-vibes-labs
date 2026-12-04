# Ferrylog docs

This repository holds the user documentation for Ferrylog, a hosted job scheduler with a REST API. The site builds from `docs/` with MkDocs, and `mkdocs.yml` sets the navigation.

## Commands

- Preview the site locally: `scripts/serve.sh`
- Lint the prose: `scripts/lint.sh`. CI runs it on every pull request, and a pull request can't merge until it passes.
- Regenerate the API reference from `openapi.yaml`: `scripts/gen-reference.sh`

## Writing rules

- Always produce high-quality, user-friendly documentation that follows best practices.
- Every page starts with one sentence that says what the reader can do after reading it.
- Never edit files in `docs/generated/`. They're regenerated from `openapi.yaml`, and hand edits are overwritten.
- Code samples that create a user call `createUser` (`POST /v1/users`).
- Every new page gets an entry in the `nav` section of `mkdocs.yml`.
- Changes to `docs/generated/` and `openapi.yaml` need approval from the API team, as set in `.github/CODEOWNERS`.

## Skills

Before you start a task, read the skill whose description matches it:

- `skills/release-notes/SKILL.md`
- `skills/changelog-entry/SKILL.md`
- `skills/process-docs/SKILL.md`
- `skills/code-samples/SKILL.md`
- `skills/tutorial/SKILL.md`
- `skills/api-reference/SKILL.md`
- `skills/screenshots/SKILL.md`
- `skills/glossary/SKILL.md`

## Agents

- `agents/reviewer.md` reviews a docs change and reports problems to the writer.
- `agents/editor.md` copyedits one page.

## Style guide

### Voice

- Write to the reader as "you." Refer to Ferrylog by name, not as "we" or "the system."
- Use present tense. Write "Ferrylog retries the job," not "Ferrylog will retry the job."
- Use active voice. Name who does the action.
- Keep sentences under 25 words where you can. Split a sentence that joins two ideas with "and."
- Don't use "simply," "just," "easy," or "obviously." What's easy for you may not be for the reader.
- Don't use Latin abbreviations. Write "for example," not "e.g.," and "that is," not "i.e."

### Headings

- Use sentence case for every heading: capitalize the first word and proper nouns only. Write "Schedule a recurring job," not "Schedule a Recurring Job."
- Start task headings with a verb in the imperative: "Cancel a job," not "Cancelling jobs."
- Don't skip heading levels. A page has one `#` heading, and `###` sits under a `##`.
- Don't end a heading with a period or a colon.

### Lists

- Use a numbered list for steps the reader does in order, and a bulleted list for everything else.
- Put one action in each step.
- Start every item in a list the same way: all with a verb, or all with a noun.
- End an item with a period when it's a full sentence. Leave the period off when it's a fragment.

### Procedures

- Before the steps, say what the reader needs: permissions, an API key, or a running job.
- After the steps, say how the reader can tell it worked.
- Put the place before the action: "In **Jobs**, click **New job**."

### Code and commands

- Put commands, file names, field names, and values in code format.
- Put every code sample in a fenced block with a language: `bash`, `python`, `javascript`, `json`, or `yaml`.
- Show the output when the reader needs it to confirm a step, in its own block labeled `text`.
- Don't put a `$` prompt in front of commands, so readers can copy them.

### UI text

- Put UI labels in bold, matching the label's capitalization in the dashboard.
- Write "click" for buttons and links, "select" for options in a list, and "enter" for text fields.

### Links

- Write link text that says where the link goes. Never write "click here" or "this page."
- Link to a page by its relative path within `docs/`.

### Terms

- Write "Ferrylog," never "FerryLog" or "ferrylog," except in code.
- Write "job," not "task," for a unit of scheduled work.
- Write "run" for one execution of a job.
- Write "API key," not "token" or "secret," for the credential in the `Authorization` header.
- Write "sign in," not "log in" or "login," for the action.

### Numbers and dates

- Spell out zero through nine, except in code, measurements, and versions.
- Write dates as "March 3, 2026," and times as "9:00 AM UTC."
- Write durations with a unit: "30 seconds," not "30."

### Notes and warnings

- Use a note for information the reader can skip. Use a warning only when skipping it loses data or money.
- Put at most one note or warning in a section.
- Don't put a procedure inside a note.

### Images

- Add a screenshot only when the reader needs it to find something.
- Write alt text that says what the reader should notice, not what the image is.

### Accessibility

- Don't refer to position or color alone: write "the **Delete** button," not "the red button on the right."
- Give every table a header row.
- Expand an acronym the first time it appears on a page.
