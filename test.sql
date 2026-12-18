-- Посмотреть стоимость позиций по заказам и имя заказчика.
SELECT po.pizza_order_id, c.full_name, p.name AS pizza_name, oi.quantity, oi.unit_price, oi.quantity * oi.unit_price AS line_total
FROM pizza_order AS po
JOIN customer AS c USING (customer_id)
JOIN order_item AS oi USING (pizza_order_id)
JOIN pizza AS p USING (pizza_id)
ORDER BY po.pizza_order_id, p.name;
