USE ecommerce_bi;

-- ============================================
-- Q: Customer Cohort Assignment (first purchase month)
-- ============================================
WITH customer_first_order AS (
    SELECT
        c.customer_unique_id,
        MIN(DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m-01')) AS cohort_month
    FROM fact_orders o
    JOIN dim_customer c ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT * FROM customer_first_order
LIMIT 20;

-- ============================================
-- Q: Cohort Retention Matrix
-- ============================================
WITH customer_first_order AS (
    SELECT
        c.customer_unique_id,
        MIN(DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m-01')) AS cohort_month
    FROM fact_orders o
    JOIN dim_customer c ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),
customer_orders_with_cohort AS (
    SELECT
        c.customer_unique_id,
        cfo.cohort_month,
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m-01') AS order_month,
        PERIOD_DIFF(
            DATE_FORMAT(o.order_purchase_timestamp, '%Y%m'),
            DATE_FORMAT(cfo.cohort_month, '%Y%m')
        ) AS month_offset
    FROM fact_orders o
    JOIN dim_customer c ON o.customer_id = c.customer_id
    JOIN customer_first_order cfo ON c.customer_unique_id = cfo.customer_unique_id
    WHERE o.order_status = 'delivered'
),
cohort_size AS (
    SELECT cohort_month, COUNT(DISTINCT customer_unique_id) AS total_customers
    FROM customer_first_order
    GROUP BY cohort_month
)
SELECT
    cow.cohort_month,
    cs.total_customers,
    cow.month_offset,
    COUNT(DISTINCT cow.customer_unique_id) AS active_customers,
    ROUND(COUNT(DISTINCT cow.customer_unique_id) / cs.total_customers * 100, 2) AS retention_pct
FROM customer_orders_with_cohort cow
JOIN cohort_size cs ON cow.cohort_month = cs.cohort_month
GROUP BY cow.cohort_month, cs.total_customers, cow.month_offset
ORDER BY cow.cohort_month, cow.month_offset;