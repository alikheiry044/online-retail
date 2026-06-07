-- ============================================================
--  Online Retail Dataset — SQL Portfolio Queries
--  Database: SQL Server (T-SQL)
--  Dataset: UCI Online Retail (541,909 rows)
--  Columns: InvoiceNo, StockCode, Description, Quantity,
--            InvoiceDate, UnitPrice, CustomerID, Country
--  Author: [Your Name]
-- ============================================================


-- ============================================================
-- SETUP: Create the table
-- ============================================================


-- ============================================================
-- SECTION 1 — BASIC EXPLORATION
-- ============================================================

-- 1.1 Total number of transactions
SELECT COUNT(*) AS total_rows
FROM online_retail;

-- 1.2 Date range of the data
SELECT
    MIN(InvoiceDate) AS first_date,
    MAX(InvoiceDate) AS last_date
FROM online_retail;

-- 1.3 How many unique customers, products, and countries?
SELECT
    COUNT(DISTINCT CustomerID) AS unique_customers,
    COUNT(DISTINCT StockCode)  AS unique_products,
    COUNT(DISTINCT Country)    AS unique_countries
FROM online_retail;

-- 1.4 Identify cancelled orders (InvoiceNo starts with 'C')
SELECT
    COUNT(*)                  AS cancelled_orders,
    SUM(Quantity * UnitPrice) AS cancelled_revenue_impact
FROM online_retail
WHERE InvoiceNo LIKE 'C%';

-- 1.5 Check for missing CustomerIDs
SELECT
    COUNT(*)                                              AS total_rows,
    COUNT(CustomerID)                                     AS rows_with_customer,
    COUNT(*) - COUNT(CustomerID)                          AS missing_customer_id,
    ROUND(
        (COUNT(*) - COUNT(CustomerID)) * 100.0 / COUNT(*), 2
    )                                                     AS missing_pct
FROM online_retail;


-- ============================================================
-- SECTION 2 — REVENUE ANALYSIS
-- ============================================================

-- 2.1 Total revenue (clean orders only)
SELECT ROUND(SUM(Quantity * UnitPrice), 2) AS total_revenue
FROM online_retail
WHERE Quantity > 0
  AND UnitPrice > 0
  AND InvoiceNo NOT LIKE 'C%';

-- 2.2 Monthly revenue trend
-- SQL Server: FORMAT() instead of DATE_FORMAT()
-- SQL Server: alias cannot be used in GROUP BY / ORDER BY -> repeat expression
SELECT
    FORMAT(InvoiceDate, 'yyyy-MM')      AS month,
    COUNT(DISTINCT InvoiceNo)           AS num_orders,
    ROUND(SUM(Quantity * UnitPrice), 2) AS monthly_revenue
FROM online_retail
WHERE Quantity > 0
  AND UnitPrice > 0
  AND InvoiceNo NOT LIKE 'C%'
GROUP BY FORMAT(InvoiceDate, 'yyyy-MM')
ORDER BY FORMAT(InvoiceDate, 'yyyy-MM');

-- 2.3 Revenue by country (Top 10)
-- SQL Server: TOP 10 instead of LIMIT 10
SELECT TOP 10
    Country,
    COUNT(DISTINCT InvoiceNo)           AS num_orders,
    COUNT(DISTINCT CustomerID)          AS num_customers,
    ROUND(SUM(Quantity * UnitPrice), 2) AS total_revenue
FROM online_retail
WHERE Quantity > 0
  AND UnitPrice > 0
  AND InvoiceNo NOT LIKE 'C%'
GROUP BY Country
ORDER BY total_revenue DESC;

-- 2.4 Average order value (AOV) by country
SELECT
    Country,
    ROUND(
        SUM(Quantity * UnitPrice) / COUNT(DISTINCT InvoiceNo), 2
    ) AS avg_order_value
FROM online_retail
WHERE Quantity > 0
  AND UnitPrice > 0
  AND InvoiceNo NOT LIKE 'C%'
