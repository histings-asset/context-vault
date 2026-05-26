# Context Engineering Principles

ContextVault is not a chat transcript store. It is a Markdown system for keeping agent context small, useful, and recoverable.

Use these six fundamentals whenever you decide what an agent should read, write, compress, or ignore.

## 1. Layer

Different context has different jobs and lifetimes.

| Layer | Purpose | Lifetime |
| --- | --- | --- |
| System contract | Sets durable behavior and boundaries | Stable across the task |
| Tool definitions | Declares available actions | Stable while tools are available |
| User request | Captures the current intent | Current turn or task |
| Tool results | Provides temporary evidence | Keep only while useful |
| Vault memory | Stores durable facts, decisions, workflows, preferences, and follow-ups | Long-lived |

In ContextVault:

- `AGENTS.md` and `CLAUDE.md` hold durable behavior rules.
- `INDEX.md` routes the agent to the smallest useful context.
- `projects/`, `decisions/`, `people/`, `workflows/`, and `references/` hold current truth.
- `logs/` and `archive/` preserve history without making it default context.

Do not put durable operating rules into casual user prompts when they belong in `AGENTS.md` or `CLAUDE.md`.

## 2. Trim

Only include context the model needs for the current task.

Before opening a file, ask:

- Does the agent need this file to solve the current problem?
- Would the directory structure, README, public interface, or error line be enough?
- Can the agent defer reading the full file until it asks for it?

ContextVault supports trimming through `INDEX.md`: read the index first, then open only relevant files.

## 3. Compress

Long context should be made shorter before it becomes memory.

Useful compression patterns:

- Summary: turn a long conversation into durable decisions and next actions.
- Structure extraction: pull key error lines, command outputs, or changed files from a long log.
- Reference instead of copy: store a path or URL and fetch the full source later only if needed.

In ContextVault, `workflows/memory-update.md` is the main compression workflow. It converts temporary dialogue into durable memory.

## 4. Order

Important content should not be buried.

Use this ordering:

1. Put stable rules in `AGENTS.md` or `CLAUDE.md`.
2. Put routing context in `INDEX.md`.
3. Put the immediate task request at the end of the prompt, close to generation.

For long documents, use a sandwich pattern:

1. State the question.
2. Provide the document or excerpts.
3. Repeat the question and requested output.

This reduces lost-in-the-middle risk while costing almost nothing.

## 5. Isolate

One context should not carry too many goals.

Separate unrelated work:

- Debugging one feature and refactoring another should usually be separate sessions.
- Research, implementation, and cleanup can be separate sub-tasks.
- A sub-agent can do a focused task and return only a summary to the main thread.

ContextVault supports isolation by keeping project state, reusable workflows, decisions, people context, references, and logs in different homes.

## 6. Reset

Long conversations become expensive, slow, and noisy.

Resetting is not losing progress. Before resetting:

1. Summarize the current state.
2. Write durable facts, decisions, and follow-ups to the vault.
3. Start a fresh session from the summary and relevant vault files.

Think of this as `git commit` plus a clean branch for context.

## How The Pieces Fit

| Principle | ContextVault mechanism |
| --- | --- |
| Layer | Language trees, `AGENTS.md`, `INDEX.md`, typed note folders |
| Trim | Fast routing index and read-only-what-matters rule |
| Compress | Memory update workflow and project summaries |
| Order | Short root files, high-signal indexes, task prompts at the end |
| Isolate | Separate project, decision, workflow, person, reference, log, and archive areas |
| Reset | Logs, archive, summaries, and fresh-session handoff |

Good memory is not more context. Good memory is the right context, in the right layer, at the right time.
