-- Какова стоимость позиций в каждом заказе и кто его оформил?
SELECT
    o.pizza_order_id,
    c.full_name,
    coalesce(sum(oi.quantity * oi.unit_price), 0) AS total_amount
FROM pizza_order AS o
JOIN customer AS c
    USING (customer_id)
LEFT JOIN order_item AS oi
    USING (pizza_order_id)
GROUP BY
    o.pizza_order_id,
    c.full_name
ORDER BY
    total_amount DESC,
    o.pizza_order_id;
