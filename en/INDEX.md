# ContextVault Index

This is the fast routing file for agents. Read this after `AGENTS.md`, then open only the files relevant to the task.

## Common Entrypoints

- Active tasks: `TODO.md`
- Temporary candidates: `inbox/README.md`
- People and preferences: `people/README.md`
- Projects: `projects/README.md`
- Decisions: `decisions/README.md`
- Workflows: `workflows/README.md`
- References: `references/README.md`
- Templates: `templates/`
- Context engineering principles: `docs/context-engineering-principles.md`
- Claude usage and legacy-session migration: `docs/claude-usage.md`
- Agent memory model: `docs/agent-memory-model.md`

## Routing

| Task | Read First |
| --- | --- |
| Start or continue a project | `projects/README.md`, then the project file |
| Remember something from a conversation | `workflows/memory-update.md` |
| Understand why the vault is structured this way | `docs/context-engineering-principles.md` |
| Import or summarize an old Claude session | `docs/claude-usage.md`, then `workflows/memory-update.md` |
| Weekly cleanup | `workflows/weekly-review.md` |
| Create or reorganize project memory | `workflows/project-structure.md` |
| Understand a past decision | `decisions/README.md` |
| Find uncategorized notes | `inbox/README.md` |

## Reading Rules

- Do not read the whole vault by default.
- Project indexes should be short; details belong in project subfolders from the beginning, not only after the index grows too large.
- Logs are for traceability, not current truth.
- Current truth should live in projects, decisions, workflows, people, references, and TODO.
