# ContextVault

A clean Markdown + Git memory vault for AI agents.

ContextVault gives Codex, Claude Code, and other AI agents a durable place to store project context, decisions, workflows, people notes, references, and follow-up actions without locking you into a database or a specific AI client.

It is intentionally simple:

- Markdown is the system of record.
- Git provides history and sync.
- `AGENTS.md` defines how agents should read and write memory.
- `INDEX.md` routes agents to the smallest relevant context.
- Local skills and commands make the vault easy to invoke from Codex and Claude Code.

## Why

AI agents are strong at local execution but weak at continuity. Chat history disappears, old decisions get forgotten, and the same project context is re-explained in every session.

ContextVault fixes that by separating:

- **Facts**: project state, people, decisions, workflows, references.
- **Tasks**: current work and follow-ups.
- **Logs**: historical trace, not default context.
- **Skills**: reusable agent behavior installed into Codex/Claude.

## Structure

```text
AGENTS.md                 Agent operating contract
INDEX.md                  Fast routing index for agents
inbox/README.md           Temporary memory candidates
TODO.md                   Cross-project action list
people/                   People, preferences, relationships
projects/                 Project indexes and subdocs
decisions/                Cross-project decisions and rationale
workflows/                Reusable workflows and checklists
logs/                     Daily/weekly trace
references/               Stable source notes and research
templates/                Copyable note templates
archive/                  Inactive but preserved context
bin/contextvault          Local helper command
bin/install-contextvault  Installer for commands and skills
codex/skills/             Codex skill source
claude/skills/            Claude skill source
claude/commands/          Claude Code slash command source
```

## Install

Clone the vault:

```bash
mkdir -p ~/Documents
git clone https://github.com/histings-asset/context-vault.git ~/Documents/context-vault
~/Documents/context-vault/bin/install-contextvault
```

Verify:

```bash
cvault status
cvault index
cvault search project
cvault codex
cvault claude
```

## Use With Agents

In Codex or Claude, say:

```text
Use ContextVault.
```

Or:

```text
Use my memory vault.
```

The agent should read `AGENTS.md`, then `INDEX.md`, then only task-relevant files.

## Principles

- Keep root files short and high-signal.
- Store current truth in projects, decisions, workflows, people, and TODO.
- Use logs for traceability, not as default context.
- Never store secrets, tokens, credentials, private keys, or sensitive personal data.
- Prefer updating existing notes over creating duplicates.
- Commit meaningful memory updates.

## License

MIT
