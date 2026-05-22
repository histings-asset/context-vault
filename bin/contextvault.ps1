$ErrorActionPreference = "Stop"

function Resolve-ScriptDir {
  return Split-Path -Parent $PSCommandPath
}

function Find-Vault {
  if ($env:CONTEXTVAULT_DIR) {
    return $env:CONTEXTVAULT_DIR
  }

  $scriptDir = Resolve-ScriptDir
  $candidate = (Resolve-Path (Join-Path $scriptDir "..")).Path
  if ((Test-Path (Join-Path $candidate "AGENTS.md")) -and (Test-Path (Join-Path $candidate "INDEX.md"))) {
    return $candidate
  }

  $documents = [Environment]::GetFolderPath("MyDocuments")
  $candidate = Join-Path $documents "context-vault"
  if ((Test-Path (Join-Path $candidate "AGENTS.md")) -and (Test-Path (Join-Path $candidate "INDEX.md"))) {
    return $candidate
  }

  Write-Error "ContextVault not found. Set CONTEXTVAULT_DIR=C:\path\to\context-vault."
}

function Get-RemoteUrl($Vault) {
  $remote = (& git -C $Vault remote get-url origin 2>$null)
  if ($LASTEXITCODE -eq 0 -and -not [string]::IsNullOrWhiteSpace($remote)) {
    return $remote
  } else {
    return "https://github.com/histings-asset/context-vault"
  }
}

function Show-Usage {
  @"
contextvault / myv - Markdown memory vault helper

Usage:
  myv                      Show path, git status, and prompt
  myv path                 Print vault path
  myv open                 Open vault in Explorer
  myv status               Show git status
  myv index                Print INDEX.md
  myv search <query>       Search Markdown files
  myv new [N|all]          List recently changed files, default 5
  myv log                  Show recent commits
  myv sync                 Pull --ff-only then push, with safety checks
  myv codex                Print Codex prompt
  myv claude               Print Claude prompt
  myv repo                 Print remote URL
"@
}

function Show-Prompt($Vault) {
  "Use $Vault as my ContextVault memory vault. Read AGENTS.md and INDEX.md first, then read only task-relevant notes. At the end, write back only durable facts, decisions, todos, workflows, and project state."
}

function Search-Markdown($Vault, $Query) {
  if (Get-Command rg -ErrorAction SilentlyContinue) {
    & rg -n --glob "*.md" -- $Query $Vault
    return
  }

  Get-ChildItem -Path $Vault -Filter "*.md" -Recurse -File |
    Select-String -Pattern $Query |
    ForEach-Object { "$($_.Path):$($_.LineNumber):$($_.Line)" }
}

function Show-NewFiles($Vault, $Selector) {
  if ([string]::IsNullOrWhiteSpace($Selector)) {
    $Selector = "5"
  }

  if ($Selector -ne "all" -and -not ($Selector -match "^[1-9][0-9]*$")) {
    Write-Error "Usage: myv new [N|all]"
  }

  $files = & git -C $Vault ls-files -co --exclude-standard
  $items = foreach ($file in $files) {
    $fullPath = Join-Path $Vault $file
    if (Test-Path $fullPath) {
      [PSCustomObject]@{
        File = $file
        Time = (Get-Item $fullPath).LastWriteTime
      }
    }
  }

  if ($Selector -eq "all") {
    $today = (Get-Date).Date
    $items = $items | Where-Object { $_.Time -ge $today }
  } else {
    $items = $items | Sort-Object Time -Descending | Select-Object -First ([int]$Selector)
  }

  foreach ($item in ($items | Sort-Object Time -Descending)) {
    $statusLine = (& git -C $Vault status --short -- $item.File | Select-Object -First 1)
    $status = "  "
    if ($statusLine) {
      $status = $statusLine.Substring(0, [Math]::Min(2, $statusLine.Length))
    }
    "{0:yyyy-MM-dd HH:mm:ss}  [{1}]  {2}" -f $item.Time, $status, $item.File
  }
}

function Sync-Vault($Vault, $Remote) {
  & git -C $Vault rev-parse --is-inside-work-tree *> $null
  if ($LASTEXITCODE -ne 0) {
    Write-Error "ContextVault sync requires a Git checkout: $Vault"
  }

  $branch = (& git -C $Vault branch --show-current)
  if ([string]::IsNullOrWhiteSpace($branch)) {
    Write-Error "Refusing to sync while HEAD is detached."
  }

  $dirty = (& git -C $Vault status --porcelain)
  if ($dirty) {
    Write-Error "Refusing to sync with uncommitted changes. Commit or stash vault changes first."
  }

  if ($Remote -like "*github.com/histings-asset/context-vault*" -and $env:CONTEXTVAULT_ALLOW_PUBLIC_SYNC -ne "1") {
    Write-Error @"
Refusing to push to the public template remote:
  $Remote

For a real memory vault, use a private remote or local-only checkout.
Set CONTEXTVAULT_ALLOW_PUBLIC_SYNC=1 only if you intentionally want to sync here.
"@
  }

  "Syncing $Vault"
  "Branch: $branch"
  "Remote: $Remote"
  & git -C $Vault pull --ff-only
  & git -C $Vault push
}

$Vault = Find-Vault
$Remote = Get-RemoteUrl $Vault
$Command = if ($args.Count -gt 0) { $args[0] } else { "default" }
$Arg = if ($args.Count -gt 1) { $args[1] } else { "" }

switch ($Command) {
  "default" {
    "ContextVault: $Vault"
    "GitHub: $Remote"
    ""
    & git -C $Vault status --short --branch
    ""
    Show-Prompt $Vault
  }
  "path" { $Vault }
  "open" { Invoke-Item $Vault }
  "status" { & git -C $Vault status --short --branch }
  "index" { Get-Content (Join-Path $Vault "INDEX.md") -TotalCount 220 }
  "search" {
    if ([string]::IsNullOrWhiteSpace($Arg)) {
      Write-Error "Usage: myv search <query>"
    }
    Search-Markdown $Vault $Arg
  }
  { $_ -in @("new", "--new", "-n") } { Show-NewFiles $Vault $Arg }
  "log" { & git -C $Vault log --oneline --decorate -10 }
  "sync" { Sync-Vault $Vault $Remote }
  { $_ -in @("codex", "prompt") } { Show-Prompt $Vault }
  "claude" {
    "Use $Vault as my ContextVault memory vault. Read AGENTS.md, INDEX.md, and CLAUDE.md if present, then read only task-relevant notes. At the end, write back only durable facts, decisions, todos, workflows, and project state."
  }
  "repo" { $Remote }
  { $_ -in @("help", "--help", "-h") } { Show-Usage }
  default {
    Write-Error "Unknown command: $Command`n`n$(Show-Usage)"
  }
}
