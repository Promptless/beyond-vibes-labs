# Lab #02: Agent instructions rot. Let's fix them.

**Wed Dec 9, 2026, 9:00–10:15 AM PT, online.**

`AGENTS.md` files, skills, and agent definitions are documents. They make claims, and they drift like any doc set nobody owns. In this lab you audit a sample set of agent instructions for rot, then take one problem through the loop writers already know: reproduce it, fix the instruction, prove the fix with a check, and ship it with a record of why. You leave with:

- your audit of the sample instruction set, next to what the room found
- one instruction you fixed, with a check that fails before your fix and passes after it
- a [maintenance checklist](checklist/maintenance-checklist.md) for your own instruction files
- this repository, so you can run the same audit on your own repository

## What this is, and what it isn't

The sample is the docs repository for Ferrylog, a made-up job scheduler with a REST API. Its instruction set is what a docs team ends up with after a year of adding to it:

- `AGENTS.md`, the project instructions, which `CLAUDE.md` imports for Claude Code
- eight skills in `skills/`, which `AGENTS.md` lists
- two agent definitions in `agents/`: a reviewer and an editor

The problems in it were planted on purpose, and each one comes from Manny Silva's LavaCon 2026 talk "From 2 AM Failure to 8 AM Fix" or his book *Docs as Tests and AI*. Some instructions in the set are fine. Part of the audit is telling them apart.

The skills are plain Markdown files that `AGENTS.md` points to, not skills installed into your agent, so every agent reads them the same way. Nothing in the lab needs Promptless.

## Follow along in a browser

If you can't install or run anything, for example on a locked-down work laptop, you can still do the audit in your browser:

