# 排障入口

下表列出常见检查点。排查时记录实际错误、版本、操作范围和恢复位置；公开反馈只提供脱敏摘要。

| 现象 | 先检查 | 不要做 |
|---|---|---|
| 千问找不到 ATK | GUI PATH、解释器、项目目录、安装来源 | 重复安装、打印凭据 |
| CLI 能用但 Skills 不生效 | 千问实际加载入口、复制版本 | 把 ATK 默认目录当成已验证目录 |
| OAuth 登录后仍是 service | auto 优先级、实际子进程 AUTH_MODE、effective_mode | 宣称已在 user 下操作 |
| auth status 退出 0 但不可调用 | ready、会话状态、anon key、目标 origin | 只看退出码判定已登录 |
| OAuth 登录成功，业务 API 401/403 | target token 校验、用户权限、版本和 scope | 自动换 service、自动重新登录 |
| latest 安装与旧环境不同 | 包哈希、INSTALL.md、实际版本、Skills/CLI 来源 | 混用不同版本的安装说明 |
| 本地 MySQL 可连，KG 不可连 | 平台网络/DNS/白名单、只读账号 | 默认开放全网 |
| candidate 未就绪 | 连接绑定、资源结构、生效查询配置及具体 reason | 直接创建 session 试错、假设 PG 中转 |
| 建模快照失效 | 连接 revision/token、结构与配置变化 | 静默替换绑定值 |
| apply 成功但没数据 | 区分类型、源查询和业务导入 | 制造图对象、绕过导入契约 |
| Agent freeze 失败 | ontology release/hash、query selection 和权限 | 跳过必要发布/评测门禁 |
| 任务受理后失败 | 实际 run 状态、Runtime 能力、版本契约 | 把受理或摘要当成功 |
| 4 月与 5 月的变化方向相反 | `OrderDate` 为 TIMESTAMP，核对数据库会话、KG 查询、图表按月分组是否统一为 UTC，见[对照](showcase.md) | 直接移动月份标签或硬编码结果 |
| 渠道拆分缺一行 | 取消产品和区域筛选，查权限、查询完整性、渠道枚举和两期总数 | 把查询失败填成零或断言停业 |
| 网页空白或资源 404 | Edge 函数前缀、资源路径、GET 与 MIME | 改成外部托管掩盖根因 |
| Supabase 数据为空/被拒绝 | 用户会话、RLS、查询范围 | 将 service key 放客户端 |
| 写入响应超时 | 读回目标状态与请求标识 | 盲重试、重复创建/部署 |

业务指标不一致时，依次核查时区、订单状态、币种、金额字段和头明细关联。请用[独立对账 SQL](../validation/sql/sales-review.sql)复核，不要按助手的回答反推预期。