GROUP BY Country
HAVING COUNT(DISTINCT InvoiceNo) >= 50
ORDER BY avg_order_value DESC;


-- ============================================================
-- SECTION 3 — PRODUCT ANALYSIS
-- ============================================================

-- 3.1 Top 10 best-selling products by quantity
SELECT TOP 10
    StockCode,
    Description,
    SUM(Quantity)                       AS total_qty_sold,
    ROUND(SUM(Quantity * UnitPrice), 2) AS total_revenue
FROM online_retail
WHERE Quantity > 0
  AND UnitPrice > 0
  AND InvoiceNo NOT LIKE 'C%'
GROUP BY StockCode, Description
ORDER BY total_qty_sold DESC;

-- 3.2 Top 10 products by revenue
SELECT TOP 10
    StockCode,
    Description,
    ROUND(SUM(Quantity * UnitPrice), 2) AS total_revenue,
    SUM(Quantity)                        AS total_qty_sold
FROM online_retail
WHERE Quantity > 0
  AND UnitPrice > 0
  AND InvoiceNo NOT LIKE 'C%'
GROUP BY StockCode, Description
ORDER BY total_revenue DESC;

-- 3.3 Products with high return/cancellation rate
-- SQL Server: HAVING must repeat expressions, not use aliases
SELECT TOP 15
    StockCode,
    Description,
    SUM(CASE WHEN Quantity > 0 THEN Quantity ELSE 0 END)      AS qty_sold,
    ABS(SUM(CASE WHEN Quantity < 0 THEN Quantity ELSE 0 END)) AS qty_returned,
    ROUND(
        ABS(SUM(CASE WHEN Quantity < 0 THEN Quantity ELSE 0 END)) * 100.0
        / NULLIF(SUM(CASE WHEN Quantity > 0 THEN Quantity ELSE 0 END), 0), 2
    ) AS return_rate_pct
FROM online_retail
GROUP BY StockCode, Description
HAVING SUM(CASE WHEN Quantity > 0 THEN Quantity ELSE 0 END) > 100
ORDER BY return_rate_pct DESC;


-- ============================================================
-- SECTION 4 — CUSTOMER ANALYSIS
-- ============================================================

-- 4.1 Top 10 customers by revenue
SELECT TOP 10
    CustomerID,
    Country,
    COUNT(DISTINCT InvoiceNo)           AS num_orders,
    ROUND(SUM(Quantity * UnitPrice), 2) AS total_spent
FROM online_retail
WHERE Quantity > 0
  AND UnitPrice > 0
  AND InvoiceNo NOT LIKE 'C%'
  AND CustomerID IS NOT NULL
GROUP BY CustomerID, Country
ORDER BY total_spent DESC;

-- 4.2 Customer purchase frequency distribution
SELECT
    order_count,
    COUNT(CustomerID) AS num_customers
FROM (
    SELECT
        CustomerID,
        COUNT(DISTINCT InvoiceNo) AS order_count
    FROM online_retail
    WHERE InvoiceNo NOT LIKE 'C%'
      AND CustomerID IS NOT NULL
    GROUP BY CustomerID
) sub
GROUP BY order_count
ORDER BY order_count;

-- 4.3 One-time vs repeat customers
-- SQL Server: SUM(COUNT(*)) OVER () is supported
SELECT
    CASE
        WHEN order_count = 1              THEN 'One-time buyer'
        WHEN order_count BETWEEN 2 AND 5  THEN 'Occasional (2-5)'
        ELSE                                   'Loyal (6+)'
    END AS customer_segment,
    COUNT(*) AS num_customers,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS pct_of_total
FROM (
    SELECT CustomerID, COUNT(DISTINCT InvoiceNo) AS order_count
    FROM online_retail
    WHERE InvoiceNo NOT LIKE 'C%'
      AND CustomerID IS NOT NULL
    GROUP BY CustomerID
) sub
GROUP BY
    CASE
        WHEN order_count = 1              THEN 'One-time buyer'
        WHEN order_count BETWEEN 2 AND 5  THEN 'Occasional (2-5)'
        ELSE                                   'Loyal (6+)'
    END
