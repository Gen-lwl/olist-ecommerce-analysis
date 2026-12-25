# Olist E-Commerce Analysis — SQL & Power BI

End-to-end business analysis of ~100,000 orders from the **Brazilian E-Commerce Public Dataset by Olist (2016–2018)**, built with **PostgreSQL** for data modeling and analysis and **Power BI** for an interactive 3-page dashboard.

**Stack:** PostgreSQL · SQL (CTEs, joins, window functions) · Power BI Desktop · DAX · Normalized Relational Model

---

## Dashboard Preview

### 1. Sales & Revenue Overview
![Sales & Revenue Overview](dashboard_page1_sales.png)

### 2. Delivery & Satisfaction
![Delivery & Satisfaction](dashboard_page2_delivery.png)

### 3. Customers & Payments
![Customers & Payments](dashboard_page3_customers_payments.png)

---

## Key Findings

- **Revenue grew rapidly through 2017 and plateaued in 2018:** monthly revenue rose from ~R$111k in Jan 2017 to a peak of **R$1.15M in Nov 2017** (Black Friday spike), then stabilized around **R$1.0–1.15M/month** in 2018. *(2016 is incomplete history.)*
- **Revenue is moderately concentrated:** the top 10 product categories generate **63.3%** of delivered product revenue, led by `health_beauty` (R$1.23M, 9.45%), `watches_gifts` (R$1.17M, 8.94%), and `bed_bath_table` (R$1.02M, 7.85%).
- **Late delivery heavily damages customer satisfaction:** delivered orders that arrive late average **2.57 stars vs 4.29 for on-time orders** (−1.72 points). About **8%** of delivered orders arrive after the estimated date.
- **Delivery risk is regional:** late rates are highest in northern/northeastern states — **AL (23.93%), MA (19.67%), PI (15.97%)** — even though average actual delivery beats the padded estimate, showing a long tail of late orders. SP, MG, and PR have the lowest late rates (~5–6%).
- **Olist is overwhelmingly one-time purchase:** **93,358** delivered unique customers, only **2,801 repeat customers (3.00%)**; repeat buyers spend **R$308.53 vs R$160.73** for one-time buyers (~1.9×).
- **Credit card dominates and enables installments:** credit card represents **78.46%** of payment value (R$12.1M) and the only method with installments (avg **3.5** vs 1.0 for boleto/voucher/debit). Overall avg installments across all payment rows: **2.85**.
- **Higher freight correlates with lower review scores:** review scores fall from **4.32 (lowest freight quartile, avg R$10.45)** to **3.94 (highest quartile, avg R$45.35)** — likely confounded by remote delivery locations and bulky items.
- **Volume ≠ value:** `bed_bath_table` leads units sold (10,953) but ranks #3 in revenue due to lower avg price (R$93.44); `watches_gifts` sells 5,859 units at the highest avg price among top categories (R$199.04) and ranks #2 in revenue.

---

## SQL Analysis & Business Questions

All queries are in [`queries/`](queries/) and executed against PostgreSQL (`olist` database).

| # | File | Business Question | SQL Techniques |
|---|---|---|---|
| 01 | `01_monthly_revenue_trend.sql` | How did monthly revenue trend 2016–2018 and what was MoM growth? | CTE, `DATE_TRUNC`, `LAG()` window function |
| 02 | `02_top_categories_revenue_share.sql` | Which categories drive the most revenue and what is their share? | Multi-table joins, CTE, window `SUM() OVER ()` |
| 03 | `03_late_delivery_by_state.sql` | Which states have the highest late-delivery rates? | CTE, `CASE WHEN`, timestamp difference, volume filter |
| 04 | `04_late_delivery_vs_review_score.sql` | Do late deliveries hurt review scores? | `CASE` bucketing, joins, aggregation |
| 05 | `05_top_sellers_ranked_by_state.sql` | Top 3 sellers by revenue within each state | `ROW_NUMBER() OVER (PARTITION BY ...)` |
| 06 | `06_repeat_customer_rate.sql` | What share of customers are repeat buyers and how much do they spend? | `customer_unique_id` grouping, conditional aggregation |
| 07 | `07_payment_method_analysis.sql` | How do customers pay and do installment buyers spend more? | Joins, `COUNT(DISTINCT)`, `AVG` |
| 08 | `08_freight_cost_vs_review_score.sql` | Does freight cost correlate with review score? | CTE, `NTILE(4)` window quartiles |
| 09 | `09_category_price_and_volume.sql` | Which categories drive volume vs. high prices? | Multi-table joins, window % share |

