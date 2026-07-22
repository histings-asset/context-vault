# Fuhui Skills 待办

- [ ] 获取富惠测试环境地址、渠道 ID、来源类型、AES 密钥和支付结果通知地址。
- [ ] 将测试服务切换为 `CATALOG_ADAPTER=fuhui` 并验证完整链路。
- [ ] 配置 Visa 独立调用方鉴权，不占用商城用户 `Authorization` 请求头。
- [ ] 限制 `notify_payment` 只能由受信任系统调用。
- [ ] 与 Visa 确认出口 IP、客户端版本、超时、并发和验收窗口。
- [ ] 生产前解决单实例及进程内状态不可跨重启恢复的问题。
- [ ] 联调通过后重新生成正式 Deployment Kit 和 Source Package。