ORDER BY num_customers DESC;


-- ============================================================
-- SECTION 5 — RFM ANALYSIS (Recency · Frequency · Monetary)
-- ============================================================

-- SQL Server: DATEDIFF(day, start, end) — argument order is different from MySQL
WITH rfm_base AS (
    SELECT
        CustomerID,
        MAX(InvoiceDate)                                          AS last_purchase,
        DATEDIFF(day, MAX(InvoiceDate), '2011-12-01')            AS recency_days,
        COUNT(DISTINCT InvoiceNo)                                 AS frequency,
        ROUND(SUM(Quantity * UnitPrice), 2)                      AS monetary
    FROM online_retail
    WHERE Quantity > 0
      AND UnitPrice > 0
      AND InvoiceNo NOT LIKE 'C%'
      AND CustomerID IS NOT NULL
    GROUP BY CustomerID
),
rfm_scored AS (
    SELECT *,
        NTILE(5) OVER (ORDER BY recency_days ASC) AS r_score,
        NTILE(5) OVER (ORDER BY frequency    ASC) AS f_score,
        NTILE(5) OVER (ORDER BY monetary     ASC) AS m_score
    FROM rfm_base
)
SELECT
    CustomerID,
    recency_days,
    frequency,
    monetary,
    r_score,
    f_score,
    m_score,
    (r_score + f_score + m_score) AS rfm_total,
    CASE
        WHEN (r_score + f_score + m_score) >= 13              THEN 'Champions'
        WHEN (r_score + f_score + m_score) >= 10              THEN 'Loyal Customers'
        WHEN r_score >= 4 AND (f_score + m_score) <= 4        THEN 'New Customers'
        WHEN r_score <= 2 AND f_score >= 4                    THEN 'At Risk'
        WHEN (r_score + f_score + m_score) <= 5               THEN 'Lost'
        ELSE                                                       'Potential Loyalists'
    END AS rfm_segment
FROM rfm_scored
ORDER BY rfm_total DESC;


-- ============================================================
-- SECTION 6 — TIME ANALYSIS
-- ============================================================

-- 6.1 Sales by hour of day
-- SQL Server: DATEPART(hour, ...) instead of HOUR()
SELECT
    DATEPART(hour, InvoiceDate)         AS hour_of_day,
    COUNT(DISTINCT InvoiceNo)           AS num_orders,
    ROUND(SUM(Quantity * UnitPrice), 2) AS revenue
FROM online_retail
WHERE Quantity > 0
  AND UnitPrice > 0
  AND InvoiceNo NOT LIKE 'C%'
GROUP BY DATEPART(hour, InvoiceDate)
ORDER BY hour_of_day;

-- 6.2 Sales by day of week
-- SQL Server: DATENAME(weekday, ...) instead of DAYNAME()
--             DATEPART(weekday, ...) instead of DAYOFWEEK()
SELECT
    DATENAME(weekday, InvoiceDate)      AS day_name,
    DATEPART(weekday, InvoiceDate)      AS day_num,
    COUNT(DISTINCT InvoiceNo)           AS num_orders,
    ROUND(SUM(Quantity * UnitPrice), 2) AS revenue
FROM online_retail
WHERE Quantity > 0
  AND UnitPrice > 0
  AND InvoiceNo NOT LIKE 'C%'
GROUP BY DATENAME(weekday, InvoiceDate), DATEPART(weekday, InvoiceDate)
ORDER BY day_num;

-- 6.3 Rolling 30-day revenue (window function)
-- SQL Server: CAST(... AS DATE) instead of DATE()
SELECT
    CAST(InvoiceDate AS DATE)           AS sale_date,
    ROUND(SUM(Quantity * UnitPrice), 2) AS daily_revenue,
    ROUND(
        SUM(SUM(Quantity * UnitPrice))
            OVER (ORDER BY CAST(InvoiceDate AS DATE)
                  ROWS BETWEEN 29 PRECEDING AND CURRENT ROW),
        2
    ) AS rolling_30d_revenue
