# E-Commerce Business Intelligence & Customer Analytics Platform

An end-to-end BI project built on the Brazilian E-Commerce Public Dataset by Olist — covering data cleaning, relational database design, advanced SQL analytics, customer segmentation, and an interactive Power BI dashboard.

## Business Problem

Using ~100K real Olist orders, this project answers core business questions across sales, customer, product, and operations: Is revenue growing? Which customers and products drive the most value? Why do orders get delayed, and how does that affect customer satisfaction?

The objective is to transform raw transactional data into actionable business insights through data preprocessing, relational database design, SQL-based analysis, and interactive business intelligence dashboards.

## Tech Stack

- **Python** (Pandas, NumPy) — data profiling, preprocessing, and cleaning
- **MySQL** — relational database design, star schema, and data storage
- **SQL** — advanced joins, aggregations, sales analysis, cohort analysis, and RFM segmentation
- **Power BI** — interactive dashboards, business reporting, and visual analytics
- **DAX** — calculated measures and KPI development
- **Jupyter Notebook** — exploratory data analysis and preprocessing
- **PyCharm, Git/GitHub** — development environment and version control

## Architecture

Raw CSVs → Python (profiling & cleaning) → MySQL (star schema) → SQL analysis → Power BI dashboard

**Star schema:** `dim_customer`, `dim_seller`, `dim_product`, `dim_location`, `dim_category_translation` (dimensions) joined to `fact_orders`, `fact_order_items`, `fact_payments` (facts).

The dimensional model separates descriptive business attributes from transactional records, enabling structured analytical queries across customers, products, sellers, payments, and geographical locations.

## Key Findings

1. **Revenue grew steadily through 2017 but growth decelerated into 2018** — YoY growth fell from 745% (Jan, small base) to 53% (Aug), a normal maturation curve but worth monitoring.
2. **Repeat purchases are rare: only ~3% of customers place more than one order.** Cohort analysis confirms this — every monthly cohort drops from 100% to under 1% retention within the first month, with no recovery in later months. Revenue growth is acquisition-driven, not retention-driven.
3. **Late deliveries collapse customer satisfaction:** average review score is 4.29 for on-time orders vs. 2.57 for late orders — a 1.72-point (40%) drop tied to a single operational metric.
4. **Revenue is broadly distributed, not concentrated:** 18 of 74 product categories (24%) generate 80% of revenue — no single "hero category" dominates (top category is only 9% of total revenue).
5. **One seller drives a disproportionate share of delivery failures** — a 92% late-delivery rate against a platform average of 8%, with a correspondingly low 2.60 average review score.
6. **Freight cost scales sharply with distance from São Paulo** — customers in remote states (PB, RR, RO) pay 2.5–3x the freight of SP customers, reflecting seller concentration in the SP region.

## Dashboard Overview

The Power BI dashboard is organised into three interactive pages, providing a consolidated view of business performance across sales, products, customers, and delivery operations.

**Page 1 — Executive Overview:** Provides a high-level snapshot of overall business performance through five KPI cards: Total Revenue, Total Delivered Orders, Average Order Value (AOV), On-Time Delivery %, and Repeat Purchase Rate. It also includes a monthly revenue trend to track business growth over time, revenue distribution across product categories to identify major contributors, and revenue by state to understand geographical sales performance.

**Page 2 — Sales & Product Analytics:** Focuses on product-level revenue performance and sales distribution. Includes the Top 10 and Bottom 10 products by revenue to identify high-performing and low-performing products, along with a price vs. revenue scatter plot to examine the relationship between product pricing and revenue generation.

**Page 3 — Operations & Delivery:** Evaluates order fulfilment efficiency through On-Time Delivery %, Average Delivery Days, and Cancellation Rate KPI cards. Includes a comparison of average customer review scores across delivery statuses (On Time, Late, and Not Delivered) to understand how delivery outcomes relate to customer satisfaction and identify potential operational bottlenecks.

### Dashboard Screenshots

**Page 1 — Executive Overview**

![Executive Overview](powerbi/screenshots/executive_overview.png)

**Page 2 — Sales & Product Analytics**

![Sales & Product Analytics](powerbi/screenshots/sales_product_analytics.png)

**Page 3 — Operations & Delivery**

![Operations & Delivery](powerbi/screenshots/operations_delivery.png)

## Project Structure

```text
E-CommerceIntel/
├── data/
│   ├── raw/
│   └── cleaned/
├── python/
│   ├── 01_data_profiling.ipynb
│   └── 02_data_cleaning.ipynb
├── sql/
│   ├── 01_database_schema.sql
│   ├── 02_data_quality.sql
│   ├── 04_sales_analysis.sql
│   ├── 06_product_analysis.sql
│   ├── 08_delivery_analysis.sql
│   ├── 10_cohort_analysis.sql
│   ├── 11_rfm_analysis.sql
│   └── 12_kpi_analysis.sql
├── powerbi/
│   ├── Ecommerce_BI_Dashboard.pbix
│   └── screenshots/
│       ├── executive_overview.png
│       ├── sales_product_analytics.png
│       └── operations_delivery.png
├── documentation/
│   ├── assumptions.md
│   ├── data_quality.md
│   ├── data_dictionary.md
│   └── kpi_dictionary.md
└── README.md
```

## Assumptions & Limitations

See `documentation/assumptions.md` and `documentation/data_quality.md` for full detail.

Key points:

- KPI targets use a simplified 10%-growth placeholder methodology and should not be interpreted as established industry benchmarks.
- The Olist dataset has no product cost data, so profit and profit margin metrics are not calculated.
- Seller-level late-delivery percentage is documented in SQL only due to a DAX cross-table filtering limitation in Power BI.
- The analysis is based on historical Olist transactional data and may not represent current e-commerce market conditions.

## How to Run

1. Download the [Olist dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) into `data/raw/`.
2. Install the required Python dependencies: `pip install pandas numpy jupyter sqlalchemy pymysql`.
3. Run `python/01_data_profiling.ipynb` and `python/02_data_cleaning.ipynb` in order.
4. Set up a local MySQL database named `ecommerce_bi`.
5. Configure your MySQL connection using your local credentials.
6. Run the SQL scripts in `sql/` in numbered order to build the schema, perform data quality checks, and execute the business analysis.
7. Open `powerbi/Ecommerce_BI_Dashboard.pbix` in Power BI Desktop and refresh the MySQL connection using your own credentials.

## Future Improvements

- Automate the ETL pipeline for scheduled data updates.
- Develop predictive models for customer churn and repeat purchase probability.
- Build delivery-delay prediction models to identify potential fulfilment risks.
- Extend customer segmentation with customer lifetime value analysis.
- Integrate profitability analysis when product cost data becomes available.

## Dataset

[Brazilian E-Commerce Public Dataset by Olist — Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)

---

**Built using Python, MySQL, SQL, and Power BI.**