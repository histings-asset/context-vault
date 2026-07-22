# 项目

保存活跃或周期性项目的上下文。

## 当前项目

- [AssetDNA](AssetDNA.md) - 支付资产单元与人行非现场监管报表
- [Fuhui Skills](Fuhui%20Skills.md) - 富惠美元商城面向 Visa Agent 的远程 MCP 服务

## 标准项目骨架

项目从创建开始就使用固定骨架，不等文件变长后再被动拆分。

```text
项目/<project>.md              项目入口和当前状态
项目/<project>/context.md      背景、目标、边界
项目/<project>/decisions.md    项目内决策
项目/<project>/progress.md     阶段进展和当前状态变化
项目/<project>/todos.md        项目专属待办
项目/<project>/references.md   资料、链接、来源
项目/<project>/pitfalls.md     坑、约定、易错点
项目/<project>/archive.md      过期但仍需保留的内容
```

小项目不必立刻填满所有文件，但职责从一开始就固定。

## 项目入口应该包含

- 一句话目的
- 仓库或工作目录
- 当前状态
- 关键事实
- 关键决策链接
- 阻塞项
- 下一步行动
- 子文档链接

项目入口永远保持短。细节写入项目子目录。
