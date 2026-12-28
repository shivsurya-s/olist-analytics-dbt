# Olist Analytics: dbt + AWS Athena

An analytics engineering project built on the public Brazilian E-Commerce dataset by Olist. Raw CSV files sit in Amazon S3, are queried through Amazon Athena, and are modelled with dbt into clean staging views and an enriched order-item model. Mart tables, orchestration, CI and a dashboard are planned (see the roadmap).

## Architecture

```mermaid
flowchart LR
    A["📄 Kaggle<br/>Olist CSVs"] --> B[("🪣 S3 raw<br/>CSV files")]
    B --> C["🔎 Athena<br/>external tables"]
    C --> D["🧹 dbt staging<br/>9 views"]
    D --> E["🔧 dbt intermediate<br/>order items enriched"]
    E --> F["🏗️ dbt marts<br/>planned"]:::planned
    F --> G["📊 Dashboard<br/>planned"]:::planned
    H["🔁 Dagster<br/>planned"]:::planned -.-> B
    I["✅ GitHub Actions CI<br/>planned"]:::planned -.-> F
    classDef planned stroke-dasharray: 5 5
```

Dashed boxes are planned and not built yet.

## Tech stack

| Area | Tool |
| --- | --- |
| Storage | Amazon S3 |
| Query engine | Amazon Athena (external tables over CSV) |
| Transformation | dbt-core 1.12 with dbt-athena 1.11 |
| Language and tooling | SQL, Python 3.12, uv, Git, GitHub |
| Planned | Dagster, GitHub Actions, a BI dashboard |

## Data

Source: [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) on Kaggle. Nine CSV files, about 120 MB in total.

| Table | Rows |
| --- | --- |
| customers | 99,441 |
| geolocation | 1,000,163 |
| order_items | 112,650 |
| order_payments | 103,886 |
| order_reviews | 104,719 (raw, see known data issues) |
| orders | 99,441 |
| products | 32,951 |
| sellers | 3,095 |
| product_category_name_translation | 71 |

## Project layers

**Raw.** The CSV files are stored in S3, one folder per table. Athena external tables in the `olist_raw` database read them in place. Every column is declared as `string`, so a bad value in the file can never break a query. Type casting happens in dbt.

**Staging.** One view per raw table (`stg_olist__*`). Each model selects from the source, casts columns to proper types and fixes names. Staging models are materialised as views because they are light and always read the latest raw data.

**Intermediate.** `int_olist__order_items_enriched`, one row per order item. It joins order items with orders and sellers and adds the `is_late` flag:

- `1` when the order was delivered after the estimated delivery date (compared at date level, because the estimated date has no time part).
- `0` when it was delivered on or before the estimated date.
- `NULL` when it has not been delivered yet. A pending order cannot be called on time or late, so it is left unknown and `avg(is_late)` ignores it.

**Marts (planned).** `fct_seller_monthly_performance`, one row per seller per month (month taken from the purchase timestamp), with revenue, order count and late delivery rate. Marts will be materialised as tables.

## Data quality

dbt generic tests currently cover:

- `unique` and `not_null` on `orders.order_id` and `customers.customer_id`
- `relationships` from `orders.customer_id` to customers
- `relationships` and `not_null` on `order_items.order_id`, `product_id` and `seller_id`, pointing to orders, products and sellers

That is 11 tests, all passing.

Checks done on the intermediate model:

- Row count stays at 112,650 after the joins, so the inner joins drop no order items.
- Of 112,650 order items, 7,265 are late, 102,931 are on time and 2,454 are not delivered yet. That is about 6.6% late among the 110,196 delivered items. These are item-level counts, not order-level counts.

## Known data issues

- **order_reviews has multi-line comments.** Some review comments contain line breaks. Athena's CSV reader treats each line as a separate row, so the raw table has 104,719 rows instead of 99,224. The staging model keeps only valid rows (32-character `review_id` and a review score of 1 to 5). Reviews whose comment spans several lines are truncated and have empty dates. A proper fix belongs in the ingestion step, which will clean the file before it reaches S3.
- **Delivered orders without a delivery date.** 8 rows have a status of `delivered` but no delivered date. They are kept with `is_late` as `NULL` rather than guessed.
- **Raw column typos.** The products file has `product_name_length` and `product_description_length`. Staging renames them to `length`.

## Running the project

Prerequisites: an AWS account, the CSV files in S3, and the `olist_raw` database with its nine external tables in Athena.

```bash
uv venv --python 3.12 .venv
.venv\Scripts\activate          # Windows
uv pip install dbt-athena
dbt debug
dbt run
dbt test
```

Python 3.12 is used because newer Python versions had no prebuilt packages for some dbt-athena dependencies on Windows.

Create `~/.dbt/profiles.yml` outside the repository: (Note : This is an Example Snippet)

```yaml
olist_analytics:
  target: dev
  outputs:
    dev:
      type: athena
      region_name: ap-south-1
      s3_staging_dir: s3://<your-athena-results-bucket>/dbt/
      s3_data_dir: s3://<your-athena-results-bucket>/dbt-data/
      schema: olist_analytics
      database: awsdatacatalog
      threads: 1
```

AWS credentials come from the AWS CLI configuration or environment variables. No credentials are stored in this repository.

## Roadmap

- [x] AWS setup: S3, IAM, Athena, budget alert
- [x] Raw layer: nine external tables
- [x] Staging layer: nine views
- [x] Generic tests for orders, customers and order_items
- [x] Intermediate model with late delivery flag
- [ ] Mart models: dimensions and facts, materialised as tables
- [ ] Singular tests, source freshness, unit tests
- [ ] Snapshots, incremental model, macros
- [ ] Orchestration with Dagster, including automated ingestion
- [ ] CI with GitHub Actions
- [ ] Dashboard and documentation site
