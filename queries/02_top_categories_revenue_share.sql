-- ============================================================
-- Question: Which product categories generate the most revenue,
--           and what share of total product revenue does each represent?
-- Goal: Rank delivered product categories by revenue and compute
--       each category's percentage share of total product revenue.
-- ============================================================

WITH category_revenue AS (
    SELECT 
        pc.product_category_name_english AS category,
        ROUND(SUM(oi.price),2) AS revenue
    FROM olist_orders o 
    JOIN olist_order_items oi ON oi.order_id = o.order_id
    JOIN olist_products p ON p.product_id = oi.product_id
    JOIN product_category_name_translation pc ON pc.product_category_name = p.product_category_name
    WHERE o.order_status = 'delivered'
    GROUP BY pc.product_category_name_english

)
SELECT
    category,
    revenue,
    ROUND((revenue/SUM(revenue) OVER()) * 100,2) AS pct_of_total
FROM category_revenue
ORDER BY revenue DESC
LIMIT 10;
