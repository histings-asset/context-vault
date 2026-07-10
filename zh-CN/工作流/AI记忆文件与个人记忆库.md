# AI 记忆文件与个人记忆库

> 更新日期：2026-07-10

这份笔记记录当前机器上两套长期记忆入口：Codex 内置记忆文件，以及用户个人 Markdown Git 记忆库。

## Codex 内置记忆

- 总览文件：`/Users/histings/.codex/memories/memory_summary.md`
- 检索注册表：`/Users/histings/.codex/memories/MEMORY.md`
- 追加式更新目录：`/Users/histings/.codex/memories/extensions/ad_hoc/notes/`
- 更新规则：只有用户明确要求时才写入 Codex 内置记忆；写入时新增一条 `extensions/ad_hoc/notes/` 下的说明文件，不直接编辑 `memory_summary.md` 或 `MEMORY.md`。

## 个人记忆库

- 技能入口：`/Users/histings/.codex/skills/mymemory/SKILL.md`
- Vault 路径：`/Users/histings/Library/Mobile Documents/com~apple~CloudDocs/testMemory/mymemory-vault`
- 推荐定位命令：`myv path`
- 默认语言规则：用户中文请求写入 `zh-CN/`；英文公共模板或英文上下文写入 `en/`。
- 读取流程：先读根目录 `AGENTS.md`，选择语言树后读该树的 `AGENTS.md`、`INDEX.md`、`TODO.md`，再只读取任务相关文件。
- 写入规则：优先更新已有文件；项目细节写 `项目/`，可复用流程写 `工作流/`，跨项目决策写 `决策/`，人物偏好写 `人物/`，暂无法归属但有价值的内容写 `收件箱/`。
- 安全边界：不保存 secrets、凭据、敏感个人数据、未确认猜测或没有未来价值的闲聊。
- Git 规则：有意义的 vault 变更要提交；只有用户明确要求时才 push。
