# Olist ML-Ready Datasets: Data Dictionary

Generated automatically by `olist_data_preparation.ipynb` from `olist.db`.

## Files
| File | Rows | Columns | Grain |
|---|---|---|---|
| `orders_ml_ready.csv` / `.parquet` | 96,455 | 37 | 1 row per delivered order |
| `customers_rfm_ml_ready.csv` / `.parquet` | 93,335 | 15 | 1 row per real customer |
| `kpis.csv`, `monthly_revenue.csv`, `state_revenue.csv`, `category_pareto.csv`, `payment_mix.csv` | n/a | n/a | KPI tables for the dashboard |

## Definitions used across the project
- **Order:** `order_status = 'delivered'` only.
- **Customer:** `customer_unique_id` (not `customer_id`).
- **Revenue:** sum of item `price` (freight excluded).

## Known data limitations
- Dates have **no time of day**: hour-level features do not exist.
- Late 2016 has very few orders; start trend charts at 2017-01.
- 3.0% of customers placed more than one order, so repeat-purchase is a rare class.
- 2.2% of customers purchased on more than one distinct day.
- `avg_review_score` and `review_score` are null for customers/orders without a review.

## `orders_ml_ready`: columns and leakage rules

### Identifiers and timestamps (do not feed raw IDs to models)
| Column | Type | Nulls | Description |
|---|---|---|---|
| `order_id` | object | 0 | Order identifier (unique) |
| `customer_unique_id` | object | 0 | Real customer identifier (use this to count customers) |
| `customer_city` | object | 0 | Customer city |
| `order_purchase_timestamp` | object | 0 | Purchase date (no time of day in this dataset) |
| `order_approved_at` | object | 14 | Payment approval date |
| `order_delivered_carrier_date` | object | 1 | Date handed to the carrier |
| `order_delivered_customer_date` | object | 0 | Date delivered to the customer |
| `order_estimated_delivery_date` | object | 0 | Estimated delivery date shown at purchase |

### Order-time features (no nulls; known when the order is placed or approved)
| Column | Type | Nulls | Description |
|---|---|---|---|
| `customer_state` | object | 0 | Customer state (2-letter code) |
| `primary_seller_state` | object | 0 | State of the seller of the most expensive item |
| `is_same_state` | int64 | 0 | 1 if customer and primary seller are in the same state |
| `purchase_month` | int64 | 0 | Month of purchase (1-12) |
| `purchase_dayofweek` | int64 | 0 | Day of week of purchase (0 = Sunday) |
| `approval_days` | float64 | 0 | Days between purchase and payment approval |
| `estimated_delivery_days` | float64 | 0 | Estimated delivery time in days, from purchase |
| `items_value` | float64 | 0 | Sum of item prices in the order (revenue, excludes freight) |
| `freight_total` | float64 | 0 | Total shipping cost of the order |
| `freight_ratio` | float64 | 0 | freight_total / items_value |
| `n_items` | int64 | 0 | Number of items in the order |
| `n_products` | int64 | 0 | Number of distinct products |
| `n_sellers` | int64 | 0 | Number of distinct sellers |
| `total_weight_g` | float64 | 0 | Total product weight (g) |
| `max_weight_g` | float64 | 0 | Weight of the heaviest product (g) |
| `total_volume_cm3` | float64 | 0 | Total product volume (cm3) |
| `payment_total` | float64 | 0 | Total amount paid (items + freight) |
| `installments` | float64 | 0 | Maximum number of instalments used |
| `n_payments` | float64 | 0 | Number of payment records |
| `main_payment_type` | object | 0 | Payment method with the highest value in the order |
| `used_voucher` | float64 | 0 | 1 if any part was paid by voucher |
| `credit_card_value` | float64 | 0 | Amount paid by credit card |
| `category` | object | 0 | Category of the most expensive item |

### Post-delivery columns (known only after delivery)
Use only for analysis or for review prediction. **Never** as features when predicting delivery delay.

| Column | Type | Nulls | Description |
|---|---|---|---|
| `delivery_days` | float64 | 0 | Days from purchase to delivery (known only after delivery) |
| `delay_days` | float64 | 0 | Days late (+) or early (-) vs the estimate (known only after delivery) |

### Targets and review columns
Filter `has_review == 1` before training any review model.

| Column | Type | Nulls | Description |
|---|---|---|---|
| `is_late_delivery` | int64 | 0 | Target flag: 1 if delay_days > 0 |
| `review_score` | float64 | 645 | Mean review score 1-5 (null when no review) |
| `is_low_review` | float64 | 645 | Target flag: 1 if review_score <= 2 (null when no review) |
| `has_review` | int64 | 0 | 1 if the order has a review |

## `customers_rfm_ml_ready`: columns
| Column | Type | Nulls | Description |
|---|---|---|---|
| `customer_unique_id` | object | 0 | Real customer identifier |
| `customer_state` | object | 0 | Customer state |
| `n_orders` | int64 | 0 | Number of delivered orders (Frequency) |
| `n_purchase_days` | int64 | 0 | Number of distinct purchase days |
| `is_repeat_customer` | int64 | 0 | 1 if n_orders > 1 |
| `recency_days` | float64 | 0 | Days since last order, relative to the latest order in the data (Recency) |
| `total_spent` | float64 | 0 | Total item value across orders (Monetary) |
| `total_freight` | float64 | 0 | Total shipping paid |
| `avg_order_value` | float64 | 0 | Average order value |
| `avg_items_per_order` | float64 | 0 | Average items per order |
| `avg_review_score` | float64 | 602 | Mean review score (null when no review) |
| `avg_delay_days` | float64 | 0 | Mean delay vs estimate (days) |
| `pct_late_orders` | float64 | 0 | Share of the customer's orders delivered late |
| `first_order_date` | object | 0 | Date of first order |
| `last_order_date` | object | 0 | Date of last order |

> These columns summarise **all** of a customer's orders. Do not use them as features for a target derived from the same orders (for example total spend). For a customer-value model, build features from the customer's **first order** only.

## Recommended train/test split
Chronological split on `order_purchase_timestamp`: **train < 2018-06-01** (77,852 orders, 80.7%), **test >= 2018-06-01** (18,603 orders, 19.3%).
Fit encoders and scalers inside an `sklearn.pipeline.Pipeline` on the training data only.

## Cleaning log
| Step | Rows remaining |
|---|---|
| start (delivered orders) | 96,478 |
| drop missing dates / payment (removed 9) | 96,469 |
| keep delivery_days in [0, 180] (removed 14) | 96,455 |
