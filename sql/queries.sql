-- =====================================================================
-- Primeor Solutions | E-Commerce Data Analysis Internship
-- Level 2: SQL Analysis (SQL Server, database: PrimeorDB, table: orders)
-- Author: Duru Katre Sarnic
-- Source: cleaned dataset (51,270 rows, 2011-2014)
-- =====================================================================
USE PrimeorDB;
-- Q1. Top 10 profitable products
SELECT TOP 10
       product_name,
       SUM(profit) AS total_profit
FROM   orders
GROUP BY product_name
ORDER BY total_profit DESC;
-- Q2. Top 10 customers by sales
SELECT TOP 10
        customer_name,
        SUM(sales) AS total_sales
FROM orders
WHERE customer_name <> 'Unknown'
GROUP BY customer_name
ORDER BY total_sales DESC;
-- Q3. Region-wise total sales
SELECT
       region,
       SUM(sales) AS total_sales
FROM   orders
GROUP BY region
ORDER BY total_sales DESC;
-- Q4. Category-wise average profit
SELECT
       category,
       AVG(profit) AS avg_profit
FROM   orders
GROUP BY category
ORDER BY avg_profit DESC;
-- Q5. Highest discount category
SELECT
       category,
       AVG(discount) AS avg_discount
FROM   orders
GROUP BY category
ORDER BY avg_discount DESC;
-- Q6a. Order lines with negative profit
SELECT COUNT(*) AS negative_lines
FROM   orders
WHERE  profit < 0;
-- Q6b. Orders with negative total profit
SELECT order_id,
       SUM(profit) AS order_profit
FROM   orders
GROUP BY order_id
HAVING SUM(profit) < 0
ORDER BY order_profit ASC;
-- Q7. Monthly sales trend
SELECT YEAR(order_date)  AS yr,
       MONTH(order_date) AS mn,
       SUM(sales)        AS total_sales
FROM   orders
GROUP BY YEAR(order_date), MONTH(order_date)
ORDER BY yr, mn;
-- Q8. Market-wise revenue analysis
SELECT market,
       SUM(sales) AS total_sales,
       100.0 * SUM(sales) / SUM(SUM(sales)) OVER () AS pct_share,
       CAST(100.0 * SUM(profit) / SUM(sales) AS decimal(5,2)) AS profit_margin
FROM   orders
GROUP BY market
ORDER BY total_sales DESC;
-- Q9. Top-performing sub-categories
SELECT sub_category,
       SUM(sales) AS total_sales,
       SUM(profit) AS total_profit,
       ROUND(100.0 * SUM(profit) / SUM(sales), 2) AS profit_margin
FROM   orders
GROUP BY sub_category
ORDER BY total_sales DESC;
-- Q10. Ship mode usage analysis
SELECT ship_mode,
       COUNT(DISTINCT order_id) AS order_count,
       100.0 * COUNT(DISTINCT order_id) / SUM(COUNT(DISTINCT order_id)) OVER () AS pct_share,
       CAST(100.0 * SUM(profit) / SUM(sales) AS decimal(5,2)) AS profit_margin
FROM   orders
GROUP BY ship_mode
ORDER BY order_count DESC;
-- Q11. Discount band analysis: where do discounts turn into losses?
SELECT
    CASE
        WHEN discount = 0     THEN '1) No discount'
        WHEN discount <= 0.2  THEN '2) 1-20%'
        WHEN discount <= 0.4  THEN '3) 21-40%'
        ELSE                       '4) 40%+'
    END AS discount_band,
    COUNT(*) AS order_lines,
    100.0 * SUM(CASE WHEN profit < 0 THEN 1 ELSE 0 END) / COUNT(*) AS pct_loss_lines,
    CAST(100.0 * SUM(profit) / SUM(sales) AS decimal(5,2)) AS profit_margin
FROM orders
GROUP BY
    CASE
        WHEN discount = 0     THEN '1) No discount'
        WHEN discount <= 0.2  THEN '2) 1-20%'
        WHEN discount <= 0.4  THEN '3) 21-40%'
        ELSE                       '4) 40%+'
    END
