# Using ContextVault With Claude

This guide covers Claude Code and older Claude sessions that do not know ContextVault yet.

## First-Time Claude Code Setup

Install ContextVault:

```bash
~/Documents/context-vault/bin/install-contextvault
```

Verify:

```bash
myv doctor
myv lint
```

In Claude Code, say:

```text
Use ContextVault.
```

To save durable takeaways from the current conversation, say:

```text
/remember this conversation's project decisions and next actions
```

Claude should find the vault with `myv path`, read `AGENTS.md`, then `INDEX.md`, then only task-relevant notes.

## Starting A New Claude Session

Use this prompt at the start of project work:

```text
Use ContextVault for this project.

First read AGENTS.md, INDEX.md, and TODO.md. Then read only notes relevant to the current task. Before making changes, summarize what you found and what you will update. At the end, write back durable project state, decisions, follow-ups, and useful workflow changes, then commit meaningful vault changes.
```

If you want Chinese output:

```text
Use ContextVault for this project. Please read and write memory in Chinese unless an existing note is primarily English.
```

## Migrating An Older Claude Session

Older Claude sessions may not know `myv`, the installed skill, or the vault path. In that case, paste the vault path and the extraction prompt directly.

Get the vault path in a terminal:

```bash
myv path
```

Then paste this into the old Claude session:

```text
I have a ContextVault memory vault at:

/path/to/context-vault

Please extract durable memory from this session and write it into that vault.

Read:
1. AGENTS.md
2. INDEX.md
3. TODO.md
4. Only task-relevant files after that

Extract only:
- stable facts
- decisions and rationale
- user/team preferences
- project state
- follow-up actions
- reusable workflows
- useful source links

Do not store:
- secrets, tokens, API keys, passwords, private keys
- sensitive personal data
- casual chat
- unconfirmed guesses presented as facts
- temporary task chatter with no future value

Prefer updating existing project, decision, people, workflow, or reference notes. If no clear home exists, write a dated item to inbox/README.md.

Update TODO.md if there are durable follow-up actions.
Commit meaningful memory changes.
End by summarizing which files changed and why.
```

Replace `/path/to/context-vault` with the real path from `myv path`.

## If The Old Session Cannot Edit Files

Some Claude surfaces can summarize but cannot access your filesystem. Ask for a migration packet instead:

```text
Please extract a ContextVault migration packet from this session.

Return only durable memory, grouped as:
- Project facts
- Decisions
- Preferences
- Follow-ups
- Workflow improvements
- Useful links
- Suggested target files

Do not include secrets, credentials, sensitive personal data, casual chat, or guesses.
```

Then open a new Claude Code or Codex session and paste:

```text
Use ContextVault.

Please import this migration packet into the vault. Read AGENTS.md and INDEX.md first. Update existing notes where possible, use inbox/README.md only when no clear home exists, update TODO.md for durable follow-ups, and commit meaningful changes.

[paste migration packet here]
```

## Where Claude Should Write Things

Use this routing:

| Memory type | Target |
| --- | --- |
| Active project state | `projects/<project>.md` |
| Detailed project history | `projects/<project>/` |
| Cross-project decisions | `decisions/` |
| People preferences | `people/` |
| Reusable procedures | `workflows/` |
| Source notes and research | `references/` |
| Unsure where it belongs | `inbox/README.md` |
| Historical trace | `logs/` |

Use `inbox/README.md` sparingly. It is a triage area, not a permanent home.

## After Importing Memory

Run:

```bash
myv lint
myv doctor
git status --short
```

Expected result:

- `myv lint` has no major warnings.
- `myv doctor` finds the core files and warns only about intentional setup choices.
- Git has a small, readable commit for the memory update.

## Good Memory Update Habits

- Keep current truth short and easy to scan.
- Prefer decisions with rationale over raw transcript.
- Preserve links and dates when useful.
- Match the language of the user or existing note.
- Do not translate old memory just for consistency.
- Archive or summarize long history instead of loading it by default.
