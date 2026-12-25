-- ============================================================
-- Question: Do orders with higher freight costs get lower review scores?
-- Goal: Bucket delivered orders into freight-cost quartiles using
--       NTILE(4) and compare average review scores across quartiles.
-- ============================================================

WITH order_freight AS (
    SELECT
        oi.order_id,
        SUM(oi.freight_value) AS freight_total,
        SUM(oi.price + oi.freight_value) AS order_total
    FROM olist_order_items oi
    JOIN olist_orders o ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY 1
),
scored AS (
    SELECT
        f.order_id,
        f.freight_total,
        f.order_total,
        r.review_score,
        NTILE(4) OVER (ORDER BY f.freight_total) AS freight_quartile
    FROM order_freight f
    JOIN olist_order_reviews r ON r.order_id = f.order_id
)
SELECT
    freight_quartile,
    COUNT(*) AS orders,
    ROUND(AVG(freight_total), 2) AS avg_freight,
    ROUND(AVG(review_score), 2) AS avg_review_score
FROM scored
GROUP BY 1
ORDER BY 1;