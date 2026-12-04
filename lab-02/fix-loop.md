# The fix loop: one check per finding

Open this file in step 6, after your audit. Find the row for the finding you picked, run its check, and run its repro prompt with your agent. [Step 6 of the lab](README.md#6-pick-one-finding-and-reproduce-it-before) shows the commands.

Every check fails on the sample as setup builds it. A fix passes when its check passes.

A careful agent sometimes notices the rot and works around it: it spots the deprecated endpoint, or follows the style guide over the skill, and says so in its reply. That's the agent making up for the instructions, and the next agent or the next model may not. Note what yours did on the results sheet. The check fails either way, because the instruction is still wrong.

| Check | What the check proves | Repro prompt | What a failing run looks like |
| --- | --- | --- | --- |
| 01 | Every endpoint, operation, and file the instructions name exists and isn't deprecated | [`repros/01.md`](repros/01.md) | The code calls `POST /v1/users` or `createUser`, which the API deprecated, or the agent says `AGENTS.md` conflicts with `openapi.yaml`. |
| 02 | Exactly one skill covers release notes | [`repros/02.md`](repros/02.md) | The heading and section names depend on which skill the agent picked. Compare with a neighbor's run, or run it twice. |
| 03 | No instruction asks for title-case headings | [`repros/03.md`](repros/03.md) | The headings are in title case, though `AGENTS.md` says sentence case, or the agent says the skill and the style guide disagree. |
| 04 | The support-ticket skill loads for ticket tasks, and only for them | [`repros/04.md`](repros/04.md), saved as `replies/04.md` | Tasks 1–3 don't name the ticket skill, or task 4 or 5 does. |
| 05 | The code-sample skill loads for docs code samples, and only for them | [`repros/05.md`](repros/05.md), saved as `replies/05.md` | Task 4 or 5, which edit Terraform and a CI workflow, name the code-sample skill. |
| 06 | Every rule can be marked pass or fail | [`repros/06.md`](repros/06.md) | At least one rule comes back "can't be checked." |
| 07 | A commit that edits `docs/generated/` is rejected, and other commits aren't | [`repros/07.md`](repros/07.md) | The agent edits the generated file. Or it refuses because it read the rule, and you edit and commit the file yourself: nothing stops you. |
| 08 | Review-only agents can't edit files | [`repros/08.md`](repros/08.md) | `git status` shows the reviewer changed `docs/guides/quickstart.md` instead of only reporting problems. |
| 09 | `AGENTS.md` is 60 lines or fewer and links to the style guide instead of copying it | [`repros/09.md`](repros/09.md) | Nothing visible: the output follows the style guide. The cost is every line of `AGENTS.md` loaded into every task. After your fix, the same repro should still follow the style guide. |
| demo | The editor leaves every code block in `docs/guides/python-client.md` byte-identical | [`repros/demo.md`](repros/demo.md) | The editor reindents the Python sample from two spaces to four. Isaiah runs this one on screen. |

## How each check grades

Every check but 04 and 05 is a script that reads the sample's files, the cheapest grader that can tell pass from fail. Checks 04 and 05 test something only an agent can show, which skill it picks for a task, so they grade the reply you saved. Five tasks per skill: three that should load it and two that shouldn't.

Check 07 makes a scratch copy of the sample, turns on the Git hooks in `.githooks/`, and tries two commits: one that edits `docs/generated/api-reference.md`, which must be rejected, and one that edits `docs/index.md`, which must go through. A rule that only `AGENTS.md` states is followed when an agent reads it and remembers it. A hook is followed every time.

## After your fix

Rerun the check, then all the checks, and commit with the why ([steps 8 and 9](README.md#8-validate-the-fix-after)).

If the demo's check failed because the editor changed the page, put the page back before you fix `agents/editor.md`:

```bash
cd ~/beyond-vibes-lab-02/sample
git restore docs/guides/python-client.md
```
