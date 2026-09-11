USE ecommerce_bi;

-- ============================================
-- Q: Delivery Time & On-Time Performance
-- ============================================
SELECT
    COUNT(*) AS total_delivered_orders,
    ROUND(AVG(DATEDIFF(order_delivered_customer_date, order_purchase_timestamp)), 2) AS avg_delivery_days,
    SUM(CASE WHEN order_delivered_customer_date <= order_estimated_delivery_date THEN 1 ELSE 0 END) AS on_time_orders,
    ROUND(
        SUM(CASE WHEN order_delivered_customer_date <= order_estimated_delivery_date THEN 1 ELSE 0 END)
        / COUNT(*) * 100, 2
    ) AS on_time_pct,
    SUM(CASE WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 1 ELSE 0 END) AS late_orders,
    ROUND(
        SUM(CASE WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 1 ELSE 0 END)
        / COUNT(*) * 100, 2
    ) AS late_pct
FROM fact_orders
WHERE order_status = 'delivered'
AND order_delivered_customer_date IS NOT NULL;

-- ============================================
-- Q: Delivery Delay vs Review Score
-- ============================================
SELECT
    CASE
        WHEN order_delivered_customer_date <= order_estimated_delivery_date THEN 'On Time'
        ELSE 'Late'
    END AS delivery_status,
    COUNT(*) AS order_count,
    ROUND(AVG(review_score), 2) AS avg_review_score
FROM fact_orders
WHERE order_status = 'delivered'
AND order_delivered_customer_date IS NOT NULL
AND review_score IS NOT NULL
GROUP BY delivery_status;

-- ============================================
-- Q: Seller Delivery Performance (sellers with meaningful order volume)
-- ============================================
SELECT
    oi.seller_id,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(AVG(DATEDIFF(o.order_delivered_customer_date, o.order_purchase_timestamp)), 2) AS avg_delivery_days,
    SUM(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END) AS late_orders,
    ROUND(
        SUM(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END)
        / COUNT(DISTINCT o.order_id) * 100, 2
    ) AS late_pct,
    ROUND(AVG(o.review_score), 2) AS avg_review_score
FROM fact_orders o
JOIN fact_order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
AND o.order_delivered_customer_date IS NOT NULL
GROUP BY oi.seller_id
HAVING total_orders >= 20
ORDER BY late_pct DESC
LIMIT 15;

-- ============================================
-- Q: Average Freight Cost by Customer State
-- ============================================
SELECT
    c.customer_state,
    COUNT(DISTINCT oi.order_id) AS orders,
    ROUND(AVG(oi.freight_value), 2) AS avg_freight_cost,
    ROUND(SUM(oi.freight_value), 2) AS total_freight_cost
FROM fact_order_items oi
JOIN fact_orders o ON oi.order_id = o.order_id
JOIN dim_customer c ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY avg_freight_cost DESC;

-- ============================================
-- Q: Cancellation Rate
-- ============================================
SELECT
    COUNT(*) AS total_orders,
    SUM(CASE WHEN order_status = 'canceled' THEN 1 ELSE 0 END) AS cancelled_orders,
    ROUND(
        SUM(CASE WHEN order_status = 'canceled' THEN 1 ELSE 0 END)
        / COUNT(*) * 100, 2
    ) AS cancellation_rate_pct
FROM fact_orders;