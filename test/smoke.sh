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

echo "smoke ok"
