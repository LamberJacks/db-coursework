-- Какие доступные пиццы стоят не дороже указанной суммы?
SELECT pizza_id, name, size_cm, base_price FROM pizza WHERE is_available AND base_price <= 750 ORDER BY base_price, name;
