-- ============================================================
-- Question: How do customers pay, and do installment buyers spend more?
-- Goal: Summarize order counts, total payment value, average payment
--       value, and average installments by payment_type.
-- ============================================================

SELECT
    p.payment_type,
    COUNT(DISTINCT p.order_id) AS orders,
    ROUND(SUM(p.payment_value), 2) AS total_value,
    ROUND(AVG(p.payment_value), 2) AS avg_payment_value,
    ROUND(AVG(p.payment_installments), 1) AS avg_installments
FROM olist_order_payments p
JOIN olist_orders o ON o.order_id = p.order_id
WHERE o.order_status = 'delivered'
GROUP BY 1
ORDER BY total_value DESC;