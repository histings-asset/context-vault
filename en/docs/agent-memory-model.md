# Agent Memory Model

This guide explains how an AI agent should reason when reading and writing ContextVault.

`AGENTS.md` is the short contract. This file is the deeper operating model.

Before changing context, use the six context engineering fundamentals:

1. Layer: decide whether the information is a rule, task intent, evidence, or durable memory.
2. Trim: include only what the current task needs.
3. Compress: summarize long conversations, logs, and tool results before storing them.
4. Order: keep routing and task-critical instructions easy to find.
5. Isolate: separate unrelated goals into separate notes or sessions.
6. Reset: summarize and start fresh when the conversation becomes noisy.

For the full framework, see `context-engineering-principles.md`.

## Reading Model

1. Read `AGENTS.md`.
2. Read `INDEX.md`.
3. Read `TODO.md`.
4. Open only the project, workflow, decision, person, or reference files relevant to the current task.
5. Do not read `logs/` by default.

## Writing Model

Before writing memory, classify the information:

| If it is... | Write to... |
| --- | --- |
| Project current state | `projects/<project>.md` or `projects/<project>/progress.md` |
| Project-specific decision | `projects/<project>/decisions.md` |
| Cross-project decision | `decisions/` |
| Preference or person context | `people/` |
| Reusable process | `workflows/` |
| Stable source or research | `references/` |
| Follow-up action | `TODO.md` or `projects/<project>/todos.md` |
| Unclear but potentially durable | `inbox/README.md` |

If the information is just task chatter, do not store it.

## Evidence Rule

Do not write guesses as facts.

Good evidence includes:

- Explicit user confirmation
- File content inspected by the agent
- Command, test, or build output
- Reliable source links

If evidence is missing, write an open question instead of a fact.

## Update Rules

- Prefer updating existing files.
- Current truth should replace stale truth.
- Historical detail belongs in `archive/` or `logs/`.
- Keep `TODO.md` limited to active cross-project actions.
- Keep project entrypoints short; link to subdocs for detail.
