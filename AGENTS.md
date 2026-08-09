# Agent work log

Maintain a persistent work log at:

logs/agent_log.md

Create the file and directory if they do not exist.

After every meaningful stage of work, append an entry to the log.

A stage includes:
- repository inspection;
- data inspection;
- architecture/design proposal;
- implementation of a coherent set of changes;
- execution of validation/tests;
- investigation of a failure;
- correction of a failure;
- completion of the task.

Each entry should use this format:

## YYYY-MM-DD HH:MM — <stage>

### Objective
What you were trying to accomplish.

### Observations
Important things discovered about the repository, data, architecture,
or previous implementation.

### Decision
What you decided to do and why.

### Actions
Files changed, commands executed, or other actions taken.

### Result
What happened, including relevant command/test results.

### Next
What should happen next.

Do not dump full command output into the log unless it is necessary
to diagnose a problem.

Instead, summarise output and preserve important errors, warnings,
test counts, and other evidence.

The log is part of the project history and should allow another engineer
to understand how the implementation evolved without reading the entire
Codex conversation.

Update the log BEFORE proceeding to the next major stage.