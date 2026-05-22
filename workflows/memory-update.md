# Memory Update Workflow

Use this after a valuable conversation, project update, meeting, or research task.

For Claude-specific legacy session migration, see `../docs/claude-usage.md`.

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
- [ ] Update existing project, people, workflow, decision, or reference notes.
- [ ] Clear relevant inbox items.
- [ ] Update `TODO.md`.
- [ ] Commit meaningful changes.