FROM online_retail
WHERE Quantity > 0
  AND UnitPrice > 0
  AND InvoiceNo NOT LIKE 'C%'
GROUP BY CAST(InvoiceDate AS DATE)
ORDER BY sale_date;


-- ============================================================
-- SECTION 7 — ADVANCED / WINDOW FUNCTIONS
-- ============================================================

-- 7.1 Rank products by revenue within each country (Top 3 per country)
-- SQL Server: no QUALIFY — use subquery instead
SELECT Country, Description, revenue, rank_in_country
FROM (
    SELECT
        Country,
        Description,
        ROUND(SUM(Quantity * UnitPrice), 2) AS revenue,
        RANK() OVER (
            PARTITION BY Country
            ORDER BY SUM(Quantity * UnitPrice) DESC
        ) AS rank_in_country
    FROM online_retail
    WHERE Quantity > 0
      AND UnitPrice > 0
      AND InvoiceNo NOT LIKE 'C%'
    GROUP BY Country, Description
) ranked
WHERE rank_in_country <= 3
ORDER BY Country, rank_in_country;

-- 7.2 Month-over-month revenue growth
WITH monthly AS (
    SELECT
        FORMAT(InvoiceDate, 'yyyy-MM')      AS month,
        ROUND(SUM(Quantity * UnitPrice), 2) AS revenue
    FROM online_retail
    WHERE Quantity > 0
      AND UnitPrice > 0
      AND InvoiceNo NOT LIKE 'C%'
    GROUP BY FORMAT(InvoiceDate, 'yyyy-MM')
)
SELECT
    month,
    revenue,
    LAG(revenue) OVER (ORDER BY month)  AS prev_month_revenue,
    ROUND(
        (revenue - LAG(revenue) OVER (ORDER BY month))
        * 100.0 / NULLIF(LAG(revenue) OVER (ORDER BY month), 0), 2
    ) AS mom_growth_pct
FROM monthly
ORDER BY month;

-- 7.3 Cumulative revenue percentage — Pareto analysis (Top 50 products)
WITH product_revenue AS (
    SELECT
        StockCode,
        Description,
        ROUND(SUM(Quantity * UnitPrice), 2) AS revenue
    FROM online_retail
    WHERE Quantity > 0
      AND UnitPrice > 0
      AND InvoiceNo NOT LIKE 'C%'
    GROUP BY StockCode, Description
),
totals AS (
    SELECT SUM(revenue) AS grand_total FROM product_revenue
),
ranked AS (
    SELECT
        pr.StockCode,
        pr.Description,
        pr.revenue,
        ROUND(pr.revenue * 100.0 / t.grand_total, 2) AS revenue_pct,
        ROUND(
            SUM(pr.revenue) OVER (
                ORDER BY pr.revenue DESC
                ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
            ) * 100.0 / t.grand_total, 2
        ) AS cumulative_pct,
        ROW_NUMBER() OVER (ORDER BY pr.revenue DESC) AS rn
    FROM product_revenue pr
    CROSS JOIN totals t
)
SELECT StockCode, Description, revenue, revenue_pct, cumulative_pct
FROM ranked
WHERE rn <= 50
ORDER BY revenue DESC;


-- ============================================================
-- SECTION 8 — DATA QUALITY CHECKS
-- ============================================================

-- 8.1 Negative quantities (returns/cancellations)
SELECT COUNT(*) AS negative_qty_rows
FROM online_retail
WHERE Quantity < 0;

-- 8.2 Zero or negative unit price
SELECT COUNT(*) AS zero_price_rows
FROM online_retail
WHERE UnitPrice <= 0;

-- 8.3 Duplicate invoice + stockcode combinations
SELECT TOP 10
    InvoiceNo,
    StockCode,
    COUNT(*) AS cnt
FROM online_retail
GROUP BY InvoiceNo, StockCode
HAVING COUNT(*) > 1
ORDER BY cnt DESC;

-- ============================================================
-- END OF FILE
-- ============================================================