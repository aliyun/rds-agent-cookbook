# 环境与版本兼容性清单

这是一份复现前的检查清单，不是产品支持版本列表。不同发布包、实例版本和账号权限可能提供不同能力。请记录实际使用的版本，不要只记录 `latest`。业务人员已有可用助手时，只需检查桌面接入、用户身份和助手权限。

| 步骤 | 需要确认 | 不满足时怎么办 |
|---|---|---|
| [01 样例库](walkthrough/01-prepare-data.md) | MySQL 8 环境能执行[对账 SQL](../validation/sql/sales-review.sql)，六表映射和 UTC 日期边界正确 | 先核对移植版本、表名前缀和会话时区 |
| [02 千问办公与 ATK](walkthrough/02-install-atk.md) | 核对安装包 SHA256、CLI 与 Skills 版本；千问实际进程能调用目标 `rds-atk` | 检查包内 `INSTALL.md`、PATH 和技能加载位置 |
| [用户身份](authentication.md) | 安装版本支持 `auth login --oauth`；`auth status` 显示用户模式就绪，获准的只读操作成功 | 分别检查客户端注册、用户会话及资源授权，不切换服务身份 |
| [03 MySQL 数据源](walkthrough/03-model-sales-ontology.md) | 实例提供 MySQL 连接能力，平台能访问限定表，查询配置已生效，资源可用于建模 | 核对平台网络、只读账号和资源选择；不要仅凭连接测试判定建模可用 |
| [03 销售本体](walkthrough/03-model-sales-ontology.md) | 当前 `rds-ontology` 与目标实例均支持所选数据源；模型应用后能按授权试查真实数据 | 区分模型注册、数据导入和源查询；不自动迁库 |
| [04 云端助手](walkthrough/04-create-agent.md) | `rds-agent` 能访问指定本体、版本及查询能力；用户试问命中正确数据集 | 请管理员检查版本绑定、发布状态和使用权限 |
| [05 分析运行](walkthrough/05-analyze-and-report.md) | 可查看云端任务终态、报告和配套数据，并与独立基准核对 | 先查原任务；不要把已受理或桌面回答当作云端报告 |
| [06 看板](walkthrough/06-publish-web-app.md) | `rds-supabase` 和 `rds-edge-function` 可用，具备获准的写入和部署权限 | 可先交付报告；发布前单独检查数据访问策略与页面路径 |
| [07 可选评测](walkthrough/07-evaluate-and-improve.md) | 当前版本支持日常评测，评测集、目标版本、预算和权限已确认 | 保留人工复核清单，不将其标为平台评测结果 |

复现遇到问题时，参阅[排障](troubleshooting.md)。要分享结果，请按[验收清单](../validation/acceptance.md)记录经脱敏的环境、步骤和结论。
