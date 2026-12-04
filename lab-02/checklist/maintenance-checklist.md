# Maintenance checklist for agent instructions

Run this on your own `AGENTS.md`, skills, and agent definitions. Each item comes from treating agent instructions as a doc set: they have an owner, they get reviewed, and their rules get tested.

## Once

- [ ] **Name an owner** for the instruction set, and one for each skill.
- [ ] **Map every rule to a grader.** List the rules in each file and mark how each is enforced: automatically, by convention, or not at all. Use the cheapest grader that can tell pass from fail: a script first, an LLM judge with a rubric when a script can't, and a person only when neither works. If you can't write a pass/fail check for a rule, rewrite the rule.
- [ ] **Keep each fact in one place.** When two files state the same rule, keep it in one and link to it from the other.

## For every skill

- [ ] **Its description says what it does and when to use it.** "Processes documents" can't be routed. "Use when turning support tickets into troubleshooting entries" can.
- [ ] **Its description says when not to use it,** for the work it's most likely to be mistaken for.
- [ ] **It passes a five-task trigger test:** three tasks that should load it, and two that shouldn't.
- [ ] **A duplicate check before it's added.** Search the existing skills for the same work first.

## For every agent definition

- [ ] **Its tools match its role.** A reviewer reads and reports; it doesn't get Write or Edit. When one agent hands work to another, the second gets a subset of the first one's tools.

## Every month

- [ ] **Move one rule up a rung:** from undocumented to written down, from written to monitored, or from monitored to enforced. Only an enforced rule catches a violation when nobody is watching.
- [ ] **Check every file, command, and endpoint the instructions name** still exists and isn't deprecated.

## On every model change

- [ ] **Rerun the trigger tests and evals.** A skill that teaches a technique can become redundant as models absorb it. Run the task with and without the skill; if the outputs match, consider removing it.
- [ ] **Track pass rate and tokens per version.** A drop in pass rate is a regression. A climb in tokens is bloat.

## On every change

- [ ] **Change instructions through review,** the same as a docs change, with a commit message that says why. Instruction files are team knowledge, not personal configuration.
