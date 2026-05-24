Summarize durable context from the current conversation and write it to ContextVault.

Steps:

1. Run or reference `myv path` to find the vault.
2. Read root `AGENTS.md` and `CLAUDE.md` if present.
3. Choose a language tree: `en/` or `zh-CN/`.
4. Read that tree's `AGENTS.md`, `CLAUDE.md` if present, `INDEX.md`, and memory-update workflow (`en/workflows/memory-update.md` or `zh-CN/工作流/记忆更新.md`).
5. Extract only long-lived value from the current conversation:
   - stable facts
   - decisions and rationale
   - user or team preferences
   - project state
   - follow-up actions
   - reusable workflows
   - useful references and source links
6. Do not store secrets, credentials, sensitive personal data, unconfirmed guesses, or casual chatter.
7. Prefer updating existing notes over creating duplicates.
8. Update the selected tree's `TODO.md` when the conversation creates or completes follow-up work.
9. Commit meaningful memory changes.
10. Briefly report which files changed.

If the user supplied arguments, treat them as guidance for what to remember:

`$ARGUMENTS`
