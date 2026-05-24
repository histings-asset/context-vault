# Memory Update Workflow

Use this after a valuable conversation, project update, meeting, or research task.

For Claude-specific legacy session migration, see `../docs/claude-usage.md`.

## Classification

Before writing, classify the durable information:

| If it is... | Write to... |
| --- | --- |
| Project current state | `projects/<project>.md` or `projects/<project>/progress.md` |
| Project-specific decision | `projects/<project>/decisions.md` |
| Cross-project decision | `decisions/` |
| Person or preference context | `people/` |
| Reusable workflow | `workflows/` |
| Stable source or research | `references/` |
| Follow-up action | `TODO.md` or `projects/<project>/todos.md` |
| Unclear but potentially durable | `inbox/README.md` |

If none apply, do not write it.

## Evidence

Do not write unverified guesses as facts. Good evidence includes explicit user confirmation, inspected file content, command or test output, and reliable source links.

Prompt:

```text
Use ContextVault.

Extract only durable memory from this conversation:
- facts
- decisions
- preferences
- follow-ups
- project state
- workflow improvements
- useful source links

Do not store secrets, credentials, sensitive personal data, unconfirmed guesses, or casual chatter.

Prefer updating existing files. If no clear home exists, write to inbox/README.md. End by summarizing what changed.
```

Checklist:

- [ ] Read `AGENTS.md` and `INDEX.md`.
- [ ] Identify durable facts and decisions.
- [ ] Verify the source before writing facts.
- [ ] Update existing project, people, workflow, decision, or reference notes.
- [ ] Clear relevant inbox items.
- [ ] Update `TODO.md`.
- [ ] Commit meaningful changes.