1. Open the [sample instruction set](https://github.com/Promptless/beyond-vibes-labs/tree/main/lab-02/sample): [`AGENTS.md`](https://github.com/Promptless/beyond-vibes-labs/blob/main/lab-02/sample/AGENTS.md), the [skills](https://github.com/Promptless/beyond-vibes-labs/tree/main/lab-02/sample/skills), and the [agent definitions](https://github.com/Promptless/beyond-vibes-labs/tree/main/lab-02/sample/agents).
2. Fill in the [audit sheet](https://github.com/Promptless/beyond-vibes-labs/blob/main/lab-02/audit/audit-sheet.md).
3. Watch Isaiah run the fix loop on screen, and post your findings to the results sheet.

## The folders you'll use

The lab uses two folders in your home folder (`~`). On Windows, your home folder is `C:\Users\<your name>`.

| Folder | What it holds |
| --- | --- |
| `~/beyond-vibes-labs` | Your copy of this repository: these instructions, the scripts, the prompts, and the checks. You run the scripts from here. |
| `~/beyond-vibes-lab-02/sample` | The Ferrylog docs repository that setup builds. Your agent works here, and you commit your fix here. |
| `~/beyond-vibes-lab-02/replies` | Where you save your agent's replies to the trigger tests. |

The sample sits outside your copy of this repository so your agent can't read the checks while it works.

Each command block below starts with `cd` to the folder it needs, so you can run every block as written, top to bottom, wherever your terminal was before.

## Steps

Do steps 1–4 before the lab; they take about 10 minutes. In the lab, Isaiah works each of steps 5–9 on screen first, then you do it yourself.

On Windows, run every command in **Git Bash**, which comes with Git for Windows. To use PowerShell instead, see [Windows PowerShell](#windows-powershell).

### 1. Check what you need

- **Git.** In a terminal, `git --version` prints a version number.
- **The agent you use day to day**, installed and signed in: Claude Code, Codex, Copilot, Cursor, OpenCode, or another.

### 2. Copy this repository to your computer

```bash
cd ~
git clone https://github.com/Promptless/beyond-vibes-labs.git
```

You'll see `Cloning into 'beyond-vibes-labs'...`, and the folder `~/beyond-vibes-labs` appears.

If you already have it from Lab 01, get the latest version instead:

```bash
cd ~/beyond-vibes-labs
git pull
```

### 3. Build the workspace

```bash
cd ~/beyond-vibes-labs
lab-02/setup.sh
```

Setup takes a few seconds and doesn't need a network connection. You'll see `Setting up the sample ...` and `done`, then the folder it built.

If the sample already exists, setup asks whether to replace it. Type `y` and press Enter to start fresh, or just press Enter to keep it.

### 4. Check that your agent reads `AGENTS.md`

Start your agent in `~/beyond-vibes-lab-02/sample` (the [agent notes](#agent-notes) show how) and ask:

> Which command previews the docs site?

If the answer mentions `scripts/serve.sh`, your agent read `AGENTS.md`, and you're ready. If it only finds `scripts/preview.sh` by searching the folder, or doesn't know, your agent didn't load `AGENTS.md`. Tell it "Read AGENTS.md first" at the start of every prompt in the lab, and say so on the results sheet.

Close the session when you're done.

### 5. Audit the instructions (15 minutes)

Open the [audit sheet](audit/audit-sheet.md) and work through the sample's instruction files:

- `~/beyond-vibes-lab-02/sample/AGENTS.md`
- every `~/beyond-vibes-lab-02/sample/skills/*/SKILL.md`
- `~/beyond-vibes-lab-02/sample/agents/reviewer.md` and `~/beyond-vibes-lab-02/sample/agents/editor.md`

For each rule, mark how it's enforced: **automatically** (something fails when the rule is broken), **by convention** (people or agents follow it when they remember), or **not at all**. Then tag the rot you find with the file, the line, and the type. The sheet lists the types.

You can read the files yourself, or have your agent draft the list with [`audit/audit-prompt.md`](audit/audit-prompt.md) and then check every line it gives you. Either way, the audit is yours: an agent that reads a stale instruction tends to believe it.

Don't open `lab-02/checks/`, `lab-02/repros/`, or `lab-02/fix-loop.md` yet. They give the audit away.

### 6. Pick one finding and reproduce it (before)

Pick one finding from your audit. Open [`fix-loop.md`](fix-loop.md) and find the check that matches it. The table there names its repro prompt and what a failing run looks like.

Run the check first. It should fail:

```bash
cd ~/beyond-vibes-labs
lab-02/checks/check.sh 04
```

Replace `04` with your finding's check number. You'll see `FAIL`, the check's name, and a line for each problem it found. A fix passes when this check passes, and nothing else counts.

Then run the repro prompt, so you see what the rot does to your agent's output. Set `ID` to your check number. **Claude Code:**

```bash
cd ~/beyond-vibes-lab-02/sample
ID=04
claude -p "$(cat ~/beyond-vibes-labs/lab-02/repros/$ID.md)" \
  --permission-mode acceptEdits | tee ~/beyond-vibes-lab-02/replies/$ID.md
```

**Codex:**

```bash
cd ~/beyond-vibes-lab-02/sample
ID=04
codex exec --sandbox workspace-write \
  -o ~/beyond-vibes-lab-02/replies/$ID.md "$(cat ~/beyond-vibes-labs/lab-02/repros/$ID.md)"
```

**Any other agent:** start a **new** session in `~/beyond-vibes-lab-02/sample`, paste the prompt from `~/beyond-vibes-labs/lab-02/repros/<ID>.md`, and save the agent's final message as `~/beyond-vibes-lab-02/replies/<ID>.md` in any text editor.

Checks 04 and 05 grade that saved reply, so run the check again after the repro:

```bash
cd ~/beyond-vibes-labs
lab-02/checks/check.sh 04
```

If the repro edited a file in the sample, undo it before you fix anything:

```bash
cd ~/beyond-vibes-lab-02/sample
git status
git restore .
```

### 7. Fix the instruction (10 minutes)

Edit the instruction file in `~/beyond-vibes-lab-02/sample` so the problem is gone. Edit it yourself or ask your agent to; either way, read the diff before you go on:

```bash
cd ~/beyond-vibes-lab-02/sample
git diff
```

Fix the instruction, not the check. If a fix needs a new file, such as a script that enforces a rule, add it to the sample.

### 8. Validate the fix (after)

Rerun the repro for checks 04 and 05, then rerun the check:

```bash
cd ~/beyond-vibes-labs
lab-02/checks/check.sh 04
```

You're done when it prints `PASS`. Run all the checks to see that your fix didn't break another one that was passing. The rest still fail; that's the rot you haven't fixed:

```bash
cd ~/beyond-vibes-labs
lab-02/checks/check.sh
```

### 9. Ship it with the why

Commit the fix in the sample, with a message that says what was wrong and how you know it's fixed. The next person to change this instruction reads that message:

```bash
cd ~/beyond-vibes-lab-02/sample
git add -A
git commit
```

For example:

```text
Give the support-ticket skill a description an agent can route on

"Processes documents." matched the PDF conversion task and none of the
ticket tasks. The description now says what the skill does and what it's
not for. Check 04 passes: three ticket tasks load the skill, and the PDF
and newsletter tasks don't.
```

### 10. Post your results and compare (8 minutes)

Post your findings by type, the check you fixed, and its before and after results to the room's results sheet, which is linked in the session chat. Add your tool and model. Then Isaiah walks through what the room found and what was planted.

### Stretch

Done early? Fix a second finding, or run the [audit prompt](audit/audit-prompt.md) on your own repository and bring one finding to the clinic.

## Agent notes

The sample's instructions reach each agent through `AGENTS.md`, and through `CLAUDE.md`, which imports it, for Claude Code. Step 4 confirms that your agent loads it.

Your user-level instructions and skills load as usual. They can change which skill your agent picks in checks 04 and 05; if they do, say so on the results sheet.

- **Claude Code:** run `claude` in `~/beyond-vibes-lab-02/sample`. In step 6, `-p` runs the prompt once and prints the reply, and `--permission-mode acceptEdits` lets it edit the sample without asking. ([CLI reference](https://code.claude.com/docs/en/cli-reference))
- **Codex CLI:** run `codex` in `~/beyond-vibes-lab-02/sample`. In step 6, `codex exec` runs the prompt once, `-o` saves the final reply to a file, and the `workspace-write` sandbox limits edits to the sample. ([sandboxing](https://learn.chatgpt.com/docs/sandboxing))
- **GitHub Copilot CLI:** run `copilot` in `~/beyond-vibes-lab-02/sample`.
- **Cursor:** open `~/beyond-vibes-lab-02/sample` as the folder and start a new Agent chat, or run `agent --workspace ~/beyond-vibes-lab-02/sample`.
- **OpenCode:** run `opencode ~/beyond-vibes-lab-02/sample`.
- **Any other agent:** start it in `~/beyond-vibes-lab-02/sample`.

## Windows PowerShell

The scripts also run from PowerShell. They need Git for Windows, which they use behind the scenes.

Build the workspace (step 3):

```powershell
cd ~\beyond-vibes-labs
powershell -ExecutionPolicy Bypass -File .\lab-02\setup.ps1
```

Run a check (steps 6 and 8):

```powershell
cd ~\beyond-vibes-labs
powershell -ExecutionPolicy Bypass -File .\lab-02\checks\check.ps1 04
```

Rebuild a clean sample, discarding your fixes:

```powershell
cd ~\beyond-vibes-labs
powershell -ExecutionPolicy Bypass -File .\lab-02\setup.ps1 --force
```

The Claude Code and Codex commands in step 6 are written for Git Bash. In PowerShell, start your agent interactively in `~\beyond-vibes-lab-02\sample`, paste the prompt from `~\beyond-vibes-labs\lab-02\repros\<ID>.md`, and save its reply as `~\beyond-vibes-lab-02\replies\<ID>.md`.

## Credits

- The kinds of rot, the checks, and the maintenance checklist come from Manny Silva's LavaCon 2026 talk "From 2 AM Failure to 8 AM Fix: Self-Healing Docs, Agent Instructions Included" and his book *Docs as Tests and AI*, chapters 10, 11, 12, and 14.
- Ferrylog, its docs, and its API are made up for this lab.
- [LICENSE-CONTENT.md](../LICENSE-CONTENT.md) lists which license applies to each file.
