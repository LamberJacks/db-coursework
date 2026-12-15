-- Какова сумма товаров в каждом заказе и кто его оформил?
SELECT o.pizza_order_id, c.full_name, sum(oi.quantity*oi.unit_price)+o.delivery_fee AS total_amount FROM pizza_order o JOIN customer c USING(customer_id) JOIN order_item oi USING(pizza_order_id) GROUP BY o.pizza_order_id,c.full_name,o.delivery_fee ORDER BY total_amount DESC,o.pizza_order_id;
