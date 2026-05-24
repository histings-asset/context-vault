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
  myv init [project]        Initialize/check vault structure and optionally create a project note
  myv doctor                Check vault health and setup safety
  myv lint                  Check memory hygiene and note structure
  myv list <type>           List notes by type: projects, decisions, people, workflows, references, logs, all
  myv path                 Print vault path
  myv open                 Open vault in Explorer
  myv status               Show git status
  myv index                Print INDEX.md
  myv search <query>       Search Markdown files
  myv sync                 Pull --ff-only then push, with safety checks

Options:
  --lang <en|zh-CN>         Output language, default follows CONTEXTVAULT_LANG or system locale
"@
}

function Normalize-Lang($Value) {
  if ($Value -in @("zh", "zh_CN", "zh-CN", "zh_Hans", "zh-Hans", "cn", "CN")) {
    return "zh-CN"
  }
  return "en"
}

function Get-DefaultLang {
  if ($env:CONTEXTVAULT_LANG) {
    return Normalize-Lang $env:CONTEXTVAULT_LANG
  }
  if ([Globalization.CultureInfo]::CurrentUICulture.Name -like "zh*") {
    return "zh-CN"
  }
  return "en"
}

function Get-ContentRoot($Vault) {
  return Join-Path $Vault $script:Lang
}

function Get-ContentDir($Kind) {
  if ($script:Lang -eq "zh-CN") {
    $map = @{
      archive = "归档"
      decisions = "决策"
      docs = "文档"
      inbox = "收件箱"
      logs = "日志"
      people = "人物"
      projects = "项目"
      references = "资料"
      templates = "模板"
      workflows = "工作流"
    }
    if ($map.ContainsKey($Kind)) { return $map[$Kind] }
  }
  return $Kind
}

function Get-ContentPath($Vault, $Kind) {
  return Join-Path (Get-ContentRoot $Vault) (Get-ContentDir $Kind)
}

function Get-TemplateFile($Kind) {
  if ($script:Lang -eq "zh-CN") {
    $map = @{
      decision = "决策.md"
      log = "日志.md"
      person = "人物.md"
      project = "项目.md"
      workflow = "工作流.md"
    }
    if ($map.ContainsKey($Kind)) { return $map[$Kind] }
  }
  return "$Kind.md"
}

function Get-Message($Key) {
  $zh = $script:Lang -eq "zh-CN"
  $messages = @{
    health_title = @("ContextVault doctor", "ContextVault 健康检查")
    lint_title = @("ContextVault lint", "ContextVault 规范检查")
    init_title = @("ContextVault init", "ContextVault 初始化")
    ok = @("OK", "OK")
    warn = @("WARN", "WARN")
    fail = @("FAIL", "FAIL")
    missing_required = @("Missing required file", "缺少必要文件")
    git_ok = @("Git checkout is available", "Git 仓库可用")
    git_missing = @("Vault is not a Git checkout", "当前 vault 不是 Git 仓库")
    dirty = @("Working tree has uncommitted changes", "有未提交变更")
    clean = @("Working tree is clean", "工作区干净")
    public_remote = @("Remote still points at the public template repository; use a private remote or local-only checkout for real memory", "远端仍指向公开模板仓库，真实记忆建议改成私有远端或只保存在本地")
    remote_ok = @("Remote does not point at the public template repository", "远端未指向公开模板仓库")
    rg_missing = @("rg is not installed; slower built-in search will be used", "未安装 rg，将使用较慢的内置搜索")
    rg_ok = @("rg is available", "rg 可用")
    templates_ok = @("English and Chinese templates are available", "中英文模板可用")
    templates_missing = @("Missing English or Chinese template directories", "缺少中英文模板目录")
    no_issues = @("No issues found", "未发现需要处理的问题")
    root_too_long = @("Root instruction file is getting long", "根目录说明文件偏长")
    project_too_long = @("Project file is getting long; split details into a project subfolder", "项目文件偏长，建议拆分到项目子目录")
    inbox_dirty = @("Inbox still has unsorted content", "收件箱里还有未归类内容")
    todo_busy = @("TODO has many active items; move project-specific work into project notes", "TODO active 项偏多，建议下沉到项目文件")
    duplicate_titles = @("Duplicate H1 titles found", "发现重复一级标题")
    schema_missing = @("Typed note is missing a front matter field", "typed 笔记缺少 front matter 字段")
    schema_invalid_type = @("Typed note has an invalid type", "typed 笔记 type 字段无效")
    schema_invalid_status = @("Typed note has an invalid status", "typed 笔记 status 字段无效")
    schema_invalid_language = @("Typed note has an invalid language", "typed 笔记 language 字段无效")
    schema_invalid_updated = @("Typed note has an invalid updated date", "typed 笔记 updated 日期格式无效")
    schema_invalid_tags = @("Typed note tags should be a YAML list", "typed 笔记 tags 应该是 YAML 列表")
    init_existing = @("Base directories and files already exist", "基础目录和文件已存在")
    init_project_created = @("Created project note", "已创建项目笔记")
    init_project_exists = @("Project note already exists", "项目笔记已存在")
    init_next = @("Next: edit the project note, then tell your agent: Use ContextVault for this project.", "下一步：编辑项目笔记，然后对 Agent 说：Use ContextVault for this project.")
    list_usage = @("Usage: myv list <projects|decisions|people|workflows|references|logs|all>", "用法：myv list <projects|decisions|people|workflows|references|logs|all>")
    list_header = @("Path | Title | Status | Updated | Tags", "路径 | 标题 | 状态 | 更新日期 | 标签")
    list_empty = @("No matching notes found", "没有找到匹配的笔记")
    unknown = @("Unknown command", "未知命令")
  }
  if (-not $messages.ContainsKey($Key)) { return $Key }
  if ($zh) { return $messages[$Key][1] }
  return $messages[$Key][0]
}

function Write-Report($Level, $Text) {
  "[{0}] {1}" -f (Get-Message $Level), $Text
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

function Test-RequiredFiles($Vault) {
  $missing = $false
  foreach ($file in @("AGENTS.md", "INDEX.md", "TODO.md")) {
    if (-not (Test-Path (Join-Path $Vault $file))) {
      Write-Report "fail" "$((Get-Message "missing_required")): $file"
      $missing = $true
    }
  }
  return (-not $missing)
}

function Invoke-Doctor($Vault, $Remote) {
  Get-Message "health_title"
  ""

  if (Test-RequiredFiles $Vault) {
    Write-Report "ok" "AGENTS.md, INDEX.md, TODO.md"
  }

  & git -C $Vault rev-parse --is-inside-work-tree *> $null
  if ($LASTEXITCODE -eq 0) {
    Write-Report "ok" (Get-Message "git_ok")
    $dirty = (& git -C $Vault status --porcelain)
    if ($dirty) {
      Write-Report "warn" (Get-Message "dirty")
    } else {
      Write-Report "ok" (Get-Message "clean")
    }
  } else {
    Write-Report "fail" (Get-Message "git_missing")
  }

  if ($Remote -like "*github.com/histings-asset/context-vault*") {
    Write-Report "warn" "$((Get-Message "public_remote")): $Remote"
  } else {
    Write-Report "ok" (Get-Message "remote_ok")
  }

  if (Get-Command rg -ErrorAction SilentlyContinue) {
    Write-Report "ok" (Get-Message "rg_ok")
  } else {
    Write-Report "warn" (Get-Message "rg_missing")
  }

  if ((Test-Path (Join-Path $Vault "en\templates")) -and (Test-Path (Join-Path $Vault "zh-CN\模板"))) {
    Write-Report "ok" (Get-Message "templates_ok")
  } else {
    Write-Report "warn" (Get-Message "templates_missing")
  }
}

function Invoke-Lint($Vault) {
  Get-Message "lint_title"
  ""
  $root = Get-ContentRoot $Vault
  $issues = $false

  $limits = @{ "AGENTS.md" = 200; "INDEX.md" = 120; "TODO.md" = 120; "CLAUDE.md" = 120 }
  foreach ($name in $limits.Keys) {
    $path = Join-Path $root $name
    if (Test-Path $path) {
      $lines = (Get-Content $path).Count
      if ($lines -gt $limits[$name]) {
        Write-Report "warn" "$((Get-Message "root_too_long")): $name ($lines lines)"
        $issues = $true
      }
    }
  }

  $projectDir = Get-ContentPath $Vault "projects"
  if (Test-Path $projectDir) {
    Get-ChildItem $projectDir -Filter "*.md" -File |
      Where-Object { $_.Name -ne "README.md" } |
      ForEach-Object {
        $lines = (Get-Content $_.FullName).Count
        if ($lines -gt 150) {
          Write-Report "warn" "$((Get-Message "project_too_long")): $(Get-ContentDir "projects")/$($_.Name) ($lines lines)"
          $script:LintIssues = $true
        }
      }
  }
  if ($script:LintIssues) { $issues = $true; $script:LintIssues = $false }

  $inbox = Join-Path (Get-ContentPath $Vault "inbox") "README.md"
  if ((Test-Path $inbox) -and -not (Select-String -Path $inbox -Pattern "^- None\.$" -Quiet)) {
    Write-Report "warn" "$((Get-Message "inbox_dirty")): $(Get-ContentDir "inbox")/README.md"
    $issues = $true
  }

  $todo = Join-Path $root "TODO.md"
  if (Test-Path $todo) {
    $active = $false
    $activeCount = 0
    foreach ($line in Get-Content $todo) {
      if ($line -match "^## Active") { $active = $true; continue }
      if ($line -match "^## ") { $active = $false }
      if ($active -and $line -match "^- \[ \]") { $activeCount++ }
    }
    if ($activeCount -gt 10) {
      Write-Report "warn" "$((Get-Message "todo_busy")): $activeCount"
      $issues = $true
    }
  }

  $titles = @()
  foreach ($dir in @("projects", "decisions", "workflows", "people", "references", "inbox")) {
    $path = Get-ContentPath $Vault $dir
    if (Test-Path $path) {
      Get-ChildItem $path -Filter "*.md" -Recurse -File | ForEach-Object {
        $title = Get-Content $_.FullName | Where-Object { $_ -like "# *" } | Select-Object -First 1
        if ($title) { $titles += $title.Substring(2) }
      }
    }
  }
  $duplicates = $titles | Group-Object | Where-Object { $_.Count -gt 1 } | Select-Object -ExpandProperty Name
  if ($duplicates) {
    Write-Report "warn" "$((Get-Message "duplicate_titles")):"
    $duplicates | ForEach-Object { "  - $_" }
    $issues = $true
  }

  foreach ($dir in @("projects", "decisions", "workflows", "people", "references", "logs")) {
    $path = Get-ContentPath $Vault $dir
    if (-not (Test-Path $path)) { continue }
    Get-ChildItem $path -Filter "*.md" -Recurse -File |
      Where-Object { $_.Name -ne "README.md" } |
      ForEach-Object {
        if (-not (Test-TypedNoteSchema $root $_.FullName)) {
          $script:SchemaLintIssues = $true
        }
      }
  }
  if ($script:SchemaLintIssues) { $issues = $true; $script:SchemaLintIssues = $false }

  if (-not $issues) {
    Write-Report "ok" (Get-Message "no_issues")
  }
}

function ConvertTo-Slug($Name) {
  $slug = $Name.ToLowerInvariant() -replace "[\s/\\:*?""<>|]+", "-"
  $slug = $slug.Trim("-")
  if ([string]::IsNullOrWhiteSpace($slug)) { return "my-project" }
  return $slug
}

function Invoke-Init($Vault, $ProjectName) {
  Get-Message "init_title"
  ""
  $root = Get-ContentRoot $Vault
  foreach ($dir in @("archive", "decisions", "inbox", "logs", "people", "projects", "references", "templates", "workflows")) {
    New-Item -ItemType Directory -Force -Path (Get-ContentPath $Vault $dir) | Out-Null
  }
  Write-Report "ok" (Get-Message "init_existing")

  if (-not [string]::IsNullOrWhiteSpace($ProjectName)) {
    $slug = ConvertTo-Slug $ProjectName
    $target = Join-Path (Get-ContentPath $Vault "projects") "$slug.md"
    $template = Join-Path (Get-ContentPath $Vault "templates") (Get-TemplateFile "project")
    if (-not (Test-Path $template)) { $template = Join-Path $Vault "en\templates\project.md" }

    if (Test-Path $target) {
      Write-Report "warn" "$((Get-Message "init_project_exists")): $(Get-ContentDir "projects")/$slug.md"
    } else {
      $today = Get-Date -Format "yyyy-MM-dd"
      $content = Get-Content $template -Raw
      $content = $content -replace "YYYY-MM-DD", $today
      $content = $content -replace "(?m)^# .*$", "# $ProjectName"
      Set-Content -Path $target -Value $content -Encoding UTF8
      Write-Report "ok" "$((Get-Message "init_project_created")): $(Get-ContentDir "projects")/$slug.md"
    }
  }

  ""
  Invoke-Doctor $Vault $Remote
  ""
  Get-Message "init_next"
}

function Get-FrontMatterValue($Path, $Key) {
  $lines = Get-Content $Path
  if ($lines.Count -eq 0 -or $lines[0] -ne "---") { return "" }
  for ($i = 1; $i -lt $lines.Count; $i++) {
    if ($lines[$i] -eq "---") { return "" }
    if ($lines[$i] -match "^$([Regex]::Escape($Key)):\s*(.*)$") {
      return $Matches[1].Trim('"')
    }
  }
  return ""
}

function Test-HasFrontMatter($Path) {
  $first = Get-Content $Path -TotalCount 1
  return $first -eq "---"
}

function Test-TypedNoteSchema($Vault, $Path) {
  if (-not (Test-HasFrontMatter $Path)) { return $true }

  $relative = [IO.Path]::GetRelativePath($Vault, $Path).Replace("\", "/")
  $ok = $true
  $type = Get-FrontMatterValue $Path "type"
  $status = Get-FrontMatterValue $Path "status"
  $language = Get-FrontMatterValue $Path "language"
  $updated = Get-FrontMatterValue $Path "updated"
  $tags = Get-FrontMatterValue $Path "tags"

  if ([string]::IsNullOrWhiteSpace($type)) {
    Write-Report "warn" "$((Get-Message "schema_missing")): $relative type"
    $ok = $false
  } elseif ($type -notin @("project", "decision", "person", "workflow", "reference", "log")) {
    Write-Report "warn" "$((Get-Message "schema_invalid_type")): $relative type=$type"
    $ok = $false
  }

  if ([string]::IsNullOrWhiteSpace($status)) {
    Write-Report "warn" "$((Get-Message "schema_missing")): $relative status"
    $ok = $false
  } elseif ($status -notin @("active", "waiting", "done", "archived")) {
    Write-Report "warn" "$((Get-Message "schema_invalid_status")): $relative status=$status"
    $ok = $false
  }

  if ([string]::IsNullOrWhiteSpace($language)) {
    Write-Report "warn" "$((Get-Message "schema_missing")): $relative language"
    $ok = $false
  } elseif ($language -notin @("en", "zh-CN", "mixed")) {
    Write-Report "warn" "$((Get-Message "schema_invalid_language")): $relative language=$language"
    $ok = $false
  }

  if ([string]::IsNullOrWhiteSpace($updated)) {
    Write-Report "warn" "$((Get-Message "schema_missing")): $relative updated"
    $ok = $false
  } elseif ($updated -notmatch "^\d{4}-\d{2}-\d{2}$") {
    Write-Report "warn" "$((Get-Message "schema_invalid_updated")): $relative updated=$updated"
    $ok = $false
  }

  if ([string]::IsNullOrWhiteSpace($tags)) {
    Write-Report "warn" "$((Get-Message "schema_missing")): $relative tags"
    $ok = $false
  } elseif ($tags -notmatch "^\[.*\]$") {
    Write-Report "warn" "$((Get-Message "schema_invalid_tags")): $relative tags=$tags"
    $ok = $false
  }

  return $ok
}

function Get-NoteTitle($Path) {
  $title = Get-Content $Path | Where-Object { $_ -like "# *" } | Select-Object -First 1
  if ($title) { return $title.Substring(2) }
  return "-"
}

function Get-ListDirectory($Kind) {
  switch ($Kind) {
    { $_ -in @("projects", "project") } { return "projects" }
    { $_ -in @("decisions", "decision") } { return "decisions" }
    { $_ -in @("people", "person", "persons") } { return "people" }
    { $_ -in @("workflows", "workflow") } { return "workflows" }
    { $_ -in @("references", "reference") } { return "references" }
    { $_ -in @("logs", "log") } { return "logs" }
    { $_ -in @("all", "") } { return "all" }
    default { return "" }
  }
}

function Invoke-List($Vault, $Kind) {
  if ([string]::IsNullOrWhiteSpace($Kind)) { $Kind = "all" }
  $dir = Get-ListDirectory $Kind
  if ([string]::IsNullOrWhiteSpace($dir)) {
    Write-Error (Get-Message "list_usage")
  }

  Get-Message "list_header"
  $dirs = if ($dir -eq "all") { @("projects", "decisions", "people", "workflows", "references", "logs") } else { @($dir) }
  $found = $false
  $root = Get-ContentRoot $Vault

  foreach ($base in $dirs) {
    $basePath = Get-ContentPath $Vault $base
    if (-not (Test-Path $basePath)) { continue }
    Get-ChildItem $basePath -Filter "*.md" -Recurse -File |
      Where-Object { $_.Name -ne "README.md" } |
      Sort-Object FullName |
      ForEach-Object {
        $relative = [IO.Path]::GetRelativePath($root, $_.FullName).Replace("\", "/")
        $title = Get-NoteTitle $_.FullName
        $status = Get-FrontMatterValue $_.FullName "status"
        $updated = Get-FrontMatterValue $_.FullName "updated"
        $tags = Get-FrontMatterValue $_.FullName "tags"
        if ([string]::IsNullOrWhiteSpace($status)) { $status = "-" }
        if ([string]::IsNullOrWhiteSpace($updated)) { $updated = $_.LastWriteTime.ToString("yyyy-MM-dd") }
        if ([string]::IsNullOrWhiteSpace($tags)) { $tags = "[]" }
        "$relative | $title | $status | $updated | $tags"
        $found = $true
      }
  }

  if (-not $found) {
    Get-Message "list_empty"
  }
}

$Vault = Find-Vault
$Remote = Get-RemoteUrl $Vault
$script:Lang = Get-DefaultLang
$InputArgs = [System.Collections.Generic.List[string]]::new()
for ($i = 0; $i -lt $args.Count; $i++) {
  if ($args[$i] -eq "--lang") {
    $i++
    if ($i -ge $args.Count) { Write-Error "Usage: myv <command> --lang <en|zh-CN>" }
    $script:Lang = Normalize-Lang $args[$i]
  } elseif ($args[$i] -like "--lang=*") {
    $script:Lang = Normalize-Lang ($args[$i].Substring(7))
  } else {
    $InputArgs.Add($args[$i])
  }
}
$Command = if ($InputArgs.Count -gt 0) { $InputArgs[0] } else { "default" }
$Arg = if ($InputArgs.Count -gt 1) { $InputArgs[1] } else { "" }

switch ($Command) {
  "default" {
    "ContextVault: $Vault"
    "GitHub: $Remote"
    ""
    & git -C $Vault status --short --branch
    ""
    Show-Prompt $Vault
  }
  "init" { Invoke-Init $Vault $Arg }
  "doctor" { Invoke-Doctor $Vault $Remote }
  "lint" { Invoke-Lint $Vault }
  "list" { Invoke-List $Vault $Arg }
  "path" { $Vault }
  "open" { Invoke-Item $Vault }
  "status" { & git -C $Vault status --short --branch }
  "index" {
    Get-Content (Join-Path (Get-ContentRoot $Vault) "INDEX.md") -TotalCount 220
  }
  "search" {
    if ([string]::IsNullOrWhiteSpace($Arg)) {
      Write-Error "Usage: myv search <query>"
    }
    Search-Markdown $Vault $Arg
  }
  "sync" { Sync-Vault $Vault $Remote }
  { $_ -in @("help", "--help", "-h") } { Show-Usage }
  default {
    Write-Error "$((Get-Message "unknown")): $Command`n`n$(Show-Usage)"
  }
}
