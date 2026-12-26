# Power BI report
1. Get data > Text/CSV: load every file in `data/`. Apply `theme.json`.
2. Set date columns to Date type and mark `dim_date` as the date table.
3. Relationships (one to many, single direction):
   - dim_date[date] to fact_sales[order_date] and to fact_quota[quarter_start]
   - dim_product[product_key], dim_territory[territory_key], dim_reseller[reseller_key] to fact_sales
   - dim_employee[employee_key] to fact_sales and to fact_quota
   - `rfm_summary` stays unconnected.
4. Create the measures in `measures.dax`.

| Page | Cards | Visuals |
|---|---|---|
| Executive | Sales, Profit, Margin %, Orders | Line and column by year_month. Bar: Sales and Margin % by channel |
| Products | Margin %, Reseller Margin % | Bar: Profit by subcategory. Matrix: category by channel |
| Resellers and Targets | Quota Attainment %, Discounted Profit | Bar: Quota Attainment % by employee_name. Bar: Margin % by business_type |
| Customers and Markets | Sales, Orders | Bar: customers and sales by segment (rfm_summary). Map or bar: Sales by country |

Slicers: year, channel, country. Save as `retail_profitability.pbix`.
