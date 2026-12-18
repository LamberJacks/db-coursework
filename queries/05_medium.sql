-- Какие пиццы заказал каждый клиент и каков статус заказа?
SELECT c.full_name, o.pizza_order_id, o.status, p.name AS pizza_name, oi.quantity, oi.unit_price FROM customer AS c JOIN pizza_order AS o USING (customer_id) JOIN order_item AS oi USING (pizza_order_id) JOIN pizza AS p USING (pizza_id) ORDER BY o.pizza_order_id, p.name;
