# Data Dictionary

## Dimension Tables

### dim_customer
| Column | Type | Description |
|---|---|---|
| customer_id | VARCHAR(50), PK | Order-level customer identifier (unique per order, not per person) |
| customer_unique_id | VARCHAR(50) | True person-level identifier; use this for customer-level analysis |
| customer_zip_code_prefix | INT | First digits of customer's zip code |
| customer_city | VARCHAR(100) | Customer's city |
| customer_state | VARCHAR(10) | Customer's Brazilian state abbreviation |

### dim_seller
| Column | Type | Description |
|---|---|---|
| seller_id | VARCHAR(50), PK | Unique seller identifier |
| seller_zip_code_prefix | INT | First digits of seller's zip code |
| seller_city | VARCHAR(100) | Seller's city |
| seller_state | VARCHAR(10) | Seller's Brazilian state abbreviation |

### dim_product
| Column | Type | Description |
|---|---|---|
| product_id | VARCHAR(50), PK | Unique product identifier |
| product_category_name | VARCHAR(100) | Category name (Portuguese); "unknown" if missing |
| product_name_lenght | FLOAT | Character length of product name; 0 if not recorded |
| product_description_lenght | FLOAT | Character length of description; 0 if not recorded |
| product_photos_qty | FLOAT | Number of listing photos; 0 if not recorded |
| product_weight_g | FLOAT | Product weight in grams |
| product_length_cm / product_height_cm / product_width_cm | FLOAT | Product dimensions in cm |

### dim_location
| Column | Type | Description |
|---|---|---|
| geolocation_zip_code_prefix | INT, PK | Zip code prefix (deduplicated, one row per zip) |
| geolocation_lat / geolocation_lng | FLOAT | Average latitude/longitude for the zip |
| geolocation_city / geolocation_state | VARCHAR | City/state for the zip |

### dim_category_translation
| Column | Type | Description |
|---|---|---|
| product_category_name | VARCHAR(100), PK | Category name in Portuguese |
| product_category_name_english | VARCHAR(100) | English translation |

## Fact Tables

### fact_orders
**Grain:** one row = one order
| Column | Type | Description |
|---|---|---|
| order_id | VARCHAR(50), PK | Unique order identifier |
| customer_id | VARCHAR(50), FK | Links to dim_customer |
| order_status | VARCHAR(30) | delivered, shipped, canceled, unavailable, invoiced, processing, created, approved |
| order_purchase_timestamp | DATETIME | When the order was placed |
| order_approved_at | DATETIME | When payment was approved (nullable) |
| order_delivered_carrier_date | DATETIME | When handed to carrier (nullable) |
| order_delivered_customer_date | DATETIME | When received by customer (nullable) |
| order_estimated_delivery_date | DATETIME | Estimated delivery date shown to customer |
| review_score | INT | 1–5 rating (merged from reviews, most recent per order) |
| review_creation_date / review_answer_timestamp | DATETIME | Review timing fields |

### fact_order_items
**Grain:** one row = one product line within an order
| Column | Type | Description |
|---|---|---|
| order_id | VARCHAR(50), PK (composite), FK | Links to fact_orders |
| order_item_id | INT, PK (composite) | Line item number within the order |
| product_id | VARCHAR(50), FK | Links to dim_product |
| seller_id | VARCHAR(50), FK | Links to dim_seller |
| shipping_limit_date | DATETIME | Seller's shipping deadline |
| price | FLOAT | Item price (excludes freight) |
| freight_value | FLOAT | Shipping cost for this item |

### fact_payments
**Grain:** one row = one payment record
| Column | Type | Description |
|---|---|---|
| order_id | VARCHAR(50), PK (composite), FK | Links to fact_orders |
| payment_sequential | INT, PK (composite) | Sequence number if multiple payments |
| payment_type | VARCHAR(30) | credit_card, boleto, voucher, debit_card |
| payment_installments | INT | Number of installments |
| payment_value | FLOAT | Amount for this payment |