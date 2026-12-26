-- name: kpi
SELECT ROUND(SUM(sales),0) AS sales, ROUND(SUM(profit),0) AS profit,
  ROUND(100.0*SUM(profit)/SUM(sales),2) AS margin_pct,
  COUNT(DISTINCT order_number) AS orders FROM fact_sales;

-- name: channel
SELECT channel, ROUND(SUM(sales),0) AS sales, ROUND(SUM(profit),0) AS profit,
  ROUND(100.0*SUM(profit)/SUM(sales),2) AS margin_pct, COUNT(DISTINCT order_number) AS orders
FROM fact_sales GROUP BY channel;

-- name: yearly
SELECT substr(order_date,1,4) AS year, channel, ROUND(SUM(sales),0) AS sales,
  ROUND(SUM(profit),0) AS profit, COUNT(DISTINCT substr(order_date,6,2)) AS months_with_sales
FROM fact_sales GROUP BY 1,2 ORDER BY 1,2;

-- name: monthly
WITH m AS (SELECT substr(order_date,1,7) AS month, SUM(sales) AS sales, SUM(profit) AS profit
  FROM fact_sales GROUP BY 1)
SELECT m.month, ROUND(m.sales,2) AS sales, ROUND(m.profit,2) AS profit,
  ROUND(100.0*(m.sales/p.sales-1),1) AS yoy_growth_pct
FROM m LEFT JOIN m p ON p.month = (CAST(substr(m.month,1,4) AS INTEGER)-1) || substr(m.month,5)
ORDER BY m.month;

-- name: category_channel
SELECT category, channel, ROUND(SUM(sales),0) AS sales, ROUND(SUM(profit),0) AS profit,
  ROUND(100.0*SUM(profit)/SUM(sales),2) AS margin_pct
FROM fact_sales JOIN dim_product USING (product_key) GROUP BY 1,2 ORDER BY 1,2;

-- name: subcategory
SELECT category, subcategory, ROUND(SUM(sales),0) AS sales, ROUND(SUM(profit),0) AS profit,
  ROUND(100.0*SUM(profit)/SUM(sales),2) AS margin_pct
FROM fact_sales JOIN dim_product USING (product_key) GROUP BY 1,2 ORDER BY profit DESC;

-- name: territory
SELECT country, ROUND(SUM(sales),0) AS sales, ROUND(SUM(profit),0) AS profit,
  ROUND(100.0*SUM(profit)/SUM(sales),2) AS margin_pct
FROM fact_sales JOIN dim_territory USING (territory_key) GROUP BY 1 ORDER BY sales DESC;

-- name: business_type
SELECT business_type, ROUND(SUM(sales),0) AS sales, ROUND(SUM(profit),0) AS profit,
  ROUND(100.0*SUM(profit)/SUM(sales),2) AS margin_pct
FROM fact_sales JOIN dim_reseller USING (reseller_key) GROUP BY 1 ORDER BY sales DESC;

-- name: discount
SELECT CASE WHEN discount = 0 THEN 'No discount' ELSE 'Discounted' END AS discount_status,
  COUNT(*) AS order_lines, ROUND(SUM(sales),0) AS sales, ROUND(SUM(profit),0) AS profit,
  ROUND(100.0*SUM(profit)/SUM(sales),2) AS margin_pct
FROM fact_sales WHERE channel = 'Reseller' GROUP BY 1;

-- name: quota
WITH actual AS (
  SELECT f.employee_key, d.year, d.quarter, SUM(f.sales) AS sales
  FROM fact_sales f JOIN dim_date d ON d.date = f.order_date
  WHERE f.channel = 'Reseller' GROUP BY 1,2,3)
SELECT e.employee_name, ROUND(SUM(q.quota),0) AS quota, ROUND(SUM(COALESCE(a.sales,0)),0) AS actual,
  ROUND(100.0*SUM(COALESCE(a.sales,0))/SUM(q.quota),1) AS attainment_pct
FROM fact_quota q
JOIN dim_employee e USING (employee_key)
LEFT JOIN actual a ON a.employee_key = q.employee_key AND a.year = q.year AND a.quarter = q.quarter
GROUP BY q.employee_key, e.employee_name ORDER BY attainment_pct DESC;

-- name: rfm
WITH c AS (
  SELECT customer_key, julianday((SELECT MAX(order_date) FROM fact_sales)) - julianday(MAX(order_date)) AS recency,
    COUNT(DISTINCT order_number) AS frequency, SUM(sales) AS monetary
  FROM fact_sales WHERE channel = 'Online' GROUP BY customer_key),
s AS (SELECT *, NTILE(4) OVER (ORDER BY recency DESC) AS r, NTILE(4) OVER (ORDER BY monetary) AS m FROM c),
g AS (SELECT *, CASE WHEN r >= 3 AND m >= 3 THEN 'Recent high value'
                     WHEN r <= 2 AND m >= 3 THEN 'Lapsing high value'
                     WHEN r >= 3 THEN 'Recent lower value'
                     ELSE 'Lapsing lower value' END AS segment FROM s)
SELECT segment, COUNT(*) AS customers, ROUND(SUM(monetary),0) AS sales,
  ROUND(AVG(frequency),2) AS avg_orders FROM g GROUP BY segment ORDER BY sales DESC;
