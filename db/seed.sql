\connect "m.goloshchapov"
INSERT INTO customer(full_name,phone,email,address) VALUES
('Alex Morgan','+79000000001','alex@example.com','12 Green Street'),('Jamie Lee','+79000000002','jamie@example.com','8 River Road'),('Taylor Kim','+79000000003',NULL,'5 Oak Avenue'),('Jordan Smith','+79000000004','jordan@example.com','19 Hill Lane'),('Casey Brown','+79000000005',NULL,'2 Lake Street'),('Riley Davis','+79000000006','riley@example.com','44 Pine Road'),('Avery Wilson','+79000000007',NULL,'7 Birch Avenue'),('Morgan Clark','+79000000008','morgan@example.com','31 Cedar Street'),('Quinn Lewis','+79000000009',NULL,'9 Maple Road'),('Drew Hall','+79000000010','drew@example.com','16 Park Lane'),('Skyler Young','+79000000011',NULL,'21 Main Street'),('Reese Allen','+79000000012','reese@example.com','3 Sunset Boulevard'),('Cameron King','+79000000013',NULL,'27 Garden Road'),('Parker Scott','+79000000014','parker@example.com','10 North Street'),('Robin Green','+79000000015',NULL,'6 West Avenue');
INSERT INTO pizza(name,size_cm,base_price,is_vegetarian) VALUES
('Margherita',25,490,false),('Margherita Large',35,790,false),('Pepperoni',30,690,false),('Four Cheese',30,750,true),('Garden Veggie',30,640,true),('Hawaiian',30,710,false),('BBQ Chicken',30,760,false),('Mushroom',25,560,true),('Spicy Salami',35,890,false),('Pesto Chicken',30,780,false),('Neapolitan',25,520,false),('Olive Garden',35,820,true),('Meat Feast',35,990,false),('Spinach Feta',30,720,true),('Kids Cheese',25,0,true);
INSERT INTO ingredient(name,unit,stock_quantity,reorder_level) VALUES
('Tomato sauce','g',12000,2000),('Mozzarella','g',9000,1500),('Pepperoni','g',5000,1000),('Basil','g',800,200),('Parmesan','g',2500,400),('Mushroom','g',3500,700),('Pineapple','g',1800,300),('Ham','g',2800,500),('Chicken','g',4000,800),('Bell pepper','g',3200,600),('Olive','g',1600,300),('Spinach','g',1900,350),('Feta','g',1700,350),('Flour','g',0,10000),('BBQ sauce','g',2600,500);
INSERT INTO pizza_ingredient(pizza_id,ingredient_id,quantity)
SELECT p.pizza_id, i.ingredient_id, CASE WHEN i.unit='g' THEN 80 ELSE 1 END
FROM pizza p CROSS JOIN ingredient i WHERE (p.pizza_id + i.ingredient_id) % 4 = 0;
INSERT INTO pizza_order(customer_id,created_at,delivery_period,status,delivery_fee,notes)
SELECT c.customer_id, now() - (n||' days')::interval,
       tstzrange(now() + ((n*3+1)||' hours')::interval, now() + ((n*3+2)||' hours')::interval, '[)'),
       (ARRAY['delivered','delivered','confirmed','preparing','cancelled'])[1+(n%5)],
       CASE WHEN n%4=0 THEN 0 ELSE 99 END,
       CASE WHEN n%6=0 THEN NULL ELSE 'Leave at the door' END
FROM generate_series(1,18) n JOIN customer c ON c.customer_id=((n-1)%15)+1;
INSERT INTO order_item(pizza_order_id,pizza_id,quantity,unit_price)
SELECT o.pizza_order_id, ((o.pizza_order_id-1)%15)+1, (o.pizza_order_id%3)+1, p.base_price
FROM pizza_order o JOIN pizza p ON p.pizza_id=((o.pizza_order_id-1)%15)+1;
