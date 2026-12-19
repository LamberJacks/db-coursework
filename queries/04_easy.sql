-- Каковы средняя и максимальная цены доступных пицц?
SELECT
    round(avg(base_price), 2) AS average_price,
    max(base_price) AS maximum_price,
    count(*) AS pizza_count
FROM pizza
WHERE is_available;
