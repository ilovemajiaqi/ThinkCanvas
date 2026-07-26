# 安全策略

## 报告漏洞

请不要在公开 Issue 里披露安全问题。请直接联系维护者：

- GitHub Security Advisory（仓库 → Security → Advisories → Report a vulnerability）

## 说明

ThinkCanvas 是**本地优先**应用：

- 对话与笔记存放在本机 SQLite，不上传服务器
- 模型调用使用你填写的 API Key（保存在设备安全存储中）
- 若使用自托管后端，请自行保证服务安全

不要在 Issue 中粘贴 API Key 或任何敏感数据。
