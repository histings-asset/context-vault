# ContextVault Agent Contract

This directory is a durable memory vault for AI agents. Treat it as long-term working memory, not a chat transcript.

## Read Order

1. Read `AGENTS.md`.
2. Read `INDEX.md`.
3. Read `TODO.md` for active cross-project priorities.
4. Read only files relevant to the current task.
5. Read `logs/` only when historical trace is needed.

## What To Store

Store long-lived context:

- Stable facts
- Decisions and rationale
- User or team preferences
- Project state
- Follow-up actions
- Reusable workflows
- Useful references and source links

Do not store:

- Secrets, tokens, API keys, passwords, private keys
- Sensitive personal data
- Casual chat
- Unconfirmed guesses presented as facts
- Temporary task chatter with no future value

## Write Rules

- Prefer updating existing notes over creating duplicates.
- Keep notes concise, dated, and easy to scan.
- Match the user's working language when writing new memory. If a note already has a primary language, keep using that language.
- Put project-specific details under `projects/`.
- Put reusable procedures under `workflows/`.
- Put cross-project decisions under `decisions/`.
- Put people and preference context under `people/`.
- Put uncertain or uncategorized candidates under `inbox/`.
- Put historical trace under `logs/`.
- Use relative links when useful.

## Task End Checklist

At the end of a meaningful task:

1. Update the most relevant memory files.
2. Move useful inbox items to proper homes when possible.
3. Update `TODO.md`.
4. Commit meaningful memory changes.
5. Briefly report what changed in the vault.

## Git

- Keep commits small and clear.
- Do not rewrite history unless explicitly asked.
- Never revert user changes without permission.
