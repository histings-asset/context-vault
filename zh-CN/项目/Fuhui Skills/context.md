# Fuhui Skills 背景与边界

## 目标

将富惠美元商城的商品发现、用户登录、下单、订单查询和支付结果通知能力封装成 Visa Agent 可调用的远程 MCP 服务。

## 边界

- Visa 侧是 MCP Client；Fuhui Skills 是运行在富惠侧或受控服务器上的 MCP Server。
- MCP 服务端集中处理富惠协议字段、加密签名、密钥、Schema 映射、错误归一化、日志脱敏、幂等和会话。
- Visa 卡 Token、DTVV、Mandate 和扣款不进入当前 MCP。
- 工具 Schema 以目标环境 `tools/list` 为实时合同。
- 当前工具：`auth_user`、`list_categories`、`search_products`、`get_product`、`create_order`、`get_order`、`list_orders`、`notify_payment`。

## 部署事实

- 2026-07-22 国内测试服务可通过 `https://skills.agdpay.com/mcp` 访问。
- 当前是 Docker 单实例和 Mock 数据，不是富惠测试或生产环境。
- 域名与服务名称分离：域名继续使用 `skills.agdpay.com`，对外服务名称统一为 Fuhui Skills。
