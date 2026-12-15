-- Что заказал клиент и в каком статусе находится заказ?
SELECT c.full_name, o.pizza_order_id, o.status, p.name, oi.quantity, oi.unit_price FROM customer c JOIN pizza_order o USING(customer_id) JOIN order_item oi USING(pizza_order_id) JOIN pizza p USING(pizza_id) ORDER BY o.pizza_order_id, p.name;
