-- MySQL 8。连接已导入样例的库，用独立只读会话执行。仅改变本会话的时区。
SET SESSION time_zone = '+00:00';

-- 1. 先看全量覆盖与状态，再决定可比期间。样例中 5 表示已发货。
SELECT Status, MIN(OrderDate) AS first_order, MAX(OrderDate) AS last_order,
       COUNT(*) AS header_rows, COUNT(DISTINCT SalesOrderID) AS order_count,
       COUNT(DISTINCT DATE_FORMAT(OrderDate, '%Y-%m')) AS months_seen
FROM Sales_SalesOrderHeader GROUP BY Status;

SELECT COUNT(*) AS detail_rows, COUNT(DISTINCT SalesOrderDetailID) AS distinct_lines
FROM Sales_SalesOrderDetail;

-- 2. 月度趋势。保留首尾月以便检查，不直接拿来做环比。
SELECT DATE_FORMAT(OrderDate, '%Y-%m') AS ym, COUNT(*) AS order_count,
       SUM(SubTotal) AS sales, ROUND(SUM(SubTotal) / COUNT(*), 2) AS avg_order
FROM Sales_SalesOrderHeader WHERE Status = 5 GROUP BY ym ORDER BY ym;

-- 3. 两条独立的订单头拆分。没有订单的渠道不会产生分组行。
SELECT DATE_FORMAT(OrderDate, '%Y-%m') AS ym, OnlineOrderFlag,
       COUNT(*) AS order_count, SUM(SubTotal) AS sales
FROM Sales_SalesOrderHeader
WHERE Status = 5 AND OrderDate >= '2014-04-01' AND OrderDate < '2014-06-01'
GROUP BY ym, OnlineOrderFlag ORDER BY ym, OnlineOrderFlag;

SELECT h.TerritoryID, t.Name AS territory,
       SUM(CASE WHEN h.OrderDate < '2014-05-01' THEN h.SubTotal ELSE 0 END) AS apr_sales,
       SUM(CASE WHEN h.OrderDate >= '2014-05-01' THEN h.SubTotal ELSE 0 END) AS may_sales,
       SUM(CASE WHEN h.OrderDate < '2014-05-01' THEN -h.SubTotal ELSE h.SubTotal END) AS delta
FROM Sales_SalesOrderHeader h
LEFT JOIN Sales_SalesTerritory t ON t.TerritoryID = h.TerritoryID
WHERE h.Status = 5 AND h.OrderDate >= '2014-04-01' AND h.OrderDate < '2014-06-01'
GROUP BY h.TerritoryID, t.Name ORDER BY delta, h.TerritoryID;

-- 4. 先把明细合到每单，再对账。分别检查没有明细的订单与无头明细。
WITH per_order AS (
    SELECT SalesOrderID, SUM(LineTotal) AS amount
    FROM Sales_SalesOrderDetail GROUP BY SalesOrderID
)
SELECT DATE_FORMAT(h.OrderDate, '%Y-%m') AS ym,
       COUNT(*) - COUNT(d.SalesOrderID) AS missing_detail,
       SUM(d.amount) - SUM(h.SubTotal) AS detail_minus_header
FROM Sales_SalesOrderHeader h LEFT JOIN per_order d ON d.SalesOrderID = h.SalesOrderID
WHERE h.Status = 5 AND h.OrderDate >= '2014-04-01' AND h.OrderDate < '2014-06-01'
GROUP BY ym ORDER BY ym;

SELECT COUNT(*) AS orphan_lines FROM Sales_SalesOrderDetail d
LEFT JOIN Sales_SalesOrderHeader h ON h.SalesOrderID = d.SalesOrderID
WHERE h.SalesOrderID IS NULL;

-- 5. 按两期键的并集对齐。缺月保留 NULL，核实覆盖完整后才将无订单项视为零。
-- 同一个商品出现在不同范围，不要跨范围相加。
WITH sales_lines AS (
    SELECT DATE_FORMAT(h.OrderDate, '%Y-%m') AS ym, t.Name AS territory,
           c.ProductCategoryID, c.Name AS category, d.ProductID, p.Name AS product,
           d.OrderQty, d.LineTotal
    FROM Sales_SalesOrderHeader h
    JOIN Sales_SalesOrderDetail d ON d.SalesOrderID = h.SalesOrderID
    LEFT JOIN Sales_SalesTerritory t ON t.TerritoryID = h.TerritoryID
    LEFT JOIN Production_Product p ON p.ProductID = d.ProductID
    LEFT JOIN Production_ProductSubcategory s ON s.ProductSubcategoryID = p.ProductSubcategoryID
    LEFT JOIN Production_ProductCategory c ON c.ProductCategoryID = s.ProductCategoryID
    WHERE h.Status = 5 AND h.OrderDate >= '2014-04-01' AND h.OrderDate < '2014-06-01'
), by_scope AS (
    SELECT ym, 'all_categories' AS scope_name, ProductCategoryID, category,
           NULL AS ProductID, NULL AS product, OrderQty, LineTotal
    FROM sales_lines
    UNION ALL
    SELECT ym, 'all_products', ProductCategoryID, category, ProductID, product, OrderQty, LineTotal
    FROM sales_lines
    UNION ALL
    SELECT ym, territory, ProductCategoryID, category, ProductID, product, OrderQty, LineTotal
    FROM sales_lines WHERE territory IN ('Southwest', 'Canada', 'Northwest', 'United Kingdom')
)
SELECT scope_name, ProductCategoryID, category, ProductID, product,
       SUM(CASE WHEN ym = '2014-04' THEN OrderQty END) AS apr_units,
       SUM(CASE WHEN ym = '2014-05' THEN OrderQty END) AS may_units,
       SUM(CASE WHEN ym = '2014-04' THEN LineTotal END) AS apr_sales,
       SUM(CASE WHEN ym = '2014-05' THEN LineTotal END) AS may_sales
FROM by_scope GROUP BY scope_name, ProductCategoryID, category, ProductID, product
ORDER BY scope_name, ProductCategoryID, ProductID;
