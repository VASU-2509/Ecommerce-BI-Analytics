# E-Commerce Business Intelligence & Customer Analytics Platform

An end-to-end BI project built on the Brazilian E-Commerce Public Dataset by Olist — covering data cleaning, relational database design, advanced SQL analytics, and an interactive Power BI dashboard.

## Business Problem

Using ~100K real Olist orders, this project answers core business questions across sales, customer, product, and operations: Is revenue growing? Which customers and products drive the most value? Why do orders get delayed, and how does that affect customer satisfaction?

## Tech Stack

- **Python** (Pandas, NumPy) — data profiling and cleaning
- **MySQL** — relational database, star schema, advanced SQL analytics
- **Power BI** — DAX measures, interactive 3-page dashboard
- **PyCharm, Git/GitHub**

## Architecture

Raw CSVs → Python (profiling & cleaning) → MySQL (star schema) → SQL analysis → Power BI dashboard

**Star schema:** `dim_customer`, `dim_seller`, `dim_product`, `dim_location`, `dim_category_translation` (dimensions) joined to `fact_orders`, `fact_order_items`, `fact_payments` (facts).

## Key Findings

1. **Revenue grew steadily through 2017 but growth decelerated into 2018** — YoY growth fell from 745% (Jan, small base) to 53% (Aug), a normal maturation curve but worth monitoring.
2. **Repeat purchases are rare: only ~3% of customers place more than one order.** Cohort analysis confirms this — every monthly cohort drops from 100% to under 1% retention within the first month, with no recovery in later months. Revenue growth is acquisition-driven, not retention-driven.
3. **Late deliveries collapse customer satisfaction:** average review score is 4.29 for on-time orders vs. 2.57 for late orders — a 1.72-point (40%) drop tied to a single operational metric.
4. **Revenue is broadly distributed, not concentrated:** 18 of 74 product categories (24%) generate 80% of revenue — no single "hero category" dominates (top category is only 9% of total revenue).
5. **One seller drives a disproportionate share of delivery failures** — a 92% late-delivery rate against a platform average of 8%, with a correspondingly low 2.60 average review score.
6. **Freight cost scales sharply with distance from São Paulo** — customers in remote states (PB, RR, RO) pay 2.5–3x the freight of SP customers, reflecting seller concentration in the SP region.

## Dashboard Overview

**Page 1 — Executive Overview:** Revenue, Orders, AOV, On-Time Delivery %, Repeat Purchase Rate KPI cards; monthly revenue trend; revenue by category; revenue by state.

**Page 2 — Sales & Product Analytics:** Top 10 and bottom 10 products by revenue; price vs. revenue relationship.

**Page 3 — Operations & Delivery:** On-Time Delivery %, Average Delivery Days, Cancellation Rate KPI cards; delivery delay vs. review score comparison.

Screenshots: see `powerbi/screenshots/`

## Project Structure
```
E-CommerceIntel/
├── data/
│ ├── raw/
│ └── cleaned/
├── python/
│ ├── 01_data_profiling.ipynb
│ └── 02_data_cleaning.ipynb
├── sql/
│ ├── 01_database_schema.sql
│ ├── 02_data_quality.sql
│ ├── 04_sales_analysis.sql
│ ├── 06_product_analysis.sql
│ ├── 08_delivery_analysis.sql
│ ├── 10_cohort_analysis.sql
│ ├── 11_rfm_analysis.sql
│ └── 12_kpi_analysis.sql
├── powerbi/
│ └── screenshots/
├── documentation/
│ ├── assumptions.md
│ ├── data_quality.md
│ ├── data_dictionary.md
│ └── kpi_dictionary.md
└── README.md
```

## Assumptions & Limitations

See `documentation/assumptions.md` and `documentation/data_quality.md` for full detail. Key points: KPI targets use a simplified 10%-growth placeholder methodology; the Olist dataset has no product cost data, so profit/margin metrics are not calculated; seller-level late-delivery percentage is documented in SQL only due to a DAX cross-table filtering limitation in Power BI.

## How to Run

1. Download the [Olist dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) into `data/raw/`
2. Run `python/01_data_profiling.ipynb` and `python/02_data_cleaning.ipynb` in order
3. Set up a local MySQL database named `ecommerce_bi`
4. Run the SQL scripts in `sql/` in numbered order to build the schema and run the analysis
5. Open the Power BI file and refresh the MySQL connection with your own credentials
