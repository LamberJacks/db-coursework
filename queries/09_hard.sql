-- Для каждой пиццы сравнить её цену со средней ценой пицц
-- того же размера и показать место по цене внутри размера.
WITH size_stats AS (
    SELECT
        size_cm,
        avg(base_price) AS avg_price
    FROM pizza
    WHERE is_available
    GROUP BY size_cm
),
ranked AS (
    SELECT
        p.pizza_id,
        p.name,
        p.size_cm,
        p.base_price,
        s.avg_price,
        rank() OVER (
            PARTITION BY p.size_cm
            ORDER BY p.base_price DESC
        ) AS price_rank
    FROM pizza AS p
    JOIN size_stats AS s
        USING (size_cm)
    WHERE p.is_available
)
SELECT
    name,
    size_cm,
    base_price,
    round(avg_price, 2) AS size_average,
    round((base_price - avg_price)::numeric, 2) AS difference_from_average,
    price_rank
FROM ranked
ORDER BY
    size_cm,
    price_rank,
    name;
