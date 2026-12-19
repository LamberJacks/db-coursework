-- Сколько заказов каждого статуса оформлено,
-- включая статусы без заказов?
SELECT
    s.status,
    count(o.pizza_order_id) AS order_count
FROM (
    VALUES
        ('new'),
        ('confirmed'),
        ('preparing'),
        ('ready'),
        ('completed'),
        ('cancelled')
) AS s(status)
LEFT JOIN pizza_order AS o
    USING (status)
GROUP BY s.status
ORDER BY
    order_count DESC,
    s.status;
