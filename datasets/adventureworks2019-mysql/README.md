# AdventureWorks2019：获取并校验 MySQL 样例库

本案例使用 AdventureWorks2019 **OLTP 的社区 MySQL 移植版**，不是数据仓库版（DW）或精简版（LT）。仓库不附带数据库转储。如果已有符合下述结构的测试库，直接跳到第 3 步。

## 1. 自行获取数据

- [微软 AdventureWorks 示例数据库](https://learn.microsoft.com/sql/samples/adventureworks-install-configure)：了解原始样例及版本。SQL Server 的 `.bak` 文件不能直接导入 MySQL。
- [社区 MySQL 移植项目](https://github.com/vishal180618/OLTP-AdventureWorks2019-MySQL)：查看项目说明和适用条款，确认有权使用后自行获取 `AdventureWorks2019.7z`。不要用整个 GitHub 仓库的 ZIP 代替该文件做校验。

本项目未确认社区移植包的再分发许可。公开可下载不等于允许转载。请勿把数据包、解压后的 SQL 或原始明细提交到本仓库，也不要将其附在 Issue 或 PR 中。若无法确认使用权限，请使用已获授权的兼容测试库。

## 2. 校验并导入新测试库

在存放压缩包的目录中操作。以下是用于[案例复算](../../docs/showcase.md)的文件指纹，不能替代对来源和使用权限的核查。

```bash
shasum -a 256 AdventureWorks2019.7z
```

参考 SHA256：`a6cbf248b2dff492e2a8bbe271323a80af9ce1178b0c6b4703713f74a2312fef`。Linux 也可用 `sha256sum`。如不一致，先核对来源和版本，不要直接执行未知 SQL 或套用参考数字。

确认一致后，在空目录中解压，预留至少约 100 MB 的解压空间及额外的数据库空间：

```bash
7zz x AdventureWorks2019.7z
```

审阅 `AdventureWorks2019.sql` 的目标库、表定义和写入范围。以下命令仅用于新建的独立测试环境；替换主机和账号，按提示输入密码。已有同名库或建库报错时停止，不要继续导入。

```bash
mysql -h '<host>' -u '<admin>' -p -e 'CREATE DATABASE adventureworks2019 DEFAULT CHARSET utf8mb4'
```

确认新库为空、导入账号仅具备所需权限后执行：

```bash
mysql -h '<host>' -u '<import_user>' -p adventureworks2019 < AdventureWorks2019.sql
```

## 3. 确认数据适用于本教程

- 移植版把 SQL Server 的 schema 改为表名前缀，如 `Sales.SalesOrderHeader` 对应 `Sales_SalesOrderHeader`。本例只查询[销售相关六张表](../../docs/walkthrough/03-model-sales-ontology.md)，不需要原版视图、存储过程或触发器。
- 使用独立只读账号连接测试库，完整执行[对账 SQL](../../validation/sql/sales-review.sql)。参考样例有 31,465 张订单、121,317 行明细。按 UTC 读取 `OrderDate` 时，日期从 2011-05-30 到 2014-06-29。
- 如果使用其他授权版本，先核对表名、字段精度、日期范围与时区，再根据实际数据建立独立基准。不要为了匹配参考值修改源数据。

返回[步骤 01](../../docs/walkthrough/01-prepare-data.md)，准备平台只读访问范围。