---

## Data Model (PostgreSQL)

Schema is defined in [`schema.sql`](schema.sql). Eight tables loaded from the Olist CSVs:

| Table | Rows | Notes |
|---|---:|---|
| `olist_orders` | 99,441 | PK `order_id`; 96,478 delivered (`order_status = 'delivered'`) |
| `olist_order_items` | 112,650 | Composite PK `(order_id, order_item_id)` |
| `olist_order_payments` | 103,886 | Composite PK `(order_id, payment_sequential)` |
| `olist_order_reviews` | 99,224 | No PK — `review_id` not unique in raw data |
| `olist_customers` | 99,441 | PK `customer_id`; repeat analysis uses `customer_unique_id` |
| `olist_products` | 32,951 | `product_category_name` joins translation table |
| `olist_sellers` | 3,095 | PK `seller_id` |
| `product_category_name_translation` | 71 | Maps Portuguese category names to English |

*Note:* `olist_geolocation_dataset.csv` (~1M rows) was skipped as it is not required for these business questions.

---

## Power BI Dashboard

File: [`olist_dashboard.pbix`](olist_dashboard.pbix)

Built using a **normalized multi-fact relational model** connected to local PostgreSQL (not a pure star schema, because Olist uses a 1:1 `customer_id` relationship to orders and includes a snowflaked category translation table):

- **Transaction / Fact tables:** `olist_order_items`, `olist_order_payments`, `olist_order_reviews`, `olist_orders`
- **Dimension / Lookup tables:** `olist_customers`, `olist_products`, `olist_sellers`, `product_category_name_translation`
- **Model notes:** `olist_customers` ↔ `olist_orders` is 1-to-1 on `customer_id` (Olist generates one `customer_id` per order), so repeat-customer metrics use `customer_unique_id`. `olist_products` snowflakes to `product_category_name_translation`.
- **Calculated tables:** `_Measures` (central measure table), `Customer Summary` (`customer_unique_id`, `Order Count`, `Total Spend`, `Customer Type` for repeat vs one-time analysis).
- **Helper columns in `olist_orders`:** `Delivery Status` (Late vs On-time/early), `Order Freight` (total freight per order), and `Freight Quartile` (Q1–Q4 buckets for freight-vs-review analysis).
- **Core DAX measures:** `Total Orders`, `Total Revenue`, `Product Revenue`, `Freight Revenue`, `Avg Review Score`, `Late Orders`, `Late Delivery Rate`, `Avg Delivery Days`, `Delivered Customers`, `Repeat Customers`, `Repeat Customer Rate`, `Total Payment Value`, `Avg Payment Value`, `Avg Installments`, `Summary Customers`, `Summary Avg Spend`.

### Page Breakdown
1. **Sales & Revenue Overview:** KPI cards (96,478 delivered orders, R$15.42M total revenue, 4.16 avg review score), monthly revenue trend (2016–2018), top 10 categories by revenue, state slicer.
2. **Delivery & Satisfaction:** KPI cards (8.11% late delivery rate, 12.56 avg delivery days), top 10 states by late rate (orders ≥ 100), review score on-time vs late (4.3 vs 2.6), review score by freight quartile (4.3 → 3.9).
3. **Customers & Payments:** KPI cards (93,358 delivered customers, 2,801 repeat, 3.00% repeat rate), payment value donut (78.46% credit card), avg payment value by type, overall avg installments (2.85), customer count & avg spend by customer type (R$308.53 repeat vs R$160.73 one-time).

---

## Dataset

**Source:** [Brazilian E-Commerce Public Dataset by Olist on Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)

- ~100,000 orders from 2016 to 2018 across multiple Brazilian marketplaces.
- The CSV files are **excluded from this repository** via `.gitignore`. Download and extract them into `data/` before running the SQL setup.

---

## Repository Structure

