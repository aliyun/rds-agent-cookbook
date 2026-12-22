# 开始前需要准备什么

**如果管理员已经交付销售分析助手**，你只需要千问办公、ATK、目标实例的用户账号和助手使用权限。从[安装与接入](walkthrough/02-install-atk.md)开始，不需要准备 MySQL 导入账号或服务密钥。

## 首次搭建

| 环境 | 准备事项 |
|---|---|
| 本地电脑 | 千问办公、可访问的项目工作目录，以及按发布包 `INSTALL.md` 安装的 ATK |
| 示例数据 | 自行取得[有权使用的 MySQL 移植版](../datasets/adventureworks2019-mysql/README.md)，或使用已有兼容库。导入时需 MySQL 客户端；解压 `.7z` 时需 7-Zip |
| RDS MySQL | 独立测试库、导入所需空间、导入账号和平台查询专用的只读账号 |
| RDS AI 平台 | 确认测试实例、地域和版本，检查知识图谱、Agent Runtime 与用户登录能力；发布看板时另需 Supabase 和 Edge Function |
| 网络 | 分别确认本机到 MySQL、ATK 到实例网关、平台到 MySQL 的网络路径。只允许必要的来源访问 |

先确认允许读取的库、表和字段，以及哪些数据可以交给模型处理。数据源检查、模型调用、沙箱任务、存储和部署可能涉及数据披露或费用。开始前明确授权、预算和资源保留计划，完成后按[清理说明](cleanup.md)处理。

## 安装与登录

按[步骤 02](walkthrough/02-install-atk.md)校验安装包，记录实际版本和 SHA256，并检查千问办公能否加载对应 CLI 和 Skills。终端中可以运行不代表桌面应用已继承相同环境。

普通业务使用 [user + OAuth](authentication.md)。确认用户登录、会话就绪和最小业务读权限后，再继续建模或复盘。不同环境的检查点见[兼容性清单](capability-matrix.md)。

## 配置分层

- **MySQL 导入**：[`.env.example`](../.env.example) 仅是可选的配置模板。命令行示例不会自动加载 `.env`；密码用交互提示输入，不要把配置文件当作脚本执行。
- **KG / Agent 用户身份**：配置网关根地址 `RDS_AI_URL`、`RDS_AI_ANON_KEY` 和用户会话，显式指定 `RDS_AI_AUTH_MODE=user`。
- **管理操作**：确需服务身份且另行获批时，在可信环境中单独配置 `RDS_AI_AUTH_MODE=service` 与所需的 `RDS_AI_KG_API_KEY` 或 `RDS_AI_SERVICE_KEY`，不要向业务人员分发服务密钥。
- **Edge 与看板**：按所用版本配置 `RDS_AI_URL` 和 `RDS_AI_ANON_KEY`。浏览器只使用可公开的客户端配置与应用用户会话；用行级安全策略（RLS）或后端鉴权控制数据访问。

特权凭据不得写入提示词、云端 Agent、沙箱、函数、客户端或参考产物。遇到疑似泄露时，请按[安全说明](../SECURITY.md)处理。
