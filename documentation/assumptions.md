# Assumptions

## Data Scope
- Revenue, order counts, and AOV are calculated only on orders with `order_status = 'delivered'`. Non-delivered orders (cancelled, unavailable, processing, etc.) are excluded from all financial KPIs to avoid overstating business performance.
- The dataset spans September 2016 to August 2018. September–December 2016 data is sparse (as few as 1 order in some months) and is excluded from trend/growth analysis (MoM, YoY) to avoid misleading percentage swings from a near-zero base.
- 2018 data ends in August; YoY comparisons for Sep–Dec are not possible and are treated as a dataset limitation, not a business event.

## KPI Targets
- All KPI targets in the KPI summary table use a simple "Actual × 1.10" (10% growth) placeholder methodology, per the project's Historical Benchmark approach. These are illustrative targets for demonstrating the actual-vs-target-vs-variance framework, not researched business targets.
- Repeat Purchase Rate and Cancellation Rate targets follow the same 1.10 multiplier convention despite being percentage metrics, for consistency across the KPI table.

## Customer Identity
- Customer-level analysis (RFM, cohort retention) uses `customer_unique_id`, not `customer_id`, since Olist assigns a new `customer_id` to every order even for repeat customers. `customer_unique_id` is the true person-level identifier.

## Cross-Tool Validation
- Repeat Purchase Rate calculated in SQL (3.00%) and in Power BI DAX (2.91%) differ slightly due to differences in how `SUMMARIZE` establishes filter context versus a SQL subquery join. Both are directionally consistent; the SQL figure is treated as the source of truth in written findings.

## Power BI Scope Limitation
- Seller-level late-delivery-percentage was calculated successfully in SQL but could not be reliably replicated in DAX due to a lack of a direct relationship between `fact_order_items` (seller_id) and `fact_orders` (delivery status) in the star schema. This analysis is documented as SQL-only; the Power BI dashboard shows seller-level review scores without the late-delivery percentage.

## Financial Metrics
- The Olist dataset does not include product cost data. "Profit" and "Margin" KPIs from the original project scope are not calculated, since no real cost basis exists — including a fabricated cost assumption was judged worse than omitting the metric.