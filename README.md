# Retail Profitability and Sales Target Analysis

**Business question:** Sales are high, so where is the profit being lost?

**Tools:** SQL (SQLite) · Excel · Power BI · Tableau

![Executive overview](images/01_executive_overview.png)

> Dashboard images are design previews generated from the project data.

## Key findings
| Area | Finding |
|---|---|
| Channels | Resellers bring 73% of sales but earn a 0.58% gross margin, against 41.2% online |
| Profit source | The online channel produces about 96% of gross profit |
| Bikes | Reseller bike sales lose money (-1.5% margin) |
| Discounts | Discounted reseller order lines lost about 1.8M |
| Targets | Salespeople reached 83.6% of combined quota (2012 to Q3 2013); 0 of 17 met it |
| Customers | 4,723 high-value online customers have not bought recently |

Gross profit is sales minus product cost, before freight and tax. Findings are descriptive.

![Products](images/02_product_profitability.png)
![Resellers](images/03_resellers_targets.png)
![Customers](images/04_customers_markets.png)

## Recommendations
1. Review reseller pricing and costs, starting with bikes.
2. Require a margin check before approving discounts.
3. Include margin, not only sales, in salesperson targets.
4. Test a win-back campaign for lapsing high-value customers.

## Data model
![Data model](images/00_data_model.png)

## Repository
- `data/` source tables (CSV)
- `sql/` quality checks, data model, analysis (CTEs, window functions, RFM)
- `excel/` summary, targets and pricing scenario
- `powerbi/` model tables, DAX, theme, build guide
- `tableau/` flat extract and build guide

## Reproduce
1. In DB Browser for SQLite, import each file in `data/` as a table with the same name (column names in first line).
2. Run the files in `sql/` in order. Write changes after script 02.
3. Follow the Power BI and Tableau build guides.

## Data
Adapted from Microsoft's [AdventureWorks sample](https://github.com/microsoft/sql-server-samples), a fictional company (MIT license).
