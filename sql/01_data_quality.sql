-- Row counts per channel
SELECT 'Online' AS channel, COUNT(*) AS order_lines, COUNT(DISTINCT order_number) AS orders,
       MIN(order_date) AS first_date, MAX(order_date) AS last_date FROM internet_sales
UNION ALL
SELECT 'Reseller', COUNT(*), COUNT(DISTINCT order_number), MIN(order_date), MAX(order_date) FROM reseller_sales;
-- Duplicate order lines (expect none)
SELECT order_number, line_number, COUNT(*) AS copies FROM reseller_sales
GROUP BY order_number, line_number HAVING COUNT(*) > 1;
-- Sales lines with no matching product (expect 0)
SELECT COUNT(*) AS orphan_lines FROM reseller_sales s
LEFT JOIN products p ON p.product_key = s.product_key WHERE p.product_key IS NULL;
