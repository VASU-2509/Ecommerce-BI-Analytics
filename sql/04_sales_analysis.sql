USE ecommerce_bi;

-- ============================================
-- Q: Total Revenue, Orders, AOV
-- ============================================
SELECT
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price + oi.freight_value), 2) AS total_revenue,
    ROUND(SUM(oi.price + oi.freight_value) / COUNT(DISTINCT o.order_id), 2) AS avg_order_value
FROM fact_orders o
JOIN fact_order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered';

-- ============================================
-- Q: Monthly Revenue Trend
-- ============================================
SELECT
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS order_month,
    COUNT(DISTINCT o.order_id) AS orders,
    ROUND(SUM(oi.price + oi.freight_value), 2) AS revenue
FROM fact_orders o
JOIN fact_order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY order_month
ORDER BY order_month;

-- ============================================
-- Q: Month-over-Month Growth
-- ============================================
WITH monthly_revenue AS (
    SELECT
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS order_month,
        COUNT(DISTINCT o.order_id) AS orders,
        ROUND(SUM(oi.price + oi.freight_value), 2) AS revenue
    FROM fact_orders o
    JOIN fact_order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY order_month
)
SELECT
    order_month,
    orders,
    revenue,
    LAG(revenue) OVER (ORDER BY order_month) AS prev_month_revenue,
    ROUND(
        (revenue - LAG(revenue) OVER (ORDER BY order_month))
        / LAG(revenue) OVER (ORDER BY order_month) * 100, 2
    ) AS mom_growth_pct
FROM monthly_revenue
ORDER BY order_month;

-- ============================================
-- Q: Year-over-Year Growth (2017 vs 2018, from Jan 2017 onward)
-- ============================================
WITH monthly_revenue AS (
    SELECT
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS order_month,
        YEAR(o.order_purchase_timestamp) AS order_year,
        MONTH(o.order_purchase_timestamp) AS order_month_num,
        ROUND(SUM(oi.price + oi.freight_value), 2) AS revenue
    FROM fact_orders o
    JOIN fact_order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    AND o.order_purchase_timestamp >= '2017-01-01'
    GROUP BY order_month, order_year, order_month_num
)
SELECT
    order_month_num,
    SUM(CASE WHEN order_year = 2017 THEN revenue END) AS revenue_2017,
    SUM(CASE WHEN order_year = 2018 THEN revenue END) AS revenue_2018,
    ROUND(
        (SUM(CASE WHEN order_year = 2018 THEN revenue END) - SUM(CASE WHEN order_year = 2017 THEN revenue END))
        / SUM(CASE WHEN order_year = 2017 THEN revenue END) * 100, 2
    ) AS yoy_growth_pct
FROM monthly_revenue
GROUP BY order_month_num
ORDER BY order_month_num;