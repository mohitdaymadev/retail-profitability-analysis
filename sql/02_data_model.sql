DROP TABLE IF EXISTS dim_product;
CREATE TABLE dim_product AS
SELECT CAST(p.product_key AS INTEGER) AS product_key, p.product_name,
  COALESCE(s.subcategory,'Unassigned') AS subcategory, COALESCE(c.category,'Unassigned') AS category
FROM products p
LEFT JOIN subcategories s ON s.subcategory_key = p.subcategory_key
LEFT JOIN categories c ON c.category_key = s.category_key;

DROP TABLE IF EXISTS dim_territory;
CREATE TABLE dim_territory AS
SELECT CAST(territory_key AS INTEGER) AS territory_key, region, country, territory_group FROM territories;

DROP TABLE IF EXISTS dim_reseller;
CREATE TABLE dim_reseller AS
SELECT CAST(reseller_key AS INTEGER) AS reseller_key, reseller_name, business_type FROM resellers;

DROP TABLE IF EXISTS dim_employee;
CREATE TABLE dim_employee AS
SELECT CAST(employee_key AS INTEGER) AS employee_key, employee_name FROM employees;

-- Both channels in one fact table. Profit = sales minus product cost (before freight and tax).
DROP TABLE IF EXISTS fact_sales;
CREATE TABLE fact_sales AS
SELECT 'Online' AS channel, order_number, order_date, CAST(product_key AS INTEGER) AS product_key,
  CAST(territory_key AS INTEGER) AS territory_key, CAST(customer_key AS INTEGER) AS customer_key,
  NULL AS reseller_key, NULL AS employee_key, CAST(quantity AS INTEGER) AS quantity,
  ROUND(CAST(sales_amount AS REAL),2) AS sales, ROUND(CAST(total_cost AS REAL),2) AS cost,
  ROUND(CAST(discount_amount AS REAL),2) AS discount,
  ROUND(CAST(sales_amount AS REAL) - CAST(total_cost AS REAL),2) AS profit
FROM internet_sales
UNION ALL
SELECT 'Reseller', order_number, order_date, CAST(product_key AS INTEGER),
  CAST(territory_key AS INTEGER), NULL, CAST(reseller_key AS INTEGER), CAST(employee_key AS INTEGER),
  CAST(quantity AS INTEGER), ROUND(CAST(sales_amount AS REAL),2), ROUND(CAST(total_cost AS REAL),2),
  ROUND(CAST(discount_amount AS REAL),2),
  ROUND(CAST(sales_amount AS REAL) - CAST(total_cost AS REAL),2)
FROM reseller_sales;

DROP TABLE IF EXISTS dim_date;
CREATE TABLE dim_date AS
WITH RECURSIVE d(date) AS (
  SELECT date(MIN(order_date),'start of year') FROM fact_sales
  UNION ALL SELECT date(date,'+1 day') FROM d
  WHERE date < (SELECT date(MAX(order_date),'start of year','+1 year','-1 day') FROM fact_sales))
SELECT date, CAST(strftime('%Y',date) AS INTEGER) AS year,
  (CAST(strftime('%m',date) AS INTEGER)+2)/3 AS quarter,
  strftime('%Y-%m',date) AS year_month FROM d;

DROP TABLE IF EXISTS fact_quota;
CREATE TABLE fact_quota AS
SELECT CAST(employee_key AS INTEGER) AS employee_key, CAST(year AS INTEGER) AS year,
  CAST(quarter AS INTEGER) AS quarter,
  printf('%s-%02d-01', year, CAST(quarter AS INTEGER)*3-2) AS quarter_start,
  CAST(quota AS REAL) AS quota
FROM quotas
WHERE CAST(year AS INTEGER) >= 2012;  -- earlier quarters have gaps in the sales data
