# Data Quality Findings & Cleaning Log

## Issues Found During Profiling

### 1. Geolocation duplicates
- **Finding:** `olist_geolocation_dataset.csv` had 261,831 duplicate rows out of 1,000,163 (multiple lat/lng entries per zip code).
- **Fix:** Collapsed to one row per `geolocation_zip_code_prefix` by averaging lat/lng and taking the first city/state value. Result: 19,015 unique zip-level rows.

### 2. Missing delivery/approval dates in orders
- **Finding:** 160 orders missing `order_approved_at`, 1,783 missing `order_delivered_carrier_date`, 2,965 missing `order_delivered_customer_date`.
- **Investigation:** Cross-checked against `order_status` — the vast majority belong to orders that were `shipped`, `canceled`, `unavailable`, `invoiced`, `processing`, `created`, or `approved` (i.e., never completed the delivery lifecycle), so missing dates are expected, not errors.
- **Anomaly:** 8 orders are marked `order_status = 'delivered'` but have no `order_delivered_customer_date`. This is a genuine data inconsistency (~0.008% of orders). Not corrected or imputed — flagged and left as-is; excluded automatically from delivery-time calculations by requiring a non-null delivery date.

### 3. Duplicate reviews per order
- **Finding:** 99,224 review rows exist for only 98,673 unique `order_id`s — 551 orders have more than one review.
- **Fix:** Kept the most recent review per order (by `review_answer_timestamp`), dropping 551 older duplicate reviews.

### 4. Missing product attributes
- **Finding:** 610 products missing `product_category_name` (and related name/description length, photo count fields); 2 products missing physical dimensions (weight, length, height, width).
- **Fix:** Category filled with `"unknown"`. Name length, description length, and photo count filled with `0` (absence of listing metadata, not a missing measurement). The 2 rows missing dimensions were filled with the column median.

### 5. Date columns stored as text
- **Finding:** All timestamp columns across `orders` and `order_reviews` were loaded as strings, not datetime.
- **Fix:** Converted via `pd.to_datetime()` before any date-based calculation.

## Tables with No Issues
`customers`, `order_items`, `order_payments`, `sellers`, `category_translation` had no missing values and no duplicate rows in profiling.