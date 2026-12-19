-- Найти самые продаваемые пиццы среди завершённых заказов,
-- включая все равные места.
WITH sales AS (
    SELECT
        p.pizza_id,
        p.name,
        coalesce(
            sum(oi.quantity) FILTER (WHERE o.status = 'completed'),
            0
        ) AS units_sold,
        count(DISTINCT o.customer_id)
            FILTER (WHERE o.status = 'completed') AS unique_customers
    FROM pizza AS p
    LEFT JOIN order_item AS oi
        USING (pizza_id)
    LEFT JOIN pizza_order AS o
        USING (pizza_order_id)
    GROUP BY
        p.pizza_id,
        p.name
),
ranked AS (
    SELECT
        sales.*,
        dense_rank() OVER (ORDER BY units_sold DESC) AS sales_rank
    FROM sales
)
SELECT
    pizza_id,
    name,
    units_sold,
    unique_customers,
    sales_rank
FROM ranked
WHERE sales_rank <= 5
ORDER BY
    sales_rank,
    name;
