#!/usr/bin/env bash
set -euo pipefail

repo="$(cd -P "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

export HOME="$tmp/home"
export CONTEXTVAULT_DIR="$repo"
export CONTEXTVAULT_BIN_DIR="$tmp/bin"
export CODEX_HOME="$tmp/codex"
export CLAUDE_HOME="$tmp/claude"
export PATH="$CONTEXTVAULT_BIN_DIR:$PATH"

mkdir -p "$HOME" "$CONTEXTVAULT_BIN_DIR"

bash -n "$repo/bin/contextvault" "$repo/bin/myv" "$repo/bin/install-contextvault"

[[ -f "$repo/bin/contextvault.ps1" ]]
[[ -f "$repo/bin/myv.ps1" ]]
[[ -f "$repo/bin/install-contextvault.ps1" ]]
[[ -f "$repo/bin/contextvault.cmd" ]]
[[ -f "$repo/bin/myv.cmd" ]]

"$repo/bin/install-contextvault" --dry-run >/dev/null
"$repo/bin/install-contextvault" >/dev/null

[[ -L "$CONTEXTVAULT_BIN_DIR/myv" ]]
[[ -L "$CONTEXTVAULT_BIN_DIR/contextvault" ]]
[[ -f "$CODEX_HOME/skills/context-vault/SKILL.md" ]]
[[ -f "$CLAUDE_HOME/skills/context-vault/SKILL.md" ]]
[[ -f "$CLAUDE_HOME/commands/myv.md" ]]

myv path | grep -Fx "$repo" >/dev/null
myv status >/dev/null
myv index | grep -F "ContextVault Index" >/dev/null
myv search ContextVault >/dev/null
myv new >/dev/null
myv log >/dev/null
myv repo >/dev/null
myv doctor --lang en | grep -F "ContextVault doctor" >/dev/null
CONTEXTVAULT_LANG=zh-CN myv lint | grep -F "ContextVault 规范检查" >/dev/null
myv codex | grep -F "Use $repo as my ContextVault memory vault" >/dev/null
myv claude | grep -F "CLAUDE.md" >/dev/null

sync_out="$tmp/sync.out"
if myv sync >"$sync_out" 2>&1; then
  echo "Expected myv sync to refuse an unsafe sync" >&2
  exit 1
fi
grep -E "Refusing to (sync with uncommitted changes|push to the public template remote)" "$sync_out" >/dev/null

"$repo/bin/install-contextvault" --uninstall >/dev/null
[[ ! -e "$CONTEXTVAULT_BIN_DIR/myv" ]]
[[ ! -e "$CONTEXTVAULT_BIN_DIR/contextvault" ]]

init_repo="$tmp/init-vault"
mkdir -p "$init_repo"
rsync -a --exclude='.git' "$repo/" "$init_repo/"
CONTEXTVAULT_DIR="$init_repo" "$repo/bin/contextvault" init "Smoke Project" --lang en >/dev/null
[[ -f "$init_repo/projects/smoke-project.md" ]]
grep -F "# Smoke Project" "$init_repo/projects/smoke-project.md" >/dev/null

if command -v pwsh >/dev/null 2>&1; then
  ps_tmp="$tmp/pwsh"
  mkdir -p "$ps_tmp/home" "$ps_tmp/bin"
  CONTEXTVAULT_DIR="$repo" \
  CONTEXTVAULT_BIN_DIR="$ps_tmp/bin" \
  CODEX_HOME="$ps_tmp/codex" \
  CLAUDE_HOME="$ps_tmp/claude" \
  USERPROFILE="$ps_tmp/home" \
    pwsh -NoProfile -ExecutionPolicy Bypass -Command '
      $ErrorActionPreference = "Stop"
      & "$env:CONTEXTVAULT_DIR/bin/install-contextvault.ps1" -DryRun | Out-Null
      & "$env:CONTEXTVAULT_DIR/bin/install-contextvault.ps1" | Out-Null
      & "$env:CONTEXTVAULT_BIN_DIR/myv.ps1" path | Select-String -SimpleMatch "$env:CONTEXTVAULT_DIR" | Out-Null
      & "$env:CONTEXTVAULT_BIN_DIR/myv.ps1" index | Select-String -SimpleMatch "ContextVault Index" | Out-Null
      & "$env:CONTEXTVAULT_BIN_DIR/myv.ps1" search ContextVault | Out-Null
      & "$env:CONTEXTVAULT_BIN_DIR/myv.ps1" doctor --lang en | Select-String -SimpleMatch "ContextVault doctor" | Out-Null
      & "$env:CONTEXTVAULT_BIN_DIR/myv.ps1" lint --lang zh-CN | Select-String -SimpleMatch "ContextVault 规范检查" | Out-Null
      & "$env:CONTEXTVAULT_DIR/bin/install-contextvault.ps1" -Uninstall | Out-Null
    '
fi

echo "smoke ok"
