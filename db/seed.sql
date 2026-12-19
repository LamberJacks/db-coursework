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

-- Test data for review. customer_id and pizza_id refer to the seed records above.
INSERT INTO review (customer_id, pizza_id, rating, comment, created_at) VALUES
(1, 1, 5, 'Classic taste and a good thin crust.', now() - interval '14 days'),
(2, 3, 5, 'Great pepperoni, nicely balanced flavor.', now() - interval '13 days'),
(3, 4, 4, 'Rich cheese flavor, very filling.', now() - interval '12 days'),
(4, 5, 5, 'Fresh vegetables and a light taste.', now() - interval '11 days'),
(5, 6, 4, 'Good combination of sweet and savory.', now() - interval '10 days'),
(6, 7, 5, 'The barbecue sauce tastes excellent.', now() - interval '9 days'),
(7, 8, 4, 'Lots of mushrooms and a soft base.', now() - interval '8 days'),
(8, 9, 5, 'Spicy and flavorful, just as expected.', now() - interval '7 days'),
(9, 10, 4, 'The pesto gives it a distinctive taste.', now() - interval '6 days'),
(10, 11, 5, 'Simple, fresh, and delicious.', now() - interval '5 days'),
(11, 12, 4, 'Good vegetarian option.', now() - interval '4 days'),
(12, 13, 5, 'Plenty of toppings and a generous portion.', now() - interval '3 days'),
(13, 14, 4, 'Nice balance of spinach and feta.', now() - interval '2 days'),
(14, 2, 5, 'Large size is worth the price.', now() - interval '1 day'),
(15, 15, 5, 'A good small pizza for kids.', now());