```text
olist-ecommerce-analysis/
├── queries/
│   ├── 01_monthly_revenue_trend.sql
│   ├── 02_top_categories_revenue_share.sql
│   ├── 03_late_delivery_by_state.sql
│   ├── 04_late_delivery_vs_review_score.sql
│   ├── 05_top_sellers_ranked_by_state.sql
│   ├── 06_repeat_customer_rate.sql
│   ├── 07_payment_method_analysis.sql
│   ├── 08_freight_cost_vs_review_score.sql
│   └── 09_category_price_and_volume.sql
├── dashboard_page1_sales.png
├── dashboard_page2_delivery.png
├── dashboard_page3_customers_payments.png
├── olist_dashboard.pbix
├── schema.sql
├── load_data.sql
├── .gitattributes
├── .gitignore
└── README.md
```

---

## How to Reproduce

### 1. Download the dataset and create the `data/` folder

The CSV files are excluded from this repository to keep it lightweight. In the project root (the same folder as `schema.sql` and `load_data.sql`), create a folder named **`data`**:

```text
olist-ecommerce-analysis/
└── data/
```

Download the dataset from [Kaggle — Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce), extract the ZIP, and place these **8 CSV files** inside `data/` using their exact filenames:

```text
data/
├── olist_customers_dataset.csv
├── olist_orders_dataset.csv
├── olist_order_items_dataset.csv
├── olist_products_dataset.csv
├── olist_order_payments_dataset.csv
├── olist_order_reviews_dataset.csv
├── olist_sellers_dataset.csv
└── product_category_name_translation.csv
```

> `olist_geolocation_dataset.csv` is not required for this analysis and can be left out.

### 2. Database setup (PostgreSQL)

Make sure PostgreSQL is installed and running locally.

#### Option A — Command line (`psql`, recommended)

Run from the project root so the relative `data/...` paths in `load_data.sql` resolve correctly:

```bash
# 1. Create the database
createdb -U postgres olist
# or inside psql: CREATE DATABASE olist;

# 2. Create the tables
psql -U postgres -d olist -f schema.sql

# 3. Load the 8 CSVs into the tables
psql -U postgres -d olist -f load_data.sql
```

*(On Windows, if `psql` is not on your PATH, use the **SQL Shell (psql)** app installed with PostgreSQL, or add `C:\Program Files\PostgreSQL\<version>\bin` to PATH.)*

#### Option B — GUI client (pgAdmin, DBeaver, DataGrip, VS Code PostgreSQL extension)

1. Create a database named `olist`.
2. Execute `schema.sql` against `olist`.
3. Import each CSV from `data/` into its matching table (Format: CSV, Header: Yes, Delimiter: `,`, Encoding: UTF-8), following the table-to-file order in `load_data.sql`.
4. Verify the row counts against the values listed in the Data Model section.

### 3. Run the SQL queries

Execute the files in `queries/` in numerical order (`01` → `09`) against the `olist` database using `psql`, pgAdmin, DBeaver, or VS Code.

### 4. Open the Power BI dashboard

1. Open `olist_dashboard.pbix` in Power BI Desktop.
2. If prompted, connect to `localhost`, database `olist`, with your local PostgreSQL credentials.
3. If you only want to preview the results without rebuilding the connection, refer to the exported dashboard screenshots at the top of this README.

---

## Limitations & Notes

- **2016 data is incomplete:** Sep–Dec 2016 has very few orders (e.g., 1 order in Sep and Dec), distorting MoM percentages; trend analysis is meaningful from Feb 2017 onward.
- **Delivered-order scope:** Revenue and operational KPIs filter to `order_status = 'delivered'` (96,478 orders), matching the dashboard. Warm-up counts include all statuses (99,441).
- **Review coverage & averages:** `Avg Review Score` in DAX/pandas vs SQL differs slightly (~4.16 vs 4.29 for on-time) due to whether it averages all delivered orders with a review vs delivered orders satisfying delivery-date conditions.
- **Late-delivery definition:** late = `order_delivered_customer_date > order_estimated_delivery_date`. Average actual delivery is below the estimate for every state because Olist pads estimated dates; averages hide the tail of late orders.
- **Freight correlation is not causation:** high-freight orders often go to remote states or contain bulky items, both of which also affect delivery time and satisfaction.
- **Customer uniqueness:** Olist generates a new `customer_id` per order; repeat-customer analysis uses `customer_unique_id`.
- **Payment rows vs orders:** an order split across payment methods (e.g., voucher + credit card) appears in multiple payment rows; `COUNT(DISTINCT order_id)` avoids double-counting orders.
- **Geolocation excluded:** `olist_geolocation_dataset.csv` (~1M rows) was omitted from the relational load as it was not required for these questions.