---
name: context-vault
description: Use when the user says ContextVault, context-vault, myv, use my memory vault, use the memory vault, remember this, write this to memory, search memory, update memory, weekly memory review, or asks Claude to persist, retrieve, organize, or maintain durable project/personal/team context in a Markdown Git vault.
---

# context-vault

Use this skill when the user wants durable memory across sessions.

## Locate The Vault

Prefer:

```bash
myv path
```

Fallback:

```text
~/Documents/context-vault
```

## Flow

1. Read root `AGENTS.md`; read root `CLAUDE.md` if present, then choose a language tree: `en/` or `zh-CN/`.
2. Continue inside that language tree.
3. Read that tree's `AGENTS.md`, `CLAUDE.md` if present, `INDEX.md`, and `TODO.md`.
4. Read task-relevant files only.
5. Store only durable facts, decisions, preferences, follow-ups, project state, workflows, and useful source links.
6. Do not store secrets, credentials, sensitive personal data, unconfirmed guesses, or casual chatter.
7. Prefer updating existing files in the selected language tree; use that tree's inbox file only when no clear home exists (`en/inbox/README.md` or `zh-CN/收件箱/README.md`).
8. Commit meaningful memory changes. Push only when the user asks.

## Common Intents

- "remember this": write to the best location and update TODO if needed.
- "what did we decide about X": search and answer with source files.
- "weekly review": run the weekly review workflow.
- "use my memory vault for this project": read relevant project context first, then work, then update project state.
