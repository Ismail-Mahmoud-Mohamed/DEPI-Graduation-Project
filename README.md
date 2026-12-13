# Olist E-Commerce Customer Intelligence Platform

> An end-to-end analytics project on the Olist Brazilian e-commerce dataset — data preparation, SQL Server analysis, exploratory analysis, predictive modeling, and a Power BI-ready KPI layer.

This repository contains the deliverables of a **DEPI graduation project**. It follows the full analytics lifecycle: from seven raw CSV tables to validated ML-ready datasets, a relational SQL Server database, statistical audits, exploratory visualizations, trained machine learning models, and dashboard KPI tables.

---

## Table of Contents

- [Project Overview](#project-overview)
- [Business Problem](#business-problem)
- [Project Objectives](#project-objectives)
- [Dataset Description](#dataset-description)
- [Tools & Technologies](#tools--technologies)
- [Project Structure](#project-structure)
- [Data Cleaning & Preparation](#data-cleaning--preparation)
- [Exploratory Data Analysis](#exploratory-data-analysis)
- [Data Analysis & Methodology](#data-analysis--methodology)
- [Modeling Results](#modeling-results)
- [Dashboard & Visualizations](#dashboard--visualizations)
- [Key Findings & Insights](#key-findings--insights)
- [How to Use the Project](#how-to-use-the-project)
- [Project Status & Limitations](#project-status--limitations)
- [Future Improvements](#future-improvements)
- [Documentation & References](#documentation--references)

---

## Project Overview

The project analyzes marketplace operations, revenue, customers, payments, and delivery performance, then uses the same cleaned data to build predictive models for three business questions:

| Area | Delivered work |
|---|---|
| Data preparation | Python + SQLite pipeline producing two analysis-ready datasets and five KPI tables |
| SQL analysis | SQL Server database with 7 related tables and 12 analytical queries |
| Statistical auditing | Schema, duplicate, missing-value, outlier, and consistency checks |
| Exploratory analysis | Revenue, Pareto, geography, payments, delivery, and customer behavior visuals |
| Machine learning | Delivery time, late delivery, and customer dissatisfaction models |
| Dashboard layer | Aggregated KPI files prepared for Power BI |

**Project snapshot**

| Item | Value |
|---|---|
| Domain | E-commerce / marketplace analytics (Brazil) |
| Analysis universe | 96,455 delivered orders and 93,335 unique customers |
| KPI trend period | October 2016 – August 2018 |
| Merchandise revenue | R$ 13,217,017.12 (item prices, freight excluded) |
| Average order value | R$ 137.03 |
| Average review score | 4.16 / 5 |
| Late-delivery rate (KPI file) | 6.76% |
| Primary tools | Python, SQL Server (T-SQL), Power BI data layer |

> All monetary values in this project are in Brazilian reais (BRL) and are shown as **R$**.

---

## Business Problem

Olist is a Brazilian marketplace that connects small sellers to customers across the country. The dataset exposes several operational and commercial questions:

- **Revenue is concentrated.** A small number of product categories, states, and customers generate most of the marketplace revenue, creating concentration risk.
- **Delivery performance is linked to satisfaction.** Late orders receive substantially lower review scores than on-time or early orders, so delivery reliability is a customer-experience issue, not only a logistics issue.
- **Late orders are rare but costly.** Because late deliveries are a minority class, simple accuracy is misleading and models must be evaluated with imbalance-aware metrics.
- **Decision-makers need a single source of truth.** Revenue, order counts, customer counts, and delivery KPIs must be defined consistently across SQL, notebooks, machine learning, and dashboards.

The project addresses these problems with a shared, validated data foundation and business-focused analysis.

---

## Project Objectives

1. Build a reproducible pipeline that converts the raw Olist CSVs into validated, analysis-ready tables.
2. Document every definition and cleaning decision so that all team outputs stay consistent.
3. Load the data into SQL Server and answer core commercial and operational questions with T-SQL.
4. Audit data quality statistically before modeling, without silently deleting or imputing valid business observations.
5. Explore revenue, category, customer, payment, geographic, and delivery patterns.
6. Train and evaluate models for delivery duration, late-delivery risk, and customer dissatisfaction.
7. Prevent data leakage by using only information available at the prediction time.
8. Prepare a clean KPI layer for Power BI reporting.

---

## Dataset Description

The project uses a **pre-processed variant** of the public Olist Brazilian e-commerce dataset, supplied as seven CSV tables in `Dataset/`.

| File | Grain | Rows | Columns | Notes |
|---|---|---:|---:|---|
| `olist_customers_dataset.csv` | One row per `customer_id` | 99,441 | 4 | `customer_unique_id` identifies the real customer |
| `olist_orders_dataset.csv` | One row per order | 99,441 | 10 | Includes derived `Actual_Delivery_Days` and `Delivery_Status` |
| `olist_order_items_dataset.csv` | One row per order item | 112,650 | 8 | Includes derived `Total_Item_Value` and `Freight_Ratio` |
| `olist_order_payments_dataset.csv` | One row per payment record | 103,886 | 5 | Multiple payment rows per order are possible |
| `olist_order_reviews_dataset.csv` | One row per review | 99,224 | 3 | Simplified: `review_id`, `order_id`, `review_score` |
| `olist_products_dataset.csv` | One row per product | 32,951 | 4 | Weight, volume, and category only |
| `olist_sellers_dataset.csv` | One row per seller | 3,095 | 3 | Seller city and state |

**Definitions used throughout the project**

- **Order:** only records with `order_status = 'delivered'` are used for analysis and modeling.
- **Customer:** identified by `customer_unique_id`, not `customer_id`, because `customer_id` changes with every order.
- **Revenue:** the sum of item `price` values; freight is tracked separately and excluded from revenue.
- **Late delivery:** the order was delivered after its estimated delivery date.
- **RFM recency:** days since the customer's last order, measured against the latest order date in the dataset.

**Known data limitations**

- Dates contain **no time of day**, so hour-level features cannot be created.
- Order volume in late 2016 is very small; trend analysis starts from **January 2017**.
- Only **3.0%** of customers placed more than one order, and **2.2%** purchased on more than one distinct day, so repeat purchase is a rare class.
- Review scores are missing for some orders and customers (645 orders and 602 customers in the ML-ready tables).
- The supplied variant has no geolocation table and no raw review comment text.
- Payment data is transaction-level and was aggregated to the **main payment method per order**.

The full column-level documentation is available in `Machine Learning project/data/DATA_DICTIONARY (1).md`.

---

## Tools & Technologies

| Layer | Tools |
|---|---|
| Data preparation | Python, pandas, NumPy, SQLite |
| Statistical analysis | pandas, SciPy |
| Visualization (EDA) | Matplotlib, Seaborn |
| Machine learning | scikit-learn 1.6.1, XGBoost, Joblib |
| Data formats | CSV, Parquet (`pyarrow`), Joblib artifacts |
| Database | Microsoft SQL Server, T-SQL (SSMS) |
| Business intelligence | Power BI (KPI data layer) |
| Environment | Jupyter Notebook / Google Colab (CPU runtime) |
| Version control | Git and GitHub |

> The machine learning notebooks were designed to run on **Google Colab with a CPU runtime**; no GPU or Google Drive connection is required.

---

## Project Structure

Folder and file names below are shown exactly as they exist in the repository.

```text
Final_Project_DEPI/
|
├── Dataset/                                  # Seven raw Olist CSV tables
│   ├── olist_customers_dataset.csv
│   ├── olist_orders_dataset.csv
│   ├── olist_order_items_dataset.csv
│   ├── olist_order_payments_dataset.csv
│   ├── olist_order_reviews_dataset.csv
│   ├── olist_products_dataset.csv
│   └── olist_sellers_dataset.csv
|
├── Olist/
│   └── olist_data_preparation.ipynb          # SQLite staging, aggregation, ML-ready exports, KPIs
|
├── SQL/
│   ├── 01_setup_olist.sql                    # Database, tables, bulk load, keys, indexes
│   └── 02_queries_olist.sql                  # 12 analytical queries
|
├── Clean-EDA-VIsual/
│   ├── 01_Data_Cleaning_and_Statistics (1).ipynb
│   └── 02_EDA_and_Visualization (1).ipynb
|
├── Machine Learning project/
│   ├── 03_ML_Data_Preparation .ipynb
│   ├── 04_ML_Model_Development_ipynb .ipynb
│   ├── ReadME.MD                             # ML execution guide
│   ├── requirements .txt
│   ├── data/
│   │   ├── orders_ml_ready (1).parquet
│   │   ├── customers_rfm_ml_ready (1).parquet
│   │   └── DATA_DICTIONARY (1).md
│   ├── trained_models/                       # 8 Joblib model artifacts
│   ├── evaluation_reports/                   # 27 metric, comparison, and chart files
│   ├── olist_preprocessing_outputs.zip
│   └── olist_late_enhanced_outputs.zip
|
├── power pi part/                            # Power BI data layer
│   ├── orders_ml_ready (1).csv
│   ├── customers_rfm_ml_ready (1).csv
│   └── 5 kpis files/
│       ├── kpis.csv
│       ├── monthly_revenue.csv
│       ├── state_revenue.csv
│       ├── category_pareto.csv
│       └── payment_mix.csv
|
├── Machine Learning project.zip              # Archived copy of the ML deliverables
├── Olist_SQL_Project.zip.zip                 # Archived copy of the SQL scripts
├── power pi part.zip                         # Archived copy of the dashboard data layer
├── دليل العرض والتوثيق التحليلي - مشروع Olist E-Commerce.pdf
└── ميار.txt                                  # SQL Server deliverables guide
```

| Folder | Purpose |
|---|---|
| `Dataset/` | Raw source tables (read-only inputs) |
| `Olist/` | Main data preparation pipeline and data dictionary generation |
| `SQL/` | SQL Server database creation, data loading, and analysis |
| `Clean-EDA-VIsual/` | Data audit, cleaning decisions, and exploratory visuals |
| `Machine Learning project/` | ML data preparation, model development, artifacts, and reports |
| `power pi part/` | Order/customer extracts and KPI tables for Power BI |

---

## Data Cleaning & Preparation

The pipeline in `Olist/olist_data_preparation.ipynb` stages the CSVs in SQLite, aggregates transaction-level tables, validates the outputs, and exports analysis-ready files.

**Pipeline stages**

1. Setup and configuration
2. Inspect raw files
3. Load raw CSVs into SQLite (date parsing, text normalization, indexes)
4. Raw data quality audit
5. Per-order aggregation of items, payments, reviews, and primary item
6. Build `orders_clean` with SQL
7. Clean `orders_ml` in pandas with an explicit cleaning log
8. Build `customers_summary` with RFM features
9. Run automated validation checks
10. Compute business KPIs
11. Export datasets and generate the data dictionary

**Key design rules**

- **Aggregate before joining.** `order_items`, `order_payments`, and `order_reviews` contain multiple rows per order; each is collapsed to one row per `order_id` before joining to avoid inflated revenue.
- **Customer = `customer_unique_id`.**
- **Order = delivered only.**
- **Revenue = item `price`**, with freight stored separately as `freight_total`.
- Dates are normalized to ISO format, and `payment_type` is converted to lower snake case.
- Categorical gaps are filled with `"unknown"`; numeric gaps are filled with `0` only where zero has a true business meaning.

**Cleaning log**

| Step | Rows remaining |
|---|---:|
| Starting point: delivered orders | 96,478 |
| Drop missing dates / payment | 96,469 |
| Keep `delivery_days` within 0–180 days | 96,455 |

**Automated validation**

| Check | Why it matters |
|---|---|
| No duplicate orders or customers | Prevents join fan-out |
| Revenue matches the raw `order_items` total | Proves aggregation did not inflate revenue |
| Customer totals equal order totals | Keeps both tables consistent |
| No constant (dead) columns | Catches broken flags |
| Payment flags are not all zero | Catches text-matching errors |

**Exported ML-ready datasets**

| Output | Rows | Columns | Grain |
|---|---:|---:|---|
| `orders_ml_ready` | 96,455 | 37 | One row per delivered order |
| `customers_rfm_ml_ready` | 93,335 | 15 | One row per real customer |

The five KPI tables (`kpis.csv`, `monthly_revenue.csv`, `state_revenue.csv`, `category_pareto.csv`, `payment_mix.csv`) are computed from the same cleaned order table, so their totals match the exports.

---

## Exploratory Data Analysis

`Clean-EDA-VIsual/01_Data_Cleaning_and_Statistics (1).ipynb` performs a read-only statistical audit of the ML-ready inputs: schema and completeness, duplicate analysis, descriptive statistics, IQR outlier flags, domain and consistency checks, and column-level cleaning decisions. It deliberately applies **no global imputation, clipping, or row deletion**; audited copies are written when the notebook runs.

`Clean-EDA-VIsual/02_EDA_and_Visualization (1).ipynb` produces the visual analysis:

| Section | Analysis |
|---|---|
| 1 | Monthly revenue and average order value (AOV), starting January 2017 |
| 2 | Category Pareto concentration |
| 3 | Customer Pareto concentration |
| 4 | Revenue by state across all supplied states |
| 5 | Payment types and installment behavior |
| 6 | Delivery time versus review scores |
| 7 | Customer spending before and after a `log1p` transformation |
| 8 | Pearson correlation matrices |
| 9 | Repeat versus single-order customers |
| 10 | Five dynamically calculated business insights |

The visualization notebook validates its source files against the KPI tables before producing charts; all ten validation checks passed. Outputs such as `M3_cleaning_reports/` and `M3_Visualizations/` are generated at runtime and are not committed to the repository.

---

## Data Analysis & Methodology

### 1. SQL Server Analysis

`SQL/01_setup_olist.sql` creates the `OlistDB` database, defines seven tables, bulk-loads the CSV files, adds foreign keys and indexes, and verifies row counts against expected totals.

| Table | Primary key | Foreign keys |
|---|---|---|
| `dbo.customers` | `customer_id` | — |
| `dbo.orders` | `order_id` | `customer_id` → `customers` |
| `dbo.order_items` | `order_id`, `order_item_id` | `order_id` → `orders`; `product_id` → `products`; `seller_id` → `sellers` |
| `dbo.order_payments` | `order_id`, `payment_sequential` | `order_id` → `orders` |
| `dbo.order_reviews` | — (clustered index on `order_id`) | `order_id` → `orders` |
| `dbo.products` | `product_id` | — |
| `dbo.sellers` | `seller_id` | — |

Indexes cover order dates, customer lookups, product and seller joins, unique customers, and review lookups.

`SQL/02_queries_olist.sql` contains 12 analytical queries organized in three groups:

| Group | Queries |
|---|---|
| Business overview | Order status distribution; late-shipment share; payment-method mix and value |
| Revenue, product, and geography | Monthly revenue and AOV; top categories; state-level demand and delay; delivery status versus review score; top 3 sellers per state |
| Advanced analysis | Month-over-month revenue growth and running total; repeat-customer segmentation; category Pareto; freight-to-price ratio by category |

### 2. Machine Learning Methodology

The preparation notebook identified five potential business problems, with leakage-safe target and feature definitions. Three are fully developed and evaluated in this repository.

| Business problem | ML type | Target | Models | Status |
|---|---|---|---|---|
| Delivery time prediction | Regression | `delivery_days` | Random Forest, XGBoost | Reported |
| Late delivery prediction | Binary classification | `is_late_delivery` | Logistic Regression, XGBoost | Reported |
| Customer dissatisfaction | Binary classification | `is_low_review` | Logistic Regression (L1), XGBoost | Reported |
| Repeat purchase prediction | Binary classification | `repeat_within_90_days` | Defined in preparation | Not reported |
| Customer segmentation | Clustering | No target (RFM) | Defined for K-Means / GMM | Not reported |

**Workflow**

- Data understanding, profiling, and granularity checks.
- Feature-role classification and explicit leakage audit.
- Feature engineering: calendar and cyclical encodings, item value, weight and volume, shipping route, and seller-state features.
- **Chronological** train/validation/test splits to prevent future information from leaking into training.
- Preprocessing fitted on training data only: median imputation, robust scaling, log transforms, rare-category grouping, and one-hot encoding.
- Class weighting for imbalanced targets.
- Model comparison on validation data; the test set is used only for the final evaluation.
- Threshold optimization on validation predictions, then a separate test evaluation.
- Joblib artifacts and CSV/PNG evaluation reports saved for reproducibility.

**Leakage controls**

- Identifiers are excluded from model inputs.
- `order_delivered_carrier_date`, `order_delivered_customer_date`, `delivery_days`, and `delay_days` are excluded from pre-shipment predictions.
- Review fields are excluded whenever the target is derived from reviews or delivery outcomes.
- Historical logistics features are computed only from orders completed before the current order's approval date.

**Late-delivery target distribution in the preprocessed splits**

| Dataset | On time | Late | Late % |
|---|---:|---:|---:|
| Training | 56,847 | 3,594 | 5.95% |
| Validation | 10,917 | 278 | 2.48% |
| Testing | 17,973 | 672 | 3.60% |

---

## Modeling Results

### Delivery Time Prediction — Random Forest

| Evaluation | MAE (days) | RMSE (days) | R² | Median AE (days) |
|---|---:|---:|---:|---:|
| Existing delivery estimate (baseline) | 13.3805 | 16.0269 | -6.5080 | 12.0000 |
| Selected Random Forest (test) | **4.3035** | **5.7558** | **0.0316** | **3.5833** |

- The Random Forest was selected on validation MAE (**4.1752 days**).
- Test MAE is **67.84% lower** than the existing delivery estimate.
- The low test R² shows that the model explains only a small share of delivery-time variance; long delivery durations tend to be underestimated.

### Late Delivery Prediction — XGBoost

| Model | Average Precision | ROC-AUC | Precision | Recall | F1 |
|---|---:|---:|---:|---:|---:|
| Majority-class baseline | 0.0360 | 0.5000 | 0.0000 | 0.0000 | 0.0000 |
| Original XGBoost (test) | 0.1036 | 0.7490 | 0.1618 | 0.0164 | 0.0297 |
| Selected XGBoost, F2 threshold 0.3516 (test) | 0.0750 | 0.7079 | 0.1123 | 0.0640 | 0.0815 |

The optimized configuration detected **43 late orders instead of 11**, but also raised false alerts from 57 to 340 and lowered test Average Precision. The trade-off between recall and false alerts is documented in `late_optimization_business_results.csv`.

### Customer Dissatisfaction Prediction — XGBoost

| Model | Average Precision | ROC-AUC | Precision | Recall | F1 |
|---|---:|---:|---:|---:|---:|
| Baseline | 0.0971 | 0.5000 | 0.0000 | 0.0000 | 0.0000 |
| Original XGBoost (test) | 0.1814 | 0.5968 | 0.2312 | 0.2440 | 0.2375 |
| Selected XGB_New_2 (test) | 0.1810 | 0.5992 | 0.2503 | 0.2130 | 0.2301 |

The optimized model improved precision slightly and kept Average Precision close to the original model; both rank dissatisfied customers better than the baseline but remain limited for operational use.

### Historical Logistics Features Experiment

A leakage-safe experiment added point-in-time historical delivery performance for routes, seller states, and categories. On validation, the **original feature set** remained the selected option for XGBoost, although `route_hist_late_rate` was the most important feature in the enhanced model. This indicates that historical features carry signal but did not outperform the original representation under the controlled comparison.

**Selected artifacts in `Machine Learning project/trained_models/`**

| Business problem | Artifact |
|---|---|
| Delivery time | `delivery_time_prediction.joblib` |
| Late delivery | `late_delivery_optimized.joblib` (plus original, candidate, and historical-experiment artifacts) |
| Customer dissatisfaction | `customer_dissatisfaction_optimized.joblib` (plus the original artifact) |

> Only load Joblib files from trusted sources. The folder also preserves candidate models so that every reported comparison can be reproduced.

---

## Dashboard & Visualizations

The `power pi part/` folder is the **data layer prepared for Power BI reporting**. It contains two full extracts and five KPI tables.

| File | Columns | Purpose |
|---|---|---|
| `kpis.csv` | Orders, customers, revenue, AOV, review score, late rate | Headline KPI cards |
| `monthly_revenue.csv` | Month, orders, revenue, AOV | Revenue and order trends |
| `state_revenue.csv` | State, orders, revenue, AOV, average delay | Geographic performance |
| `category_pareto.csv` | Category, orders, items sold, revenue, revenue %, cumulative % | Assortment concentration |
| `payment_mix.csv` | Payment type, orders, AOV, average installments | Checkout and payment analysis |
| `orders_ml_ready (1).csv` | Order-level ML-ready data | Detailed order analysis and slicing |
| `customers_rfm_ml_ready (1).csv` | Customer-level RFM data | Customer segments and retention views |

**KPI snapshot (`kpis.csv`)**

| KPI | Value |
|---|---:|
| Total orders | 96,455 |
| Total customers | 93,335 |
| Total revenue | R$ 13,217,017.12 |
| Average order value | R$ 137.03 |
| Average review score | 4.16 |
| Late-delivery rate | 6.76% |

The repository includes the prepared dashboard data, but **does not include a `.pbix` report file**. Model evaluation charts are available as PNG files in `Machine Learning project/evaluation_reports/` (`delivery_model_evaluation.png`, `late_delivery_evaluation.png`, and `late_delivery_optimization.png`).

---

## Key Findings & Insights

1. **Marketplace scale.** The cleaned dataset covers **96,455 delivered orders** from **93,335 unique customers**, generating **R$ 13.22 million** in item revenue with an average order value of **R$ 137.03**.
2. **Clear seasonality and growth.** Monthly revenue peaked in **November 2017** at **R$ 987,648.07** across 7,288 orders, compared with 750 orders in January 2017. The pattern suggests seasonality, but the analysis is descriptive, not causal.
3. **Geographic concentration.** **São Paulo (SP)** is the largest market with **40,491 orders** and **R$ 5.07 million** in revenue — about **38.3%** of total revenue. Average delays by state are negative, meaning deliveries tend to arrive ahead of the estimate.
4. **Assortment concentration.** Only **18 of 74 categories** are needed to reach **80% of revenue**; `health_beauty` is the top category at **9.33%** of revenue. This supports focused assortment and inventory planning while monitoring concentration risk.
5. **Customer concentration and low repeat activity.** **41,998 customers (45.00%)** account for at least 80% of revenue, and the top 20% of customers contribute **56.62%**. Repeat customers represent only **3.00%** of the base, but spend **R$ 260.05** on average versus **R$ 137.94** for single-order customers.
6. **Credit card dominance.** Credit card is the main payment method for **75.44%** of orders (72,768 orders), with an average of **3.55 installments**, followed by boleto at 19.89%.
7. **Late delivery and lower satisfaction.** Reviewed late orders average **2.27/5**, compared with **4.29/5** for early or on-time orders — a gap of **2.02 points**. This is an association that strongly justifies delivery-reliability monitoring.
8. **Predictive performance is useful but limited.** The delivery model cuts absolute error by **67.84%** versus the current estimate, yet its R² of **0.0316** is low. The classification models rank risk better than their baselines but still struggle to detect the minority class, so they should support — not replace — operational judgment.

---

## How to Use the Project

### Prerequisites

| Requirement | Details |
|---|---|
| Python | pandas, NumPy, SciPy, Matplotlib, Seaborn, scikit-learn 1.6.1, XGBoost, Joblib, pyarrow |
| Notebook environment | Jupyter Notebook or Google Colab (CPU is sufficient) |
| Database | Microsoft SQL Server with SQL Server Management Studio |
| BI tool | Power BI (optional, for building the report from the KPI files) |

Optionally install the ML dependencies from the supplied requirements file:

```bash
pip install -r "Machine Learning project/requirements .txt"
```

### 1. Explore the repository

Start with `Dataset/` for the source tables and `Machine Learning project/data/DATA_DICTIONARY (1).md` for column definitions.

### 2. Reproduce the data preparation pipeline

Open `Olist/olist_data_preparation.ipynb` and run all cells.

- In Google Colab, the notebook expects the project folder at `/content/drive/MyDrive/olist-project`.
- Locally, set the `OLIST_BASE` environment variable to the folder containing the seven raw CSVs, or run the notebook from that folder.
- The pipeline writes `orders_ml_ready`, `customers_rfm_ml_ready`, the five KPI tables, and `DATA_DICTIONARY.md` to a `processed/` folder.

### 3. Build and query the SQL Server database

1. Open `SQL/01_setup_olist.sql` in SQL Server Management Studio.
2. Update the `@path` variable to the folder that contains the seven CSV files (the script uses `C:\olist_clean\olist_clean\` by default).
3. Execute the script to create `OlistDB`, load all tables, add constraints and indexes, and verify row counts.
4. Open `SQL/02_queries_olist.sql` and run the 12 analysis queries.

The scripts contain no credentials or connection strings.

### 4. Run the EDA notebooks

Place the following files in the same folder as the notebooks:

- `orders_ml_ready (1).csv`
- `customers_rfm_ml_ready (1).csv`
- `kpis.csv`, `monthly_revenue.csv`, `state_revenue.csv`, `category_pareto.csv`, `payment_mix.csv`

Then run `01_Data_Cleaning_and_Statistics (1).ipynb` and `02_EDA_and_Visualization (1).ipynb` in order. Audited tables and charts are written to `M3_cleaning_reports/` and `M3_Visualizations/` respectively.

### 5. Train and evaluate the machine learning models

Follow `Machine Learning project/ReadME.MD`. In summary:

- **Full pipeline:** open `03_ML_Data_Preparation .ipynb` in Google Colab, upload `orders_ml_ready (1).parquet` and `customers_rfm_ml_ready (1).parquet` to `/content/`, and run all cells. This produces the preprocessing archives.
- **Model development only:** open `04_ML_Model_Development_ipynb .ipynb`, upload `olist_preprocessing_outputs.zip` and `olist_late_enhanced_outputs.zip`, and run all cells.
- Keep the original filenames unchanged and do not extract the ZIP archives manually.
- Outputs are written to `trained_models/` and `evaluation_reports/`.

### 6. Build the Power BI report

Import the five KPI files and, if needed, the order and customer extracts from `power pi part/` into Power BI. The KPI values are pre-aggregated, so no additional joins are required for headline metrics.

---

## Project Status & Limitations

- Data preparation, SQL analysis, EDA, and three ML problems are complete and documented.
- Repeat purchase prediction and customer segmentation were designed during preparation but have **no model artifacts or evaluation reports** in this repository.
- The delivery model has a low test R², and both classifiers show weak minority-class detection under class imbalance and temporal distribution shift.
- The test set for late delivery and dissatisfaction was evaluated more than once during optimization, so later test results are **exploratory** rather than a fully independent final validation.
- Threshold tuning improves recall at the cost of many additional false alerts; the operating threshold should be chosen with business costs in mind.
- The repository contains a pre-processed dataset variant with derived columns and a simplified reviews table, so results may differ from analyses built on the original Kaggle files.
- The Power BI report file (`.pbix`) is not included; only its data layer is available.
- Several deliverables are duplicated as ZIP archives at the root for submission convenience; the extracted folders are the working copies.

---

## Future Improvements

1. **Complete the remaining ML problems:** build the repeat-purchase model with a proper 90-day observation window and deliver RFM customer segmentation with K-Means and Gaussian Mixture Models.
2. **Strengthen temporal validation:** use rolling-origin backtesting and monitor performance drift across time instead of relying on a single chronological split.
3. **Improve imbalance handling:** test cost-sensitive learning, calibrated probabilities, and business-cost-based threshold selection for late delivery and dissatisfaction.
4. **Enrich the feature set:** add geolocation distance, carrier-level performance, product dimensions, and review text if the original source tables become available.
5. **Deploy scoring:** package the selected pipelines behind a batch scoring script or API so risk scores can be produced for new orders.
6. **Automate the pipeline:** schedule data preparation, validation checks, and KPI refresh, with automated tests for row counts and revenue reconciliation.
7. **Build and publish the Power BI report:** connect the prepared KPI layer to a documented `.pbix` report with revenue, customer, and delivery pages.
8. **Add monitoring and documentation:** track model precision/recall in production and maintain a model card with intended use, limitations, and retraining triggers.

---

## Documentation & References

| Resource | Location |
|---|---|
| Column-level data dictionary | `Machine Learning project/data/DATA_DICTIONARY (1).md` |
| ML execution guide | `Machine Learning project/ReadME.MD` |
| Python dependencies | `Machine Learning project/requirements .txt` |
| SQL deliverables guide | `ميار.txt` |
| Presentation and analytical documentation (Arabic) | `دليل العرض والتوثيق التحليلي - مشروع Olist E-Commerce.pdf` |
| SQL scripts | `SQL/01_setup_olist.sql`, `SQL/02_queries_olist.sql` |
| Model metrics and comparisons | `Machine Learning project/evaluation_reports/` |

All analysis in this repository is descriptive. Associations reported here — including the relationship between late delivery and review scores — should not be interpreted as causal effects.
