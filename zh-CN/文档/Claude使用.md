# 在 Claude 中使用 ContextVault

这份文档说明两种场景：Claude Code 已经安装 ContextVault；以及老的 Claude 会话还不知道 ContextVault、也不认识 `myv` 命令。

## 第一次配置 Claude Code

安装 ContextVault：

```bash
~/Documents/context-vault/bin/install-contextvault
```

验证：

```bash
myv doctor
myv lint
```

在 Claude Code 里说：

```text
Use ContextVault.
```

如果要把当前对话里的长期价值写回记忆库，可以说：

```text
/remember 记录本轮对话里的项目决策和下一步
```

Claude 应该用 `myv path` 找到 vault，先读 `AGENTS.md`，再读 `INDEX.md`，然后只读取和当前任务相关的笔记。

## 开启一个新的 Claude 会话

做项目时，可以在开头使用这段提示词：

```text
Use ContextVault for this project.

First read AGENTS.md, INDEX.md, and TODO.md. Then read only notes relevant to the current task. Before making changes, summarize what you found and what you will update. At the end, write back durable project state, decisions, follow-ups, and useful workflow changes, then commit meaningful vault changes.
```

如果希望中文写入：

```text
Use ContextVault for this project. Please read and write memory in Chinese unless an existing note is primarily English.
```

## 迁移老 Claude 会话

老会话可能不知道 `myv`、不知道已安装的 skill，也不知道 vault 路径。这时不要指望它自动发现，直接把 vault 路径和提炼规则贴进去。

先在终端里拿到 vault 路径：

```bash
myv path
```

然后把下面这段贴到老 Claude 会话里：

```text
I have a ContextVault memory vault at:

/path/to/context-vault

Please extract durable memory from this session and write it into that vault.

Read:
1. AGENTS.md
2. INDEX.md
3. TODO.md
4. Only task-relevant files after that

Extract only:
- stable facts
- decisions and rationale
- user/team preferences
- project state
- follow-up actions
- reusable workflows
- useful source links

Do not store:
- secrets, tokens, API keys, passwords, private keys
- sensitive personal data
- casual chat
- unconfirmed guesses presented as facts
- temporary task chatter with no future value

Prefer updating existing project, decision, people, workflow, or reference notes. If no clear home exists, write a dated item to 收件箱/README.md.

Update TODO.md if there are durable follow-up actions.
Commit meaningful memory changes.
End by summarizing which files changed and why.
```

把 `/path/to/context-vault` 替换成 `myv path` 输出的真实路径。

## 如果老会话不能直接编辑文件

有些 Claude 界面只能总结，不能访问本地文件。这时先让它生成“迁移包”：

```text
Please extract a ContextVault migration packet from this session.

Return only durable memory, grouped as:
- Project facts
- Decisions
- Preferences
- Follow-ups
- Workflow improvements
- Useful links
- Suggested target files

Do not include secrets, credentials, sensitive personal data, casual chat, or guesses.
```

然后打开新的 Claude Code 或 Codex 会话，贴入：

```text
Use ContextVault.

Please import this migration packet into the vault. Read AGENTS.md and INDEX.md first. Update existing notes where possible, use 收件箱/README.md only when no clear home exists, update TODO.md for durable follow-ups, and commit meaningful changes.

[paste migration packet here]
```

## Claude 应该写到哪里

按这个规则路由：

| 记忆类型 | 目标位置 |
| --- | --- |
| 活跃项目状态 | `项目/<project>.md` |
| 项目详细历史 | `项目/<project>/` |
| 跨项目决策 | `决策/` |
| 人物偏好 | `人物/` |
| 可复用流程 | `工作流/` |
| 来源笔记和研究 | `资料/` |
| 暂时不确定归属 | `收件箱/README.md` |
| 历史痕迹 | `日志/` |

少用 `收件箱/README.md`。它是中转站，不是长期存放处。

## 导入后检查

运行：

```bash
myv lint
myv doctor
git status --short
```

理想结果：

- `myv lint` 没有重要警告。
- `myv doctor` 能找到核心文件，只对你有意保留的设置给出提醒。
- Git 里有一个小而清楚的记忆更新提交。

## 好的记忆写入习惯

- 当前事实要短，而且容易扫读。
- 优先保存“决策 + 理由”，不要保存整段聊天记录。
- 有用的链接和日期要保留。
- 跟随用户或既有笔记的主要语言。
- 不要为了统一语言而强行翻译旧记忆。
- 长历史应该摘要或归档，不要默认加载。
