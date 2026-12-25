-- ============================================================
-- Question: Who are the top 3 sellers by revenue within each state?
-- Goal: Rank sellers within each seller_state by delivered revenue
--       using a window function and return the top 3 per state.
-- ============================================================

WITH seller_revenue AS (
    SELECT
        s.seller_state,
        s.seller_id,
        ROUND(SUM(oi.price), 2) AS revenue
    FROM olist_order_items oi
    JOIN olist_orders o ON o.order_id = oi.order_id
    JOIN olist_sellers s ON s.seller_id = oi.seller_id
    WHERE o.order_status = 'delivered'
    GROUP BY 1, 2
),
ranked AS (
    SELECT
        seller_state,
        seller_id,
        revenue,
        ROW_NUMBER() OVER (PARTITION BY seller_state ORDER BY revenue DESC) AS rn
    FROM seller_revenue
)
SELECT seller_state, rn, seller_id, revenue
FROM ranked
WHERE rn <= 3
ORDER BY seller_state, rn;