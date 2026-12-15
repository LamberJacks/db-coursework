\connect "m.goloshchapov"
\pset pager off
BEGIN;
DROP INDEX IF EXISTS public.ix_pizza_order_customer_id;
DROP INDEX IF EXISTS public.ix_order_item_pizza_order_id;
DROP INDEX IF EXISTS public.ix_order_item_pizza_id;
DROP INDEX IF EXISTS public.ix_pizza_ingredient_ingredient_id;
DROP INDEX IF EXISTS public.ix_pizza_order_active_created;
\echo PLANS_BEFORE_PROJECT_INDEXES
\echo BEFORE_01_easy
EXPLAIN (ANALYZE, BUFFERS, VERBOSE, COSTS) SELECT pizza_id, name, size_cm, base_price FROM pizza WHERE is_available AND base_price <= 750 ORDER BY base_price, name;
\echo BEFORE_02_easy
EXPLAIN (ANALYZE, BUFFERS, VERBOSE, COSTS) SELECT pizza_order_id, customer_id, created_at, status FROM pizza_order WHERE status IN ('new','confirmed','preparing','out_for_delivery') ORDER BY created_at DESC, pizza_order_id DESC LIMIT 5;
\echo BEFORE_03_easy
EXPLAIN (ANALYZE, BUFFERS, VERBOSE, COSTS) SELECT DISTINCT size_cm FROM pizza WHERE is_available ORDER BY size_cm;
\echo BEFORE_04_easy
EXPLAIN (ANALYZE, BUFFERS, VERBOSE, COSTS) SELECT round(avg(base_price),2) AS average_price, max(base_price) AS maximum_price, count(*) AS pizza_count FROM pizza WHERE is_available;
\echo BEFORE_05_medium
EXPLAIN (ANALYZE, BUFFERS, VERBOSE, COSTS) SELECT c.full_name, o.pizza_order_id, o.status, p.name, oi.quantity, oi.unit_price FROM customer c JOIN pizza_order o USING(customer_id) JOIN order_item oi USING(pizza_order_id) JOIN pizza p USING(pizza_id) ORDER BY o.pizza_order_id, p.name;
\echo BEFORE_06_medium
EXPLAIN (ANALYZE, BUFFERS, VERBOSE, COSTS) SELECT s.status, count(o.pizza_order_id) AS order_count FROM (VALUES ('new'),('confirmed'),('preparing'),('out_for_delivery'),('delivered'),('cancelled')) AS s(status) LEFT JOIN pizza_order o USING(status) GROUP BY s.status ORDER BY order_count DESC, s.status;
\echo BEFORE_07_medium
EXPLAIN (ANALYZE, BUFFERS, VERBOSE, COSTS) SELECT o.pizza_order_id, c.full_name, sum(oi.quantity*oi.unit_price)+o.delivery_fee AS total_amount FROM pizza_order o JOIN customer c USING(customer_id) JOIN order_item oi USING(pizza_order_id) GROUP BY o.pizza_order_id,c.full_name,o.delivery_fee ORDER BY total_amount DESC,o.pizza_order_id;
\echo BEFORE_08_hard
EXPLAIN (ANALYZE, BUFFERS, VERBOSE, COSTS) WITH order_totals AS (SELECT o.pizza_order_id,o.customer_id,sum(oi.quantity*oi.unit_price)+o.delivery_fee AS order_total FROM pizza_order o JOIN order_item oi USING(pizza_order_id) WHERE o.status='delivered' GROUP BY o.pizza_order_id,o.customer_id,o.delivery_fee), customer_totals AS (SELECT c.customer_id,c.full_name,count(ot.pizza_order_id) AS order_count,sum(ot.order_total) AS spent FROM customer c JOIN order_totals ot USING(customer_id) GROUP BY c.customer_id,c.full_name HAVING count(ot.pizza_order_id)>=2) SELECT customer_id,full_name,order_count,spent,rank() OVER(ORDER BY spent DESC) AS place FROM customer_totals ORDER BY place,customer_id;
\echo BEFORE_09_hard
EXPLAIN (ANALYZE, BUFFERS, VERBOSE, COSTS) WITH ingredient_cost AS (SELECT pi.pizza_id,sum(pi.quantity*CASE i.name WHEN 'Tomato sauce' THEN 0.08 WHEN 'Mozzarella' THEN 0.32 WHEN 'Pepperoni' THEN 0.45 ELSE 0.20 END) AS estimated_cost FROM pizza_ingredient pi JOIN ingredient i USING(ingredient_id) GROUP BY pi.pizza_id), size_medians AS (SELECT size_cm,percentile_cont(0.5) WITHIN GROUP(ORDER BY base_price) AS size_median FROM pizza GROUP BY size_cm) SELECT p.name,p.size_cm,round(coalesce(ic.estimated_cost,0),2) AS estimated_ingredient_cost,round((p.base_price-sm.size_median)::numeric,2) AS difference_from_size_median FROM pizza p JOIN size_medians sm USING(size_cm) LEFT JOIN ingredient_cost ic USING(pizza_id) ORDER BY p.size_cm,p.name;
\echo BEFORE_10_hard
EXPLAIN (ANALYZE, BUFFERS, VERBOSE, COSTS) WITH sales AS (SELECT p.pizza_id,p.name,coalesce(sum(oi.quantity) FILTER (WHERE o.status='delivered'),0) AS units_sold,count(DISTINCT o.customer_id) FILTER (WHERE o.status='delivered') AS unique_customers FROM pizza p LEFT JOIN order_item oi USING(pizza_id) LEFT JOIN pizza_order o USING(pizza_order_id) GROUP BY p.pizza_id,p.name), ranked AS (SELECT sales.*,dense_rank() OVER(ORDER BY units_sold DESC) AS sales_rank FROM sales) SELECT pizza_id,name,units_sold,unique_customers,sales_rank FROM ranked WHERE sales_rank<=5 ORDER BY sales_rank,name;
ROLLBACK;
\echo PLANS_AFTER_PROJECT_INDEXES
\echo AFTER_01_easy
EXPLAIN (ANALYZE, BUFFERS, VERBOSE, COSTS) SELECT pizza_id, name, size_cm, base_price FROM pizza WHERE is_available AND base_price <= 750 ORDER BY base_price, name;
\echo AFTER_02_easy
EXPLAIN (ANALYZE, BUFFERS, VERBOSE, COSTS) SELECT pizza_order_id, customer_id, created_at, status FROM pizza_order WHERE status IN ('new','confirmed','preparing','out_for_delivery') ORDER BY created_at DESC, pizza_order_id DESC LIMIT 5;
\echo AFTER_03_easy
EXPLAIN (ANALYZE, BUFFERS, VERBOSE, COSTS) SELECT DISTINCT size_cm FROM pizza WHERE is_available ORDER BY size_cm;
\echo AFTER_04_easy
EXPLAIN (ANALYZE, BUFFERS, VERBOSE, COSTS) SELECT round(avg(base_price),2) AS average_price, max(base_price) AS maximum_price, count(*) AS pizza_count FROM pizza WHERE is_available;
\echo AFTER_05_medium
EXPLAIN (ANALYZE, BUFFERS, VERBOSE, COSTS) SELECT c.full_name, o.pizza_order_id, o.status, p.name, oi.quantity, oi.unit_price FROM customer c JOIN pizza_order o USING(customer_id) JOIN order_item oi USING(pizza_order_id) JOIN pizza p USING(pizza_id) ORDER BY o.pizza_order_id, p.name;
\echo AFTER_06_medium
EXPLAIN (ANALYZE, BUFFERS, VERBOSE, COSTS) SELECT s.status, count(o.pizza_order_id) AS order_count FROM (VALUES ('new'),('confirmed'),('preparing'),('out_for_delivery'),('delivered'),('cancelled')) AS s(status) LEFT JOIN pizza_order o USING(status) GROUP BY s.status ORDER BY order_count DESC, s.status;
\echo AFTER_07_medium
EXPLAIN (ANALYZE, BUFFERS, VERBOSE, COSTS) SELECT o.pizza_order_id, c.full_name, sum(oi.quantity*oi.unit_price)+o.delivery_fee AS total_amount FROM pizza_order o JOIN customer c USING(customer_id) JOIN order_item oi USING(pizza_order_id) GROUP BY o.pizza_order_id,c.full_name,o.delivery_fee ORDER BY total_amount DESC,o.pizza_order_id;
\echo AFTER_08_hard
EXPLAIN (ANALYZE, BUFFERS, VERBOSE, COSTS) WITH order_totals AS (SELECT o.pizza_order_id,o.customer_id,sum(oi.quantity*oi.unit_price)+o.delivery_fee AS order_total FROM pizza_order o JOIN order_item oi USING(pizza_order_id) WHERE o.status='delivered' GROUP BY o.pizza_order_id,o.customer_id,o.delivery_fee), customer_totals AS (SELECT c.customer_id,c.full_name,count(ot.pizza_order_id) AS order_count,sum(ot.order_total) AS spent FROM customer c JOIN order_totals ot USING(customer_id) GROUP BY c.customer_id,c.full_name HAVING count(ot.pizza_order_id)>=2) SELECT customer_id,full_name,order_count,spent,rank() OVER(ORDER BY spent DESC) AS place FROM customer_totals ORDER BY place,customer_id;
\echo AFTER_09_hard
EXPLAIN (ANALYZE, BUFFERS, VERBOSE, COSTS) WITH ingredient_cost AS (SELECT pi.pizza_id,sum(pi.quantity*CASE i.name WHEN 'Tomato sauce' THEN 0.08 WHEN 'Mozzarella' THEN 0.32 WHEN 'Pepperoni' THEN 0.45 ELSE 0.20 END) AS estimated_cost FROM pizza_ingredient pi JOIN ingredient i USING(ingredient_id) GROUP BY pi.pizza_id), size_medians AS (SELECT size_cm,percentile_cont(0.5) WITHIN GROUP(ORDER BY base_price) AS size_median FROM pizza GROUP BY size_cm) SELECT p.name,p.size_cm,round(coalesce(ic.estimated_cost,0),2) AS estimated_ingredient_cost,round((p.base_price-sm.size_median)::numeric,2) AS difference_from_size_median FROM pizza p JOIN size_medians sm USING(size_cm) LEFT JOIN ingredient_cost ic USING(pizza_id) ORDER BY p.size_cm,p.name;
\echo AFTER_10_hard
EXPLAIN (ANALYZE, BUFFERS, VERBOSE, COSTS) WITH sales AS (SELECT p.pizza_id,p.name,coalesce(sum(oi.quantity) FILTER (WHERE o.status='delivered'),0) AS units_sold,count(DISTINCT o.customer_id) FILTER (WHERE o.status='delivered') AS unique_customers FROM pizza p LEFT JOIN order_item oi USING(pizza_id) LEFT JOIN pizza_order o USING(pizza_order_id) GROUP BY p.pizza_id,p.name), ranked AS (SELECT sales.*,dense_rank() OVER(ORDER BY units_sold DESC) AS sales_rank FROM sales) SELECT pizza_id,name,units_sold,unique_customers,sales_rank FROM ranked WHERE sales_rank<=5 ORDER BY sales_rank,name;
