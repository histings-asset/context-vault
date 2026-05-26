# ContextVault

[简体中文](../zh-CN/README.md)

A clean Markdown + Git memory vault for AI agents and context engineering.

ContextVault gives Codex, Claude Code, and other AI agents a durable place to store project context, decisions, workflows, people notes, references, and follow-up actions without locking you into a database or a specific AI client. Its operating model is built around six context engineering fundamentals: layer, trim, compress, order, isolate, and reset.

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

For the full operating model, see [Context Engineering Principles](docs/context-engineering-principles.md).

## Structure

```text
AGENTS.md                 Root compatibility entrypoint
INDEX.md                  Root language router
README.md                 Root project overview
en/                       Complete English vault tree
zh-CN/                    Complete Simplified Chinese vault tree
bin/contextvault          Local helper command
bin/contextvault.ps1      Windows PowerShell helper command
bin/install-contextvault  Installer for commands and skills
bin/install-contextvault.ps1  Windows PowerShell installer
agents/codex/skills/      Codex skill source
agents/claude/skills/     Claude skill source
agents/claude/commands/   Claude Code slash command source
test/                     Smoke tests
```

Inside each language tree:

```text
AGENTS.md                 Agent operating contract
INDEX.md                  Fast routing index for agents
TODO.md                   Cross-project action list
projects/                 Project indexes and subdocs
people/                   People, preferences, relationships
decisions/                Decisions and rationale
workflows/                Reusable workflows and checklists
references/               Stable source notes and research
templates/                Copyable note templates
inbox/                    Temporary memory candidates
logs/                     Daily/weekly trace
archive/                  Inactive but preserved context
docs/                     Operating model and usage guides
```

## Install

### Prerequisites

- Git
- macOS / Linux: Bash
- Windows: PowerShell 5+ or PowerShell 7+
- `rg` / ripgrep for faster search. `myv search` falls back to built-in platform search if `rg` is unavailable.

### Platform Support

ContextVault supports:

- macOS with Bash
- Linux with Bash
- Windows with PowerShell, including normal PowerShell terminals without WSL
- Windows with WSL or Git Bash through the Bash installer

### Important: choose where your private memory lives

This repository is a public template. A real memory vault may contain project state, team preferences, people notes, and follow-up actions. Do not push personal or company memory to a public repository unless you intentionally want it public.

Recommended options:

- Keep the vault local only.
- Fork or copy it into a private repository.
- Change `origin` before using `myv sync`.

Clone the template on macOS / Linux:

```bash
mkdir -p ~/Documents
git clone https://github.com/histings-asset/context-vault.git ~/Documents/context-vault
~/Documents/context-vault/bin/install-contextvault
```

Clone the template on Windows PowerShell:

```powershell
New-Item -ItemType Directory -Force "$HOME\Documents" | Out-Null
git clone https://github.com/histings-asset/context-vault.git "$HOME\Documents\context-vault"
& "$HOME\Documents\context-vault\bin\install-contextvault.ps1"
```

Verify:

```bash
myv status
myv index
myv search project
```

If you already have Codex or Claude skills/commands with the same names, preview first:

```bash
~/Documents/context-vault/bin/install-contextvault --dry-run
```

On Windows PowerShell:

```powershell
& "$HOME\Documents\context-vault\bin\install-contextvault.ps1" -DryRun
```

Use `--force` / `-Force` to overwrite existing files intentionally, or `--uninstall` / `-Uninstall` to remove files installed by this checkout.

## Use With Agents

In Codex or Claude, say:

```text
Use ContextVault.
```

Or:

```text
Use my memory vault.
```

In Claude Code, use `/remember` to save durable takeaways from the current conversation:

```text
/remember this conversation's project decisions and next actions
```

The agent should read `AGENTS.md`, then `INDEX.md`, then only task-relevant files.

For detailed Claude and legacy-session migration instructions, see [Using ContextVault With Claude](docs/claude-usage.md).

## 5 Minute Quickstart

1. Create your first project note:

   ```bash
   myv init my-project
   ```

2. Fill in purpose, location, current state, and next actions.
3. Ask your agent:

   ```text
   Use ContextVault for this project.
   ```

4. At the end of meaningful work, ask the agent to update durable memory and commit the vault changes.

## Useful Commands

```bash
myv                 # path, git status, and agent prompt
myv init [project]  # check structure and optionally create a project note
myv doctor          # check vault health and setup safety
myv lint            # check memory hygiene and note structure
myv list projects   # list typed notes by kind
myv path            # print vault path
myv status          # git status
myv index           # print routing index
myv search <query>  # search Markdown notes
myv sync            # pull then push, with safety checks
```

Use `--lang en` or `--lang zh-CN` to choose CLI output language:

```bash
myv doctor --lang zh-CN
CONTEXTVAULT_LANG=zh-CN myv lint
```

On Windows PowerShell the installed command is also `myv`; if the install directory is not in `PATH`, run:

```powershell
& "$HOME\.contextvault\bin\myv.cmd" status
```

## Development

Run the smoke test before changing scripts:

```bash
test/smoke.sh
```

If PowerShell is available, the smoke test also checks the Windows scripts.

## Principles

- Keep root files short and high-signal.
- Store current truth in projects, decisions, workflows, people, and TODO.
- Use logs for traceability, not as default context.
- Never store secrets, tokens, credentials, private keys, or sensitive personal data.
- Prefer updating existing notes over creating duplicates.
- Match the working language of the existing note or user request.
- Commit meaningful memory updates.

## License

MIT
