USE ecommerce_bi;

-- ============================================
-- Q: KPI Summary Table (Actual vs Target vs Variance)
-- ============================================
WITH kpi_actuals AS (
    SELECT
        'Total Revenue' AS kpi_name,
        ROUND(SUM(oi.price + oi.freight_value), 2) AS actual_value
    FROM fact_orders o
    JOIN fact_order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'

    UNION ALL

    SELECT
        'Total Orders',
        COUNT(DISTINCT order_id)
    FROM fact_orders
    WHERE order_status = 'delivered'

    UNION ALL

    SELECT
        'Average Order Value',
        ROUND(SUM(oi.price + oi.freight_value) / COUNT(DISTINCT o.order_id), 2)
    FROM fact_orders o
    JOIN fact_order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'

    UNION ALL

    SELECT
        'On-Time Delivery %',
        ROUND(
            SUM(CASE WHEN order_delivered_customer_date <= order_estimated_delivery_date THEN 1 ELSE 0 END)
            / COUNT(*) * 100, 2
        )
    FROM fact_orders
    WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL

    UNION ALL

    SELECT
        'Cancellation Rate %',
        ROUND(
            SUM(CASE WHEN order_status = 'canceled' THEN 1 ELSE 0 END)
            / COUNT(*) * 100, 2
        )
    FROM fact_orders

    UNION ALL

    SELECT
        'Repeat Purchase Rate %',
        ROUND(
            SUM(CASE WHEN order_count > 1 THEN 1 ELSE 0 END) / COUNT(*) * 100, 2
        )
    FROM (
        SELECT c.customer_unique_id, COUNT(DISTINCT o.order_id) AS order_count
        FROM fact_orders o
        JOIN dim_customer c ON o.customer_id = c.customer_id
        WHERE o.order_status = 'delivered'
        GROUP BY c.customer_unique_id
    ) customer_orders
)
SELECT
    kpi_name,
    actual_value,
    ROUND(actual_value * 1.10, 2) AS target_value,
    ROUND(actual_value - (actual_value * 1.10), 2) AS variance,
    ROUND((actual_value / (actual_value * 1.10)) * 100, 2) AS achievement_pct,
    CASE
        WHEN (actual_value / (actual_value * 1.10)) * 100 >= 100 THEN 'Green'
        WHEN (actual_value / (actual_value * 1.10)) * 100 >= 90 THEN 'Yellow'
        ELSE 'Red'
    END AS status
FROM kpi_actuals;