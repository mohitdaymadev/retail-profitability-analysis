# Tableau Public dashboards
Connect to `sales_flat.csv`. Check that order_date is a Date.

Calculated field **Margin %**: `SUM([profit]) / SUM([sales])`

| Sheet | Build |
|---|---|
| Sales trend | Columns: MONTH(order_date) continuous. Rows: SUM(sales). Color: channel |
| Margin by channel | Rows: channel. Columns: Margin % |
| Profit treemap | Size: SUM(sales). Color: Margin % (diverging, centre 0). Label: subcategory |
| Country map | country as Geographic Role. Color: Margin %. Size: SUM(sales) |
| Loss makers | Rows: product_name. Columns: SUM(profit). Sort ascending, filter to bottom 15 |

Dashboard 1, "Channel Performance": sales trend, margin by channel, country map.
Dashboard 2, "Profit Leaks": treemap and loss makers. Add channel and category filters.

Publish with File > Save to Tableau Public, then add the link to the main README.
