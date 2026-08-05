# E-Commerce Sales & Operations Intelligence Dashboard

An end-to-end BI project: real e-commerce data modeled in a star schema on
Microsoft SQL Server, analyzed with window functions and CTEs, and
visualized in a 3-page Power BI dashboard.

## 📊 Key Insights
- **Northeast** region has the highest late-delivery rate (~14%) among
  Brazilian regions in the dataset.
- Late-delivered orders average a **full rating point lower** than
  on-time orders (2.55★ vs. much higher) — a direct, provable link
  between delivery performance and customer satisfaction.
- **30.6% of customers (29.5K)** fall into an "At Risk" RFM segment —
  a quantified retention target, plausibly connected to the delivery
  findings above.

## 🛠 Tech Stack
- **Database**: Microsoft SQL Server (T-SQL)
- **ETL**: Python (Pandas)
- **BI/Visualization**: Power BI Desktop (DAX, star schema modeling)
- **Data source**: [Olist Brazilian E-Commerce Public Dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (Kaggle)

## 🗂 Project Structure
```
sql/          -- Star schema DDL + 10 analytical queries (window functions, CTEs, RFM)
etl/          -- Python script transforming raw Olist CSVs into the star schema
powerbi/      -- .pbix dashboard file + custom theme
docs/         -- Layout/design blueprint
screenshots/  -- Dashboard page previews
```

## 🧱 Data Model
A star schema with one fact table and four dimensions:

- `fact_orders` — one row per order line item (110K+ rows)
- `dim_customer`, `dim_product`, `dim_region`, `dim_date`

## 📈 SQL Highlights
The `sql/` folder includes 10 queries demonstrating:
- Multi-table joins across the full star schema
- Window functions: `RANK()`, `LAG()`, `NTILE()`, `ROW_NUMBER()`
- CTEs and subqueries
- RFM (Recency, Frequency, Monetary) customer segmentation

## 📊 Dashboard Pages
1. **Executive Summary** — revenue, orders, AOV, delivery KPIs, trend + regional breakdown
2. **Regional & Delivery Operations** — late-delivery rate by region, rating impact analysis
3. **Customer Segmentation** — RFM-based segments (Champion/Loyal/At Risk/Lost) with a ranked customer table

See `screenshots/` for previews of each page.

## ⚠️ Known Data Limitations
The Olist dataset is anonymized: it does not include customer names,
signup dates, or real product names (only categories, in Portuguese).
These fields are explicitly left `NULL` or derived rather than
fabricated — documented in `etl/etl.py`.

## 🚀 How to Reproduce
1. Download the Olist dataset from Kaggle (link above)
2. Run `etl/etl.py` to generate the cleaned star-schema CSVs
3. Run `sql/schema_mssql_final.sql` in SQL Server Management Studio to create tables
4. Import the CSVs via SSMS's Import Flat File wizard
5. Run the queries in `sql/queries_mssql_final.sql` to validate
6. Open `powerbi/Ecommerce_Sales_Ops_Dashboard.pbix`, connect to your local SQL Server instance, and refresh

---
**Author**: Rajarshi Biswas ([github.com/badu99](https://github.com/badu99))
