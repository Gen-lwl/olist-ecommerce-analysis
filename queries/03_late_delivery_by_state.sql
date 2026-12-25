-- ============================================================
-- Question: Which states have the highest late-delivery rate,
--           and how do actual delivery times compare to estimates?
-- Goal: Calculate average actual vs estimated delivery days and
--       the percentage of late orders by customer state (orders >= 100).
-- ============================================================

WITH state_delivery AS (
    SELECT
        c.customer_state,
        COUNT(*) AS delivered_orders,
        ROUND(AVG(
            EXTRACT(EPOCH FROM (o.order_delivered_customer_date - o.order_purchase_timestamp)) / 86400
        )::numeric, 1) AS avg_actual_days,
        ROUND(AVG(
            EXTRACT(EPOCH FROM (o.order_estimated_delivery_date - o.order_purchase_timestamp)) / 86400
        )::numeric, 1) AS avg_estimated_days,
        SUM(CASE
            WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1
            ELSE 0
        END) AS late_orders
    FROM olist_orders o
    JOIN olist_customers c ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
    GROUP BY 1
)
SELECT
    customer_state,
    delivered_orders,
    avg_actual_days,
    avg_estimated_days,
    late_orders,
    ROUND(late_orders::numeric / delivered_orders * 100, 2) AS late_rate_pct
FROM state_delivery
WHERE delivered_orders >= 100
ORDER BY late_rate_pct DESC;