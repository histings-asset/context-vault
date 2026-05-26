# ContextVault

[English](../en/README.md)

一个给 AI Agent 和 context engineering 使用的 Markdown + Git 长期记忆库。

ContextVault 给 Codex、Claude Code 和其他 AI Agent 一个稳定的位置，用来保存项目上下文、决策、工作流、人物偏好、参考资料和后续行动。它不依赖数据库，也不绑定某一个 AI 客户端。它的操作模型建立在六个 context 工程基本功上：分层、裁剪、压缩、排序、隔离、重置。

它刻意保持简单：

- Markdown 是事实来源。
- Git 负责历史记录和同步。
- `AGENTS.md` 规定 Agent 应该如何读取和写入记忆。
- `INDEX.md` 帮 Agent 快速找到最小必要上下文。
- 本地 skill 和命令让 Codex / Claude Code 更容易调用这个记忆库。

## 为什么需要它

AI Agent 很擅长在本地执行任务，但连续性很弱。聊天记录会消失，旧决策会被忘记，同一个项目背景经常要反复解释。

ContextVault 把几类东西分开：

- **事实**：项目状态、人物、决策、工作流、参考资料。
- **任务**：当前工作和后续行动。
- **日志**：历史痕迹，不作为默认上下文。
- **Skills**：安装到 Codex / Claude 的可复用 Agent 行为。

完整操作模型见 [Context 工程原则](文档/Context工程原则.md)。

## 目录结构

```text
AGENTS.md                 根入口兼容文件
INDEX.md                  根语言路由文件
README.md                 根项目说明
en/                       完整英文 vault 树
zh-CN/                    完整简体中文 vault 树
bin/contextvault          本地辅助命令
bin/contextvault.ps1      Windows PowerShell 辅助命令
bin/install-contextvault  命令和 skill 安装脚本
bin/install-contextvault.ps1  Windows PowerShell 安装脚本
agents/codex/skills/      Codex skill 源文件
agents/claude/skills/     Claude skill 源文件
agents/claude/commands/   Claude Code slash command 源文件
test/                     smoke 测试
```

每个语言目录内部：

```text
AGENTS.md                 Agent 操作规则
INDEX.md                  给 Agent 用的快速索引
TODO.md                   跨项目行动清单
项目/                 项目索引和子文档
人物/                   人物、偏好、协作关系
决策/                决策和理由
工作流/                可复用工作流和检查清单
资料/               稳定来源、研究笔记和资料链接
模板/                可复制的笔记模板
收件箱/                    临时记忆候选
日志/                     每日/每周历史记录
归档/                  不活跃但仍保留的上下文
文档/                  操作模型和使用说明
```

## 安装

### 前置依赖

- Git
- macOS / Linux：Bash
- Windows：PowerShell 5+ 或 PowerShell 7+
- `rg` / ripgrep 可以让搜索更快。如果没有安装，`myv search` 会自动降级使用平台内置搜索。

### 平台支持

ContextVault 支持：

- macOS + Bash
- Linux + Bash
- Windows + PowerShell，也就是不装 WSL 的普通 PowerShell 终端
- Windows + WSL / Git Bash，此时使用 Bash 安装脚本即可

### 重要提醒：先决定私人记忆放在哪里

这个仓库是一个公开模板。真正使用时，记忆库里可能会有项目状态、团队偏好、人物笔记和后续行动。除非你明确希望这些内容公开，否则不要把个人或公司记忆推送到公开仓库。

推荐做法：

- 只保存在本地。
- fork 或复制成一个私有仓库。
- 使用 `myv sync` 之前，先把 `origin` 改成你自己的私有远程仓库。

macOS / Linux 克隆模板：

```bash
mkdir -p ~/Documents
git clone https://github.com/histings-asset/context-vault.git ~/Documents/context-vault
~/Documents/context-vault/bin/install-contextvault
```

Windows PowerShell 克隆模板：

```powershell
New-Item -ItemType Directory -Force "$HOME\Documents" | Out-Null
git clone https://github.com/histings-asset/context-vault.git "$HOME\Documents\context-vault"
& "$HOME\Documents\context-vault\bin\install-contextvault.ps1"
```

验证安装：

```bash
myv status
myv index
myv search project
```

如果你已经有同名的 Codex 或 Claude skills/commands，先预览安装动作：

```bash
~/Documents/context-vault/bin/install-contextvault --dry-run
```

Windows PowerShell：

```powershell
& "$HOME\Documents\context-vault\bin\install-contextvault.ps1" -DryRun
```

需要明确覆盖已有文件时使用 `--force` / `-Force`；需要移除当前 checkout 安装的文件时使用 `--uninstall` / `-Uninstall`。

## 在 Agent 里使用

在 Codex 或 Claude 里说：

```text
Use ContextVault.
```

或者：

```text
Use my memory vault.
```

在 Claude Code 中，可以用 `/remember` 把当前对话里的长期价值写回记忆库：

```text
/remember 记录本轮对话里的项目决策和下一步
```

Agent 应该先读 `AGENTS.md`，再读 `INDEX.md`，然后只读取和当前任务相关的文件。

关于 Claude 和老会话迁移的详细说明，见 [在 Claude 中使用 ContextVault](文档/Claude使用.md)。

## 5 分钟快速开始

1. 创建第一个项目笔记：

   ```bash
   myv init my-project
   ```

2. 填写项目目的、位置、当前状态和下一步行动。
3. 对 Agent 说：

   ```text
   Use ContextVault for this project.
   ```

4. 完成一次有意义的工作后，让 Agent 更新长期记忆，并提交 vault 里的变更。

## 常用命令

```bash
myv                 # 显示路径、git 状态和 Agent 提示词
myv init [project]  # 检查结构，并可选创建项目笔记
myv doctor          # 检查 vault 健康状态和安装安全性
myv lint            # 检查记忆卫生和笔记结构
myv list projects   # 按类型列出笔记
myv path            # 输出 vault 路径
myv status          # 查看 git 状态
myv index           # 打印路由索引
myv search <query>  # 搜索 Markdown 笔记
myv sync            # 拉取后推送，带安全检查
```

使用 `--lang en` 或 `--lang zh-CN` 可以指定 CLI 输出语言：

```bash
myv doctor --lang zh-CN
CONTEXTVAULT_LANG=zh-CN myv lint
```

Windows PowerShell 安装后的命令同样是 `myv`；如果安装目录还没加入 `PATH`，可以这样运行：

```powershell
& "$HOME\.contextvault\bin\myv.cmd" status
```

## 开发

修改脚本前后可以跑 smoke test：

```bash
test/smoke.sh
```

如果当前机器安装了 PowerShell，smoke test 也会检查 Windows 脚本。

## 原则

- 根目录文件要短，而且高信息密度。
- 当前事实放在 `项目/`、`决策/`、`工作流/`、`人物/` 和 `TODO.md` 里。
- `日志/` 用来保留历史痕迹，不作为默认上下文。
- 不要保存 secrets、token、凭证、私钥或敏感个人信息。
- 优先更新已有笔记，不要轻易制造重复文件。
- 写入记忆时，跟随用户或既有笔记的主要语言。
- 有意义的记忆更新应该提交到 Git。

## 许可证

MIT
