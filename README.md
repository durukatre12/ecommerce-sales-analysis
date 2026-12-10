# E-Commerce Sales Analysis | Excel · SQL Server · Power BI

End-to-end analysis of a raw e-commerce dataset (51,325 order lines, 2011–2014): data cleaning in Excel/Power Query, analysis in SQL Server and an interactive three-page Power BI dashboard.
Completed as part of the **Primeor Solutions Data Analytics Internship**.

![Executive Overview](images/page1_executive_overview.png)

## Key findings

- **Discounts above 20% almost always create losses.** In the 21–40% discount band, 76% of order lines lose money (−17.3% margin); above 40%, 98% do (−74.1% margin).
- **About 1 in 4 orders is unprofitable:** 6,121 of 25,029 orders end with a total loss.
- **Growth is strong and healthy:** sales grew from $2.26M (2011) to $4.29M (2014) while the margin stayed at 11–12%.
- **APAC, EU and US bring ~70% of revenue.** EMEA earns only a 5.4% margin, less than half the company average.
- **Tables is the only loss-making sub-category** (−$64K), and Furniture has the lowest margin (7.0%) and the highest average discount (16.8%).

**Main recommendation:** cap discounts at 20%, or require approval above that level.

| KPI | Value |
| --- | --- |
| Total sales | $12,635,164 |
| Total profit | $1,467,534 |
| Profit margin | 11.61% |
| Total orders | 25,029 |
| Average discount | 14.29% |

## Workflow

| Level | Tool | What was done |
| --- | --- | --- |
| 1 | Excel / Power Query | Data cleaning, KPI analysis, pivot tables and charts |
| 2 | SQL Server | 13 analytical queries and written insights |
| 3 | Power BI | 3-page interactive dashboard with KPI cards and synced slicers |

## Data cleaning

The dataset went from **51,325 to 51,270 rows**. Every step was recorded in Power Query ([`power_query_cleaning.m`](excel/power_query_cleaning.m)).

| Issue | Action | Rows affected |
| --- | --- | --- |
| Mixed date formats (`1/1/2011` and `21-03-2014`) | Unified and parsed as day/month/year (en-GB) | 2 columns |
| Sales stored as text with thousands separator (`1,648`) | Removed comma, converted to number | 2,632 |
| Decimal separator conflict (TR vs US locale) | Converted with en-US locale | 5 columns |
| Leading/trailing spaces | Trim and Clean before duplicate removal | Text columns |
| Exact duplicate rows | Removed | 55 |
| Missing customer names | Recovered from other rows of the same order; rest set to "Unknown" | 79 (59 recovered) |
| Missing profit | Kept as null so averages stay correct | 14 |

**Validation:** a calculated `ship_days` column ranges from 0 to 7 days with no negative values, and range checks confirmed valid quantity, discount and profit values.

## SQL analysis

[`queries.sql`](sql/queries.sql) contains 13 queries and the written insights, including:

- Top products and customers, region and market revenue with % share
- Orders with negative profit at line level and order level (`HAVING`)
- Discount band analysis (`CASE WHEN`)
- Year-over-year growth (`LAG()` window function)
- Best-selling product in each market (`ROW_NUMBER() OVER (PARTITION BY …)`)

## Dashboard

**Sales Analysis**
![Sales Analysis](images/page2_sales_analysis.png)

**Product & Customer Insights**
![Product & Customer Insights](images/page3_product_customer_insights.png)

## Repository structure

```
├── data/cleaned_dataset.csv          Cleaned dataset (51,270 rows)
├── excel/ecommerce_analysis.xlsx     Cleaning log, KPI analysis, pivot tables and charts
├── excel/power_query_cleaning.m      Power Query cleaning steps
├── sql/queries.sql                   SQL queries and insights
├── powerbi/dashboard.pbix            Power BI dashboard
├── report/Final_Report.pdf           Final business insights report
└── images/                           Dashboard screenshots
```

## Tools

Excel (Power Query, pivot tables) · SQL Server (T-SQL, window functions) · Power BI (DAX measures, conditional formatting, custom theme) · Python (pandas, for CSV export)

---

**Duru Katre Sarnıç** · Data Analyst · [LinkedIn](https://www.linkedin.com/in/duru-katre-sarnic)
