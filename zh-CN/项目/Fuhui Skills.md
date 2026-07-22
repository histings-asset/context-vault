# Fuhui Skills

把富惠美元商城能力通过远程 MCP 提供给 Visa Agent。

## 工作位置

- 仓库：`/Users/histings/Documents/skill-pay`
- 测试 Endpoint：`https://skills.agdpay.com/mcp`

## 当前状态

- 2026-07-22：国内上海测试服务器已部署远程 MCP，HTTPS、健康检查和 8 个工具发现已验证。
- 对外显示名称为 `Fuhui Skills`，MCP 服务标识为 `fuhui-skills`。
- 当前仍为 `Sandbox + Mock`，尚未连接富惠测试接口。
- 当前 Endpoint 尚未配置 Visa 独立调用方鉴权，只适合受控的协议连通性测试。

## 关键事实

- Visa 作为远程 MCP Client，只登记 Endpoint 并调用工具，不安装本服务，也不需要源码。
- 支付扣款不通过当前 MCP；流程为 `create_order → Visa 支付 → notify_payment → get_order`。
- 当前服务提供 8 个工具，不提供 `pay_order`。
- 富惠 CentOS 7 / glibc 2.17 不适合直接运行 Node.js 24；优先使用离线 Docker 镜像，或换用兼容主机。
- 内部 `skill-pay`、`SKILLPAY_*` 等部署标识继续保留，避免破坏升级和回滚。

## 阻塞项

- 富惠测试环境地址、渠道参数、来源类型、AES 密钥和支付结果通知地址尚未提供。
- Visa 独立网关鉴权、出口 IP、超时和并发要求尚未确认。
- 单实例进程内状态不能跨重启恢复，生产前需要明确持久化方案。

## 子文档

- [背景与边界](Fuhui%20Skills/context.md)
- [决策](Fuhui%20Skills/decisions.md)
- [进展](Fuhui%20Skills/progress.md)
- [待办](Fuhui%20Skills/todos.md)
