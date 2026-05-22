---
name: context-vault
description: Use when the user says ContextVault, context-vault, cvault, use my memory vault, use the memory vault, remember this, write this to memory, search memory, update memory, weekly memory review, or asks to persist, retrieve, organize, or maintain durable project/personal/team context in a Markdown Git vault.
metadata:
  short-description: Use a Markdown Git memory vault
---

# context-vault

Use this skill when the user wants durable memory across sessions.

## Locate The Vault

Prefer:

```bash
cvault path
```

Fallback:

```text
~/Documents/context-vault
```

## Flow

1. Read `AGENTS.md`.
2. Read `INDEX.md`.
3. Read `TODO.md` and task-relevant files only.
4. Store only durable facts, decisions, preferences, follow-ups, project state, workflows, and useful source links.
5. Do not store secrets, credentials, sensitive personal data, unconfirmed guesses, or casual chatter.
6. Prefer updating existing files; use `inbox/README.md` only when no clear home exists.
7. Commit meaningful memory changes. Push only when the user asks.

## Common Intents

- "remember this": write to the best location and update TODO if needed.
- "what did we decide about X": search and answer with source files.
- "weekly review": run the weekly review workflow.
- "use my memory vault for this project": read relevant project context first, then work, then update project state.
