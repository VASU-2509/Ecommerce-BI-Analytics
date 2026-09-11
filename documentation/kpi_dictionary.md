# KPI Dictionary

## Sales KPIs

### Total Revenue
- **Definition:** Total value of completed (delivered) sales, including freight.
- **Formula:** SUM(price + freight_value) for order items belonging to delivered orders.
- **Data Source:** `fact_order_items`, `fact_orders`
- **Interpretation:** Core measure of business scale.

### Total Orders
- **Definition:** Count of unique completed (delivered) orders.
- **Formula:** COUNT(DISTINCT order_id) WHERE order_status = 'delivered'
- **Data Source:** `fact_orders`

### Average Order Value (AOV)
- **Definition:** Average revenue generated per order.
- **Formula:** Total Revenue / Total Orders
- **Data Source:** Derived from Total Revenue and Total Orders
- **Interpretation:** Higher AOV indicates greater average transaction value.

### Month-over-Month (MoM) Growth
- **Definition:** Percentage change in revenue vs. the previous calendar month.
- **Formula:** (Current Month Revenue − Previous Month Revenue) / Previous Month Revenue × 100
- **Data Source:** Monthly revenue aggregation via window function (LAG)

### Year-over-Year (YoY) Growth
- **Definition:** Percentage change in revenue vs. the same calendar month in the prior year.
- **Formula:** (Current Year Month Revenue − Prior Year Same Month Revenue) / Prior Year Same Month Revenue × 100
- **Data Source:** Monthly revenue pivoted by year

## Customer KPIs

### Repeat Purchase Rate
- **Definition:** Percentage of unique customers who placed more than one delivered order.
- **Formula:** (Customers with >1 order / Total unique customers) × 100
- **Data Source:** `fact_orders` joined to `dim_customer` via `customer_unique_id`
- **Note:** SQL result = 3.00%; Power BI DAX result = 2.91% (see assumptions.md)

### RFM Segment
- **Definition:** Customer segmentation based on Recency (days since last order), Frequency (order count), and Monetary (total spend), each scored 1–5 via quintiles.
- **Segments:** Champions, Loyal Customers, Potential Loyalists, New Customers, At Risk, Lost Customers.
- **Data Source:** `fact_orders`, `fact_order_items`, `dim_customer`

### Cohort Retention
- **Definition:** Percentage of a monthly customer cohort (grouped by first purchase month) that places another order in a later month.
- **Formula:** Active customers at month offset N / Total customers in cohort × 100
- **Data Source:** `fact_orders`, `dim_customer`

## Operations KPIs

### On-Time Delivery %
- **Definition:** Percentage of delivered orders that arrived on or before the estimated delivery date.
- **Formula:** (Orders delivered <= estimated date / Total delivered orders with a delivery date) × 100
- **Data Source:** `fact_orders`

### Average Delivery Days
- **Definition:** Average number of days between order purchase and customer delivery.
- **Formula:** AVG(order_delivered_customer_date − order_purchase_timestamp)
- **Data Source:** `fact_orders`

### Cancellation Rate
- **Definition:** Percentage of all orders (any status) that were cancelled.
- **Formula:** (Orders WHERE order_status = 'canceled' / Total orders) × 100
- **Data Source:** `fact_orders`

## Product KPIs

### Pareto Contribution
- **Definition:** Cumulative percentage of total revenue contributed by categories, ranked by revenue.
- **Formula:** Running SUM(category revenue) / Total revenue × 100, ranked descending
- **Data Source:** `fact_order_items`, `dim_product`, `dim_category_translation`
- **Finding:** 18 of 74 categories (24%) generate 80% of revenue.

## Target Methodology
All KPI targets in this project use a simplified "Actual × 1.10" (10% growth) benchmark for demonstration purposes. See `assumptions.md` for full detail.