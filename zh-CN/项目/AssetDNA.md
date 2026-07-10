# AssetDNA

> 更新日期：2026-07-10

第三方支付资产单元与人行非现场监管报表项目。当前目标是把外部文件逐笔沉淀为 PostgreSQL 资产/监管事实，再生成到 MySQL 的 T01-T49 物理报表表。

- 仓库：`/Users/histings/Documents/AssetDNA/AssetDNA-V5`
- 当前代码基线：`78b70ba`
- 项目内新会话入口：`docs/HANDOFF-人行非现场监管报表.md`
- GitHub：`histings-asset/assetdna-v5`，private
- 当前状态：表结构和查询面已完成，数据生产链路待闭环
- 当前首要任务：外部导入执行器、结算/清算/D0 编排、T11-T21 报表生成

## 子文档

- [背景与边界](AssetDNA/context.md)
- [关键决策](AssetDNA/decisions.md)
- [当前进展](AssetDNA/progress.md)
- [待办顺序](AssetDNA/todos.md)
- [易错点](AssetDNA/pitfalls.md)
