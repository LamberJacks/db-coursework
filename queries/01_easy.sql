-- Какие доступные пиццы стоят от 500 до 800 рублей?
SELECT
    pizza_id,
    name,
    size_cm,
    base_price
FROM pizza
WHERE is_available
  AND base_price BETWEEN 500 AND 800
ORDER BY
    base_price,
    name;
