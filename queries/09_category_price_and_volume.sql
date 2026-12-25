-- ============================================================
-- Question: Which categories drive sales volume vs. high prices/revenue?
-- Goal: Compare items sold, average item price, revenue, and revenue
--       share across categories to separate traffic vs. profit drivers.
-- ============================================================

SELECT
    t.product_category_name_english AS category,
    COUNT(*) AS items_sold,
    ROUND(AVG(oi.price), 2) AS avg_item_price,
    ROUND(SUM(oi.price), 2) AS revenue,
    ROUND(
        SUM(oi.price) / SUM(SUM(oi.price)) OVER () * 100,
        2
    ) AS pct_of_total_revenue
FROM olist_order_items oi
JOIN olist_orders o ON o.order_id = oi.order_id
JOIN olist_products p ON p.product_id = oi.product_id
JOIN product_category_name_translation t
     ON t.product_category_name = p.product_category_name
WHERE o.order_status = 'delivered'
GROUP BY 1
ORDER BY revenue DESC
LIMIT 15;