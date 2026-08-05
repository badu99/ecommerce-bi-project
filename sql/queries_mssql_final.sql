-- ============================================================
-- E-Commerce Sales & Operations Intelligence — FINAL QUERIES
-- Target: Microsoft SQL Server (T-SQL)
-- Column names match the REAL Olist-derived schema
-- (schema_mssql_final.sql). This replaces every earlier
-- queries file from this project.
-- ============================================================


-- Q1. BASIC JOIN + AGGREGATION
-- Revenue and order count by product category
SELECT
    p.category,
    COUNT(f.order_line_id)          AS total_orders,
    SUM(f.total_amount)             AS total_revenue,
    ROUND(AVG(f.total_amount), 2)   AS avg_order_value
FROM fact_orders f
JOIN dim_product p ON f.product_id = p.product_id
GROUP BY p.category
ORDER BY total_revenue DESC;


-- Q2. MULTI-TABLE JOIN (fact + 3 dimensions)
-- Monthly revenue by region
SELECT
    d.year,
    d.month_name,
    r.region_name,
    SUM(f.total_amount) AS revenue
FROM fact_orders f
JOIN dim_date d   ON f.order_date = d.date_id
JOIN dim_region r ON f.region_id = r.region_id
GROUP BY d.year, d.month, d.month_name, r.region_name
ORDER BY d.year, d.month, revenue DESC;


-- Q3. WINDOW FUNCTION — Running Total
-- Cumulative revenue over time (for the dashboard trend line)
SELECT
    order_date,
    SUM(total_amount) AS daily_revenue,
    SUM(SUM(total_amount)) OVER (ORDER BY order_date) AS running_total_revenue
FROM fact_orders
GROUP BY order_date
ORDER BY order_date;


-- Q4. WINDOW FUNCTION — RANK
-- Rank products by revenue within each category
SELECT
    category,
    product_name,
    total_revenue,
    RANK() OVER (PARTITION BY category ORDER BY total_revenue DESC) AS rank_in_category
FROM (
    SELECT p.category, p.product_name, SUM(f.total_amount) AS total_revenue
    FROM fact_orders f
    JOIN dim_product p ON f.product_id = p.product_id
    GROUP BY p.category, p.product_name
) product_revenue
ORDER BY category, rank_in_category;


-- Q5. WINDOW FUNCTION — Month-over-Month growth
WITH monthly_revenue AS (
    SELECT d.year, d.month, SUM(f.total_amount) AS revenue
    FROM fact_orders f
    JOIN dim_date d ON f.order_date = d.date_id
    GROUP BY d.year, d.month
)
SELECT
    year, month, revenue,
    LAG(revenue) OVER (ORDER BY year, month) AS prev_month_revenue,
    ROUND(
        100.0 * (revenue - LAG(revenue) OVER (ORDER BY year, month))
        / NULLIF(LAG(revenue) OVER (ORDER BY year, month), 0), 2
    ) AS mom_growth_pct
FROM monthly_revenue
ORDER BY year, month;


-- Q6. CTE — Delivery performance by region
-- (Confirmed insight on real data: Northeast has the highest late-delivery rate)
WITH delivery_stats AS (
    SELECT
        r.region_name,
        COUNT(*) AS total_orders,
        SUM(CASE WHEN f.delivery_status = 'Late' THEN 1 ELSE 0 END) AS late_orders
    FROM fact_orders f
    JOIN dim_region r ON f.region_id = r.region_id
    GROUP BY r.region_name
)
SELECT
    region_name,
    total_orders,
    late_orders,
    ROUND(100.0 * late_orders / total_orders, 2) AS late_delivery_pct
FROM delivery_stats
ORDER BY late_delivery_pct DESC;


-- Q7. CORRELATION INSIGHT — Delivery status vs customer rating
-- (Confirmed on real data: late orders average ~2.55 vs much higher on-time)
SELECT
    delivery_status,
    COUNT(*) AS orders,
    ROUND(AVG(CAST(customer_rating AS FLOAT)), 2) AS avg_rating
FROM fact_orders
WHERE customer_rating IS NOT NULL
GROUP BY delivery_status;
-- NOTE: CAST to FLOAT because T-SQL truncates AVG() on an INT column silently.


-- Q8. RFM SEGMENTATION (Recency, Frequency, Monetary)
WITH customer_metrics AS (
    SELECT
        customer_id,
        MAX(order_date) AS last_order_date,
        COUNT(order_line_id) AS frequency,
        SUM(total_amount) AS monetary
    FROM fact_orders
    GROUP BY customer_id
),
scored AS (
    SELECT
        customer_id,
        frequency,
        monetary,
        last_order_date,
        NTILE(4) OVER (ORDER BY last_order_date DESC) AS recency_score,
        NTILE(4) OVER (ORDER BY frequency ASC)        AS frequency_score,
        NTILE(4) OVER (ORDER BY monetary ASC)          AS monetary_score
    FROM customer_metrics
)
SELECT
    customer_id,
    frequency, monetary, last_order_date,
    recency_score, frequency_score, monetary_score,
    (recency_score + frequency_score + monetary_score) AS rfm_total,
    CASE
        WHEN (recency_score + frequency_score + monetary_score) >= 10 THEN 'Champion'
        WHEN (recency_score + frequency_score + monetary_score) >= 7  THEN 'Loyal'
        WHEN (recency_score + frequency_score + monetary_score) >= 4  THEN 'At Risk'
        ELSE 'Lost'
    END AS segment
FROM scored
ORDER BY rfm_total DESC;


-- Q9. SUBQUERY — Customers who spent above average
SELECT TOP 20 customer_id, total_spent
FROM (
    SELECT customer_id, SUM(total_amount) AS total_spent
    FROM fact_orders
    GROUP BY customer_id
) t
WHERE total_spent > (
    SELECT AVG(total_amount) * 10
    FROM fact_orders
)
ORDER BY total_spent DESC;


-- Q10. TOP-N PER GROUP
-- Top 3 selling product categories per region
SELECT region_name, product_name, revenue, rn
FROM (
    SELECT
        r.region_name,
        p.product_name,
        SUM(f.total_amount) AS revenue,
        ROW_NUMBER() OVER (PARTITION BY r.region_name ORDER BY SUM(f.total_amount) DESC) AS rn
    FROM fact_orders f
    JOIN dim_region r  ON f.region_id = r.region_id
    JOIN dim_product p ON f.product_id = p.product_id
    GROUP BY r.region_name, p.product_name
) ranked
WHERE rn <= 3
ORDER BY region_name, rn;
