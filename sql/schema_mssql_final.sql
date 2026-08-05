-- ============================================================
-- E-Commerce Sales & Operations Intelligence — FINAL SCHEMA
-- Target: Microsoft SQL Server (T-SQL)
-- Built from REAL Olist Brazilian E-Commerce data.
-- This replaces every earlier schema file from this project.
-- ============================================================

-- ---------- DIMENSION TABLES ----------

CREATE TABLE dim_customer (
    customer_id     NVARCHAR(50) PRIMARY KEY,
    customer_name   NVARCHAR(100) NULL,   -- NULL: dataset is anonymized, no real names exist
    city            NVARCHAR(100),
    state           NVARCHAR(5),
    signup_date     DATE NULL             -- NULL: not present in this dataset
);

CREATE TABLE dim_product (
    product_id      NVARCHAR(50) PRIMARY KEY,
    category        NVARCHAR(100),        -- original Portuguese category name from Olist
    product_name    NVARCHAR(150)         -- derived placeholder: "<category> item" (no real product names in dataset)
);

CREATE TABLE dim_region (
    region_id       INT PRIMARY KEY,
    region_name     NVARCHAR(50),         -- North / Northeast / Central-West / Southeast / South (real Brazilian regions)
    state           NVARCHAR(5)
);

CREATE TABLE dim_date (
    date_id         DATE PRIMARY KEY,
    day             INT,
    month           INT,
    month_name      NVARCHAR(20),
    quarter         INT,
    year            INT,
    is_weekend      BIT
);

-- ---------- FACT TABLE ----------

CREATE TABLE fact_orders (
    order_line_id           INT PRIMARY KEY,          -- surrogate key: 1 row per order item
    source_order_id         NVARCHAR(50),             -- original Olist order_id, kept for traceability
    customer_id             NVARCHAR(50) FOREIGN KEY REFERENCES dim_customer(customer_id),
    product_id               NVARCHAR(50) FOREIGN KEY REFERENCES dim_product(product_id),
    order_date              DATE FOREIGN KEY REFERENCES dim_date(date_id),
    region_id                INT FOREIGN KEY REFERENCES dim_region(region_id),
    quantity                 INT,
    unit_price                DECIMAL(10,2),
    total_amount              DECIMAL(10,2),           -- price + freight
    promised_delivery_days    INT,
    actual_delivery_days      INT,
    delivery_status           NVARCHAR(20),            -- 'On Time' / 'Late'
    customer_rating           INT NULL                 -- 1-5, NULL if no review left
);

CREATE NONCLUSTERED INDEX idx_fact_orders_customer ON fact_orders(customer_id);
CREATE NONCLUSTERED INDEX idx_fact_orders_product  ON fact_orders(product_id);
CREATE NONCLUSTERED INDEX idx_fact_orders_date      ON fact_orders(order_date);
CREATE NONCLUSTERED INDEX idx_fact_orders_region    ON fact_orders(region_id);

-- ============================================================
-- IMPORT ORDER (respects foreign keys):
-- 1. dim_date.csv
-- 2. dim_region.csv
-- 3. dim_customer.csv
-- 4. dim_product.csv
-- 5. fact_orders.csv   (must be last — references all 4 above)
--
-- HOW TO IMPORT IN SSMS:
-- Right-click your database -> Tasks -> Import Flat File -> select each CSV
-- -> map to the matching table created above (or let it auto-create,
--    then verify types match this script) -> Finish.
-- ============================================================
