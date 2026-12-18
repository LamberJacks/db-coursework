INSERT INTO customer(full_name, phone, email, address, registered_at)
SELECT
  (ARRAY['Alex Morgan','Jamie Lee','Taylor Kim','Jordan Smith','Casey Brown','Riley Davis','Avery Wilson','Morgan Clark','Quinn Lewis','Drew Hall','Skyler Young','Reese Allen','Cameron King','Parker Scott','Robin Green'])[n],
  '+790000000' || lpad(n::text, 2, '0'),
  CASE WHEN n % 3 = 0 THEN NULL ELSE 'customer' || n || '@example.com' END,
  n || ' Main Street',
  now() - (n || ' days')::interval
FROM generate_series(1, 15) AS g(n);

INSERT INTO pizza(name, size_cm, base_price, is_vegetarian, is_available) VALUES
('Margherita',25,490,false,true),('Margherita Large',35,790,false,true),
('Pepperoni',30,690,false,true),('Four Cheese',30,750,true,true),
('Garden Veggie',30,640,true,true),('Hawaiian',30,710,false,true),
('BBQ Chicken',30,760,false,true),('Mushroom',25,560,true,true),
('Spicy Salami',35,890,false,true),('Pesto Chicken',30,780,false,true),
('Neapolitan',25,520,false,true),('Olive Garden',35,820,true,true),
('Meat Feast',35,990,false,true),('Spinach Feta',30,720,true,true),
('Kids Cheese',25,0,true,true);

INSERT INTO pizza_order(customer_id, created_at, pickup_period, status, notes)
SELECT
  (ARRAY[1,1,2,2,3,3,4,5,6,7,8,9,10,11,12,13,14,15])[n],
  now() - (n || ' days')::interval,
  tstzrange(now() + (n * 3 || ' hours')::interval,
            now() + (n * 3 + 1 || ' hours')::interval, '[)'),
  (ARRAY['completed','completed','completed','confirmed','preparing','cancelled',
         'completed','completed','completed','confirmed','preparing','cancelled',
         'completed','completed','confirmed','preparing','cancelled','completed'])[n],
  CASE WHEN n % 5 = 0 THEN NULL ELSE 'Customer note ' || n END
FROM generate_series(1, 18) AS g(n);

INSERT INTO order_item(pizza_order_id, pizza_id, quantity, unit_price)
SELECT o.pizza_order_id,
       ((o.pizza_order_id - 1) % 15) + 1,
       CASE WHEN o.pizza_order_id = 15 THEN 20
            ELSE (o.pizza_order_id % 3) + 1 END,
       p.base_price
FROM pizza_order AS o
JOIN pizza AS p ON p.pizza_id = ((o.pizza_order_id - 1) % 15) + 1;
