-- ============================================================
-- Question: How did monthly revenue trend from 2016 to 2018,
--           and what was the month-over-month growth rate?
-- Goal: Identify the overall revenue growth trend, seasonal
--       spikes (e.g., Nov 2017), and MoM percentage changes.
-- ============================================================

WITH monthly_revenue AS (
    SELECT
        DATE_TRUNC('month', o.order_purchase_timestamp) AS month,
        COUNT(DISTINCT o.order_id) AS orders,
        ROUND(SUM(oi.price), 2) AS product_revenue,
        ROUND(SUM(oi.freight_value), 2) AS freight_revenue
    FROM olist_orders o
    JOIN olist_order_items oi ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY 1
)
SELECT
    month,
    orders,
    product_revenue,
    freight_revenue,
    ROUND(product_revenue + freight_revenue, 2) AS total_revenue,
    ROUND(
        (product_revenue - LAG(product_revenue) OVER (ORDER BY month))
        / NULLIF(LAG(product_revenue) OVER (ORDER BY month), 0) * 100,
        1
    ) AS mom_growth_pct
FROM monthly_revenue
ORDER BY month;