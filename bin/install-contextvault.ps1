param(
  [switch]$DryRun,
  [switch]$Force,
  [switch]$Uninstall
)

$ErrorActionPreference = "Stop"

$ScriptDir = Split-Path -Parent $PSCommandPath
$Vault = (Resolve-Path (Join-Path $ScriptDir "..")).Path

if (-not (Test-Path (Join-Path $Vault "AGENTS.md")) -or -not (Test-Path (Join-Path $Vault "INDEX.md"))) {
  Write-Error "Run this from a ContextVault checkout."
}

function Invoke-Step {
  param([scriptblock]$Action, [string]$Description)

  if ($DryRun) {
    "DRY RUN: $Description"
  } else {
    & $Action
  }
}

function Get-BinDir {
  if ($env:CONTEXTVAULT_BIN_DIR) {
    return $env:CONTEXTVAULT_BIN_DIR
  }
  return Join-Path $env:USERPROFILE ".contextvault\bin"
}

function Install-File {
  param([string]$Source, [string]$Destination)

  $parent = Split-Path -Parent $Destination
  Invoke-Step { New-Item -ItemType Directory -Force -Path $parent | Out-Null } "mkdir $parent"

  if ((Test-Path $Destination) -and -not $Force) {
    if ((Get-FileHash $Source).Hash -eq (Get-FileHash $Destination).Hash) {
      "Already installed: $Destination"
      return
    }
    Write-Error "Refusing to overwrite existing file: $Destination. Use -Force to overwrite or -DryRun to preview."
  }

  Invoke-Step { Copy-Item -Force $Source $Destination } "copy $Source -> $Destination"
}

function Remove-FileIfMatching {
  param([string]$Source, [string]$Destination)

  if ((Test-Path $Destination) -and ((Get-FileHash $Source).Hash -eq (Get-FileHash $Destination).Hash)) {
    Invoke-Step { Remove-Item $Destination } "remove $Destination"
  } else {
    "Skipping non-matching file: $Destination"
  }
}

function Remove-LegacyContextvaultCommand {
  param([string]$Destination)

  $legacy = @'
Use ContextVault.

Steps:

1. Run or reference `myv path` to find the vault.
2. Read root `AGENTS.md` and `CLAUDE.md` if present.
3. Choose a language tree: `en/` or `zh-CN/`.
4. Read that tree's `AGENTS.md`, `CLAUDE.md` if present, and `INDEX.md`.
5. Read only task-relevant notes inside that language tree.
6. Store only durable facts, decisions, preferences, todos, project state, workflow improvements, and useful source links.
7. Do not store secrets, credentials, sensitive personal data, unconfirmed guesses, or casual chatter.
8. If the user supplied arguments, use them as the task:

`$ARGUMENTS`
'@

  if (Test-Path $Destination) {
    $actual = (Get-Content $Destination -Raw).TrimEnd() -replace "`r`n", "`n"
    if ($actual -eq $legacy) {
      Invoke-Step { Remove-Item $Destination } "remove legacy $Destination"
    } else {
      "Skipping non-matching legacy file: $Destination"
    }
  }
}

$BinDir = Get-BinDir
$CodexHome = if ($env:CODEX_HOME) { $env:CODEX_HOME } else { Join-Path $env:USERPROFILE ".codex" }
$CodexSkillDir = Join-Path $CodexHome "skills\context-vault"
$ClaudeHome = if ($env:CLAUDE_HOME) { $env:CLAUDE_HOME } else { Join-Path $env:USERPROFILE ".claude" }
$ClaudeSkillDir = Join-Path $ClaudeHome "skills\context-vault"
$ClaudeCommandDir = Join-Path $ClaudeHome "commands"

$Files = @(
  @{ Source = Join-Path $Vault "bin\contextvault.ps1"; Destination = Join-Path $BinDir "contextvault.ps1" },
  @{ Source = Join-Path $Vault "bin\myv.ps1"; Destination = Join-Path $BinDir "myv.ps1" },
  @{ Source = Join-Path $Vault "bin\contextvault.cmd"; Destination = Join-Path $BinDir "contextvault.cmd" },
  @{ Source = Join-Path $Vault "bin\myv.cmd"; Destination = Join-Path $BinDir "myv.cmd" },
  @{ Source = Join-Path $Vault "agents\codex\skills\context-vault\SKILL.md"; Destination = Join-Path $CodexSkillDir "SKILL.md" },
  @{ Source = Join-Path $Vault "agents\claude\skills\context-vault\SKILL.md"; Destination = Join-Path $ClaudeSkillDir "SKILL.md" },
  @{ Source = Join-Path $Vault "agents\claude\commands\myv.md"; Destination = Join-Path $ClaudeCommandDir "myv.md" },
  @{ Source = Join-Path $Vault "agents\claude\commands\remember.md"; Destination = Join-Path $ClaudeCommandDir "remember.md" }
)

if ($Uninstall) {
  foreach ($file in $Files) {
    Remove-FileIfMatching $file.Source $file.Destination
  }
  Remove-LegacyContextvaultCommand (Join-Path $ClaudeCommandDir "contextvault.md")
  "ContextVault uninstall complete."
  exit 0
}

foreach ($file in $Files) {
  Install-File $file.Source $file.Destination
}
Remove-LegacyContextvaultCommand (Join-Path $ClaudeCommandDir "contextvault.md")

if (($env:PATH -split ";") -notcontains $BinDir) {
  @"
Installed contextvault/myv to:
  $BinDir

But this directory is not in PATH. Add it to your user PATH:
  $BinDir

"@
}

@"
ContextVault installed.

Vault:
  $Vault

Commands:
  myv
  myv status
  myv index
  myv search project
  contextvault

Codex / Claude:
  Use ContextVault.

Claude Code:
  /myv
  /remember
"@
