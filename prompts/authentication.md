# user 模式与 OAuth 登录提示词

使用前确认目标实例与登录授权，不提供密钥或令牌。

```text
我要在千问办公通过 ATK 以用户身份使用 RDS AI。
目标实例：<明确的测试实例>。
先核实安装发布版的 auth login/status 帮助及 OAuth 前提，确认 CLI 子进程实际使用 RDS_AI_AUTH_MODE=user，而不是 auto 或 service。
只报告变量配置状态，不输出值，不读取或复制原始会话文件。
经我确认后发起 rds-atk auth login --oauth，由我在浏览器完成登录与授权。
若需要创建 OAuth 客户端、额外配置或授权，先说明，不自动创建。
登录后检查 configured_mode/effective_mode/ready 和登录方式，脱敏报告；不要把退出码 0 或登录成功当业务权限验收。
登录不授权业务调用。经我另行确认范围后，再做一个最小只读验证。
如果 user 登录、会话刷新或业务权限失败，不切换 service，不用 service key 绕过，不自动重新登录。
```

service 管理操作必须单独说明目标、必要权限与影响并取得授权，且明确记录“service 证据”，不能当作上述 user/OAuth 验收结果。
