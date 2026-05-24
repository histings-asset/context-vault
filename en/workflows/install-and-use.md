# Install And Use

## Install

For a real memory vault, prefer a private repository or local-only checkout. This public repository is a template.

macOS / Linux:

```bash
mkdir -p ~/Documents
git clone https://github.com/histings-asset/context-vault.git ~/Documents/context-vault
~/Documents/context-vault/bin/install-contextvault
```

Windows PowerShell:

```powershell
New-Item -ItemType Directory -Force "$HOME\Documents" | Out-Null
git clone https://github.com/histings-asset/context-vault.git "$HOME\Documents\context-vault"
& "$HOME\Documents\context-vault\bin\install-contextvault.ps1"
```

Preview install actions without changing files:

```bash
~/Documents/context-vault/bin/install-contextvault --dry-run
```

Windows PowerShell:

```powershell
& "$HOME\Documents\context-vault\bin\install-contextvault.ps1" -DryRun
```

Overwrite existing ContextVault command/skill files only when intentional:

```bash
~/Documents/context-vault/bin/install-contextvault --force
```

Remove files installed by the current checkout:

```bash
~/Documents/context-vault/bin/install-contextvault --uninstall
```

## Commands

```bash
myv path
myv init my-project
myv doctor
myv lint
myv list projects
myv status
myv index
myv search project
myv sync
```

`contextvault` is the long command; `myv` is the short alias.

Use `--lang en` or `--lang zh-CN` to choose output language.

## Agent Trigger

Say:

```text
Use ContextVault.
```

or:

```text
Use my memory vault.
```

The agent should read `AGENTS.md`, then `INDEX.md`, then task-relevant notes.

For the full reading and writing model, see `../docs/agent-memory-model.md`.
