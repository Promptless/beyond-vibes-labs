---
name: release-notes
description: Use when writing the release notes for a Ferrylog release from the pull requests merged since the last release.
---

# Release notes

Add the new release to the top of `docs/release-notes.md`.

1. Collect the pull requests merged since the previous release. Skip ones labeled `internal`.
2. Start the release with a heading in this form: `## Ferrylog 2.4 (March 3, 2026)`.
3. Group the changes under `### New`, `### Changed`, and `### Fixed`. Leave out a group that has no changes.
4. Write each change as one sentence in past tense that says what the reader can now do: "Added a `timezone` field to jobs, so a schedule can follow local time."
5. Link each change to the page that documents it.
6. If a change removes or renames anything in the API, put it first under `### Changed` and start the sentence with **Breaking:**.
