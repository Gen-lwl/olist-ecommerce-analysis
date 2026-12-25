-- ============================================================
-- Question: Do late deliveries hurt customer review scores?
-- Goal: Compare average review scores between on-time/early
--       deliveries and late deliveries.
-- ============================================================

WITH order_delivery AS (
    SELECT
        o.order_id,
        r.review_score,
        CASE
            WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date
            THEN 'late' ELSE 'on_time_or_early'
        END AS delivery_status
    FROM olist_orders o
    JOIN olist_order_reviews r ON r.order_id = o.order_id
    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
)
SELECT
    delivery_status,
    COUNT(*) AS reviews,
    ROUND(AVG(review_score)::numeric, 2) AS avg_review_score
FROM order_delivery
GROUP BY delivery_status;