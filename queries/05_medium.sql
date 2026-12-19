-- Какие пиццы заказал каждый клиент, каков статус заказа
-- и какую оценку этот клиент оставил для соответствующей пиццы?
SELECT
    c.full_name,
    o.pizza_order_id,
    o.status,
    p.name AS pizza_name,
    oi.quantity,
    oi.unit_price,
    r.rating AS customer_rating,
    r.comment AS review_comment
FROM customer AS c
JOIN pizza_order AS o
    USING (customer_id)
JOIN order_item AS oi
    USING (pizza_order_id)
JOIN pizza AS p
    USING (pizza_id)
LEFT JOIN LATERAL (
    SELECT
        rv.rating,
        rv.comment
    FROM review AS rv
    WHERE rv.customer_id = c.customer_id
      AND rv.pizza_id = p.pizza_id
    ORDER BY
        rv.created_at DESC,
        rv.review_id DESC
    LIMIT 1
) AS r
    ON true
ORDER BY
    o.pizza_order_id,
    p.name;
