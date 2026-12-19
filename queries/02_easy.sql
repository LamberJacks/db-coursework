-- Какие пять последних заказов ещё готовятся или ожидают выдачи?
SELECT
    pizza_order_id,
    customer_id,
    created_at,
    status
FROM pizza_order
WHERE status IN ('new', 'confirmed', 'preparing', 'ready')
ORDER BY
    created_at DESC,
    pizza_order_id DESC
LIMIT 5;
