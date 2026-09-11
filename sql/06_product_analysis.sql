USE ecommerce_bi;

-- ============================================
-- Q: Revenue by Category
-- ============================================
SELECT
    COALESCE(dct.product_category_name_english, dp.product_category_name) AS category,
    COUNT(DISTINCT oi.order_id) AS orders,
    ROUND(SUM(oi.price + oi.freight_value), 2) AS revenue
FROM fact_order_items oi
JOIN fact_orders o ON oi.order_id = o.order_id
JOIN dim_product dp ON oi.product_id = dp.product_id
LEFT JOIN dim_category_translation dct ON dp.product_category_name = dct.product_category_name
WHERE o.order_status = 'delivered'
GROUP BY category
ORDER BY revenue DESC
LIMIT 15;

-- ============================================
-- Q: Pareto Analysis (cumulative % of revenue by category)
-- ============================================
WITH category_revenue AS (
    SELECT
        COALESCE(dct.product_category_name_english, dp.product_category_name) AS category,
        ROUND(SUM(oi.price + oi.freight_value), 2) AS revenue
    FROM fact_order_items oi
    JOIN fact_orders o ON oi.order_id = o.order_id
    JOIN dim_product dp ON oi.product_id = dp.product_id
    LEFT JOIN dim_category_translation dct ON dp.product_category_name = dct.product_category_name
    WHERE o.order_status = 'delivered'
    GROUP BY category
),
ranked AS (
    SELECT
        category,
        revenue,
        RANK() OVER (ORDER BY revenue DESC) AS revenue_rank,
        SUM(revenue) OVER (ORDER BY revenue DESC) AS running_total,
        SUM(revenue) OVER () AS grand_total
    FROM category_revenue
)
SELECT
    revenue_rank,
    category,
    revenue,
    ROUND(running_total / grand_total * 100, 2) AS cumulative_pct
FROM ranked
ORDER BY revenue_rank;

-- ============================================
-- Q: Top 10 Products by Revenue
-- ============================================
SELECT
    oi.product_id,
    COALESCE(dct.product_category_name_english, dp.product_category_name) AS category,
    COUNT(DISTINCT oi.order_id) AS orders,
    ROUND(SUM(oi.price + oi.freight_value), 2) AS revenue,
    RANK() OVER (ORDER BY SUM(oi.price + oi.freight_value) DESC) AS revenue_rank
FROM fact_order_items oi
JOIN fact_orders o ON oi.order_id = o.order_id
JOIN dim_product dp ON oi.product_id = dp.product_id
LEFT JOIN dim_category_translation dct ON dp.product_category_name = dct.product_category_name
WHERE o.order_status = 'delivered'
GROUP BY oi.product_id, category
ORDER BY revenue DESC
LIMIT 10;

-- ============================================
-- Q: Bottom 10 Products by Revenue (products with at least 1 sale)
-- ============================================
SELECT
    oi.product_id,
    COALESCE(dct.product_category_name_english, dp.product_category_name) AS category,
    COUNT(DISTINCT oi.order_id) AS orders,
    ROUND(SUM(oi.price + oi.freight_value), 2) AS revenue
FROM fact_order_items oi
JOIN fact_orders o ON oi.order_id = o.order_id
JOIN dim_product dp ON oi.product_id = dp.product_id
LEFT JOIN dim_category_translation dct ON dp.product_category_name = dct.product_category_name
WHERE o.order_status = 'delivered'
GROUP BY oi.product_id, category
ORDER BY revenue ASC
LIMIT 10;