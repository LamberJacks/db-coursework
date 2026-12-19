-- Какие размеры пиццы представлены в доступном меню?
SELECT DISTINCT
    size_cm
FROM pizza
WHERE is_available
ORDER BY size_cm;
