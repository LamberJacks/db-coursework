-- Какие пять последних активных заказов нужно обработать?
SELECT pizza_order_id, customer_id, created_at, status FROM pizza_order WHERE status IN ('new','confirmed','preparing','out_for_delivery') ORDER BY created_at DESC, pizza_order_id DESC LIMIT 5;