ORDER BY discount_band;
-- Q12. Year-over-year sales growth
SELECT YEAR(order_date) AS yr,
       SUM(sales) AS total_sales,
       LAG(SUM(sales)) OVER (ORDER BY YEAR(order_date)) AS prev_year_sales,
      CAST(100.0 * (SUM(sales) - LAG(SUM(sales)) OVER (ORDER BY YEAR(order_date)))
     / LAG(SUM(sales)) OVER (ORDER BY YEAR(order_date)) AS decimal(5,2)) AS yoy_growth_pct,
       CAST(100.0 * SUM(profit) / SUM(sales) AS decimal(5,2)) AS profit_margin
FROM orders
GROUP BY YEAR(order_date)
ORDER BY yr;
-- Q13. Best-selling product in each market
SELECT market, product_name, total_sales
FROM (
    SELECT market,
           product_name,
           SUM(sales) AS total_sales,
           ROW_NUMBER() OVER (PARTITION BY market ORDER BY SUM(sales) DESC) AS rn
    FROM orders
    GROUP BY market, product_name
) AS ranked
WHERE rn = 1
ORDER BY total_sales DESC;
-- =====================================================================
-- INSIGHTS
-- Based on the queries above (cleaned dataset: 51,270 rows, 2011-2014)
-- =====================================================================

-- 1. APAC is the largest market. (Q8)
--    APAC generated 3.58M in sales (28.4% of total), followed by EU (23.3%)
--    and US (18.2%). Together these three markets make up about 70% of revenue.

-- 2. EMEA sells well but earns little. (Q8)
--    EMEA's profit margin is only 5.4%, less than half of the company
--    average (11.6%). Canada is the opposite: very small (0.5% of sales)
--    but with the highest margin (26.5%).

-- 3. Furniture is the least profitable category. (Q4, Q5)
--    Furniture has the lowest profit margin (7.0%) and also the highest
--    average discount (16.8%). Office Supplies has the lowest average profit
--    per order line (16.6), but this is because its items are low-priced;
--    its margin (13.7%) is healthy.

-- 4. Tables is the only sub-category that loses money. (Q9)
--    Tables made ~756K in sales but a 64K loss (-8.5% margin).
--    Phones are the top seller (1.71M), while Copiers bring the most
--    profit (258K).

-- 5. About 1 in 4 orders is unprofitable. (Q6)
--    12,537 order lines (24.5%) have negative profit. At order level,
--    6,121 of 25,029 orders (24.5%) end with a total loss. Some orders
--    include loss-making items but are still profitable overall.

-- 6. Discounts above 20% almost always create losses. (Q11)
--    Lines with no discount have a 25.3% margin and no losses.
--    In the 21-40% band, 76% of lines lose money (-17.3% margin),
--    and above 40%, 98% of lines are unprofitable (-74.1% margin).

-- 7. Growth is strong and healthy. (Q7, Q12)
--    Sales grew 18.5% in 2012, 27.1% in 2013 and 26.1% in 2014,
--    almost doubling from 2.26M (2011) to 4.29M (2014).
--    Profit margin stayed stable at around 11-12% every year, so the
--    growth did not come at the expense of profitability.

-- 8. Sales are seasonal, with a strong second half of the year. (Q7)
--    January and February are the weakest months every year; sales peak
--    in June, September, November and December.

-- 9. Smartphones lead in almost every market, except the US. (Q13)
--    The best-selling product is a smartphone in 6 of 7 markets
--    (Motorola, Nokia, Cisco, Apple). In the US, the top product is the
--    Canon imageCLASS 2200 Copier, suggesting a more business-oriented
--    customer base there.

-- 10. Standard Class is the most used shipping mode. (Q10)
--     59.8% of orders use Standard Class, followed by Second Class (20.0%),
--     First Class (14.9%) and Same Day (5.3%).

-- =====================================================================
-- RECOMMENDATIONS
-- =====================================================================
-- R1. Set a 20% discount cap (or require approval above 20%).
--     This is the clearest way to reduce the 1-in-4 loss-making orders.
-- R2. Review pricing and discounts for Tables and the wider Furniture
--     category, which has the lowest margin and the highest discounts.
-- R3. Investigate EMEA's low margin (pricing, shipping costs, discounts)
--     before investing further in growth there.
-- R4. Plan stock and campaigns around the year-end peak, and use the
--     slow Jan-Feb period for promotions on high-margin items.
