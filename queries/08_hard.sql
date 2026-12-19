-- Ранжировать клиентов по сумме завершённых заказов;
-- учитывать клиентов минимум с двумя такими заказами.
WITH order_totals AS (
    SELECT
        o.pizza_order_id,
        o.customer_id,
        sum(oi.quantity * oi.unit_price) AS order_total
    FROM pizza_order AS o
    JOIN order_item AS oi
        USING (pizza_order_id)
    WHERE o.status = 'completed'
    GROUP BY
        o.pizza_order_id,
        o.customer_id
),
customer_totals AS (
    SELECT
        c.customer_id,
        c.full_name,
        count(ot.pizza_order_id) AS order_count,
        sum(ot.order_total) AS spent
    FROM customer AS c
    JOIN order_totals AS ot
        USING (customer_id)
    GROUP BY
        c.customer_id,
        c.full_name
    HAVING count(ot.pizza_order_id) >= 2
)
SELECT
    customer_id,
    full_name,
    order_count,
    spent,
    rank() OVER (ORDER BY spent DESC) AS place
FROM customer_totals
ORDER BY
    place,
    customer_id;
