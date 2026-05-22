# Install And Use

## Install

```bash
mkdir -p ~/Documents
git clone https://github.com/histings-asset/context-vault.git ~/Documents/context-vault
~/Documents/context-vault/bin/install-contextvault
```

## Commands

```bash
cvault path
cvault status
cvault index
cvault search project
cvault new
cvault sync
cvault codex
cvault claude
```

`contextvault` is the long command; `cvault` is the short alias.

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
