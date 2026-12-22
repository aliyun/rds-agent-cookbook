# RDS AI 平台 Cookbook｜用千问办公做销售复盘，从 MySQL 到在线看板

**订单量只少了 2.7%，为什么销售额却少了 63.5%？**

这是 AdventureWorks2019 样例库里，2014 年 5 月与 4 月对比时出现的问题。先别急着给销售团队下结论。把订单按下单渠道拆开，会看到另一面：**线上销售额反而增长了 5.65%**。这份 Cookbook 带你在千问办公中通过 RDS Agent Toolkit（ATK）调用云端销售分析助手，把问题问到底，再把同一份报告做成能搜索、筛选的网页。

> **复现范围**：仓库提供操作指南、对话提示词和只读对账 SQL，不包含数据库转储或已部署的看板。示例数字按 UTC 对[指定版本的外部数据集](datasets/adventureworks2019-mysql/README.md)做了[离线复算](docs/showcase.md)。云端建模、Agent 运行和应用部署尚未完成端到端验收，请先检查[环境兼容性](docs/capability-matrix.md)。

## 先选你的起点

- **已有销售分析助手**：在自己的电脑上完成 [ATK 接入](docs/walkthrough/02-install-atk.md) 和 [OAuth 登录](prompts/authentication.md)，从 [05 的第一句话](prompts/05-analyze-and-report.md) 开始。无需知道表名或填写内部 ID。
- **第一次搭建**：平台管理员先看[环境、费用与权限](docs/prerequisites.md)，完成 01–04，再把助手交给业务人员。一个人也可以分两次会话走完，第二次用业务用户的权限。
- **只想核对案例**：先看[四次追问与数字对照](docs/showcase.md)。已有样例 MySQL 库时，可直接运行[只读对账 SQL](validation/sql/sales-review.sql)，不需要平台账号。

## 平台管理员：让助手知道什么算一笔销售

| 顺序 | 要做的事 | 交给下一步 | 千问提示词 |
|---|---|---|---|
| [01 准备数据](docs/walkthrough/01-prepare-data.md) | 自行获取 AdventureWorks2019 的 MySQL 移植版，导入 RDS MySQL | 核对订单、明细和日期范围 | [准备测试库](prompts/01-prepare-data.md) |
| [02 接入工具](docs/walkthrough/02-install-atk.md) | 安装 ATK，确认千问能调用 CLI 和 Skills | 实际版本、用户身份和权限 | [安装](prompts/02-install-atk.md) · [登录](prompts/authentication.md) |
| [03 接入与建模](docs/walkthrough/03-model-sales-ontology.md) | 在 One Console 工作台确认数据源，通过 `rds-ontology` 建立销售本体 | 能查到数据的订单、区域、产品关系与指标口径 | [建模](prompts/03-model-sales-ontology.md) |
| [04 发布助手](docs/walkthrough/04-create-agent.md) | 绑定本体和查询能力，审阅版本、发布并试问 | 助手名称、可用范围、版本和试运行证据 | [创建与交接](prompts/04-create-agent.md) |

## 业务人员：从月度趋势追到下单渠道

在千问办公中发起第一次对话：

> 请用 AdventureWorks 销售分析助手做一次经营复盘。先画出月度销售额、订单量和客单价的趋势，标出不能直接比较的月份。选一个值得追问的月份，告诉我你为什么选它。

**[05 沿着结果追问](docs/walkthrough/05-analyze-and-report.md)** · [复制分轮提示词](prompts/05-analyze-and-report.md)

从全局找变化，按区域和类别拆开，再看 Southwest 的具体产品。最后回到全局检查渠道，区分“哪些记录发生了变化”和“业务上为什么会这样”。拿到图文报告、图表和可对账的数据。

**[06 把报告做成看板](docs/walkthrough/06-publish-web-app.md)** · [复制看板提示词](prompts/06-publish-web-app.md)

在同一对话里先看布局，再确认访问对象。Supabase 保存核验过的结果，Edge Function 提供网页。切到 Southwest、筛选 Bikes、搜索产品名，检查页面与报告是否一致。

**[可选：把追问变成评测题](docs/walkthrough/07-evaluate-and-improve.md)**

管理员用相同的问题比较不同版本，复核改进建议，再决定是否发布。不要把参考答案提前写进助手指令。

## 操作边界与资料

千问办公负责对话，ATK 的 Skills 指导操作、CLI 执行调用，云端 Agent Runtime 在沙箱里完成分析。MySQL 保留业务数据，知识图谱（KG）描述业务含义与关联。看板只读取本次结果，不实时重跑 Agent。详见[架构与指标](docs/architecture.md)。

- 普通业务显式使用 [user + OAuth](docs/authentication.md)。`auto` 可能优先使用服务密钥；管理操作、任务、写入、部署和[清理](docs/cleanup.md)分别确认目标和范围。凭据不进对话，原始记录留在被忽略的 `local/`。
- [验收清单](validation/acceptance.md) · [排障](docs/troubleshooting.md) · [路线图](docs/roadmap.md)
- [数据集获取与校验](datasets/adventureworks2019-mysql/README.md) · [参考产物](artifacts/README.md) · [看板范围](apps/sales-dashboard/README.md)

## 参与贡献

欢迎反馈复现问题、改进教程和补充对账示例。请阅读[贡献指南](CONTRIBUTING.md)和[行为准则](CODE_OF_CONDUCT.md)。涉及凭据或非公开数据的问题，请按[安全说明](SECURITY.md)私下报告。

## 许可证

本项目的原创文档、提示词和 SQL 示例按 [Apache License 2.0](LICENSE) 提供。AdventureWorks 数据及其 MySQL 移植版、千问办公、ATK 和云服务分别适用各自的许可或服务条款。本项目不授予这些第三方内容的再分发权。
