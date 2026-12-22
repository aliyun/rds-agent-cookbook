# ATK 身份模式与 OAuth 登录

先确认千问办公实际调用的 ATK 版本和目标实例支持以下登录方式。登录只建立会话，访问助手和数据仍需相应权限。

## 用户身份与服务身份不能混为一谈

本 cookbook 的普通业务使用优先展示 **user + OAuth**；需要管理权限的步骤单独标注身份、权限与授权范围，不承诺 user 能完成所有建模/发布操作。

| 模式 | 身份与配置 | Cookbook 用途 |
|---|---|---|
| `user` | `RDS_AI_AUTH_MODE=user`；anon key + 可用用户会话，业务请求使用用户 Bearer | 主线用户操作；按用户权限访问 KG/Agent 等，不能回退到 service |
| `service` | `RDS_AI_AUTH_MODE=service`；KG/service key；忽略用户会话 | 单独获批的可信操作者/管理员操作；不是 OAuth 用户权限证明 |
| `auto`（默认） | 有 service key 时优先 service，即使已登录；否则使用 anon + 会话，无会话可能是匿名 | 不作为身份验收基准；必须检查实际 effective_mode |

以上模式作用于 KG/Agent/workflow/evaluation-set/task-runtime 及共享策略的 MCP。Edge 使用自身 anon key 配置，不读取该登录会话；admin/sandbox/meta 也不能据此当成 user 模式。浏览器应用的 Supabase 用户认证与 ATK 操作者会话分别配置。

**不要只执行 OAuth 登录，然后保留 auto 并宣称操作已在 user 下完成。** user 失败不允许自动改 service、混用 service apikey 与用户 Bearer，或以成功 HTTP 状态代替权限验证。

## 以用户身份登录

1. 安装发布包，按 `INSTALL.md` 与 `rds-atk auth login --help` 核实新版本选项。
2. 确认目标实例网关 `RDS_AI_URL`、anon key、OAuth 服务能力及用户账户。凭据只在可信操作者环境配置，不粘贴进提示词。
3. 显式配置业务模式，检查本地状态：

   ```bash
   export RDS_AI_AUTH_MODE=user
   rds-atk auth status
   ```

4. 用户批准后发起浏览器登录：

   ```bash
   rds-atk auth login --oauth
   ```

   用户在浏览器中完成账号登录与授权同意。OAuth 采用授权码 + S256 PKCE，本机 loopback 回调；不要求把用户密码、client secret、令牌或授权码交给 Agent。
5. 再读取 `auth status`，检查 `configured_mode`、`effective_mode`、`ready` 与会话登录方式；仅留脱敏摘要。`status` 是本地检查，可能 not-ready 仍退出 0，不能仅看退出码。
6. 经单独授权对指定资源做最小业务读，确认目标实例接受 OAuth token 且按用户权限工作。登录、刷新成功不代表 KG/Agent API 或所有权限均已验收。

若需指定 client-id 或 redirect-uri，请向实例管理员确认已注册的客户端和回调地址。不要假定安装 ATK 会自动注册客户端；新建持久客户端需单独授权。离机授权服务需 HTTPS；回调在发起 CLI 的本机浏览器完成，不任意更换 URI。GUI 子进程必须继承与终端相同的模式和必要配置。

## service 路径单独说明

确有管理任务时，先解释目标、权限和影响，再在可信操作者进程中显式选择 service。service key 不进入千问提示词、Agent 草稿/任务、沙箱、Edge、浏览器或公开产物。

每次记录所用身份与实际权限。user 被拒绝时先定位用户权限、token 校验、版本或资源限制；只有用户另行授权管理操作，才可单独走 service 路径，且该结果不能作为 user 验收证据。

## 会话与恢复边界

- OAuth refresh/session 失败不应静默回退 service；业务 401 不当作自动重新登录或换身份的理由。
- `auth logout` 涉及会话变更，另行确认；本地删除成功不证明远端 grant、浏览器登录或已发 access token 即时失效。
- ATK 用户 OAuth 不等于 MySQL 连接账号，也不等于数据源连接器自己的 OAuth 授权。
- 原始会话/token、授权 URL 和账号信息不入库；公开报告仅保留模式、结果与脱敏证据。

配套：[安装步骤](walkthrough/02-install-atk.md)、[登录提示词](../prompts/authentication.md)、[验收标准](../validation/acceptance.md)。
