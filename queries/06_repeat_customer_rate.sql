-- ============================================================
-- Question: What share of customers are repeat buyers, and how
--           does their average spend compare to one-time buyers?
-- Goal: Group by customer_unique_id to split repeat vs one-time
--       buyers, measuring customer counts, avg orders, and avg spend.
-- ============================================================

WITH customer_orders AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS orders,
        ROUND(SUM(oi.price + oi.freight_value), 2) AS total_spend
    FROM olist_orders o
    JOIN olist_customers c ON c.customer_id = o.customer_id
    JOIN olist_order_items oi ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY 1
)
SELECT
    CASE WHEN orders > 1 THEN 'repeat' ELSE 'one_time' END AS customer_type,
    COUNT(*) AS customers,
    ROUND(AVG(orders)::numeric, 2) AS avg_orders,
    ROUND(AVG(total_spend)::numeric, 2) AS avg_spend
FROM customer_orders
GROUP BY 1;