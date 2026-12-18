\connect "m.goloshchapov"
\pset pager off
BEGIN;
DROP INDEX IF EXISTS public.ix_pizza_order_customer_id;
DROP INDEX IF EXISTS public.ix_order_item_pizza_id;
DROP INDEX IF EXISTS public.ix_pizza_order_open_created;
\echo PLANS_BEFORE_PROJECT_INDEXES
\echo BEFORE_02_easy_active_orders
EXPLAIN (ANALYZE, BUFFERS) SELECT pizza_order_id, customer_id, created_at, status FROM pizza_order WHERE status IN ('new','confirmed','preparing','ready') ORDER BY created_at DESC, pizza_order_id DESC LIMIT 5;
\echo BEFORE_05_medium_order_details
EXPLAIN (ANALYZE, BUFFERS) SELECT c.full_name, o.pizza_order_id, o.status, p.name, oi.quantity, oi.unit_price FROM customer AS c JOIN pizza_order AS o USING (customer_id) JOIN order_item AS oi USING (pizza_order_id) JOIN pizza AS p USING (pizza_id) ORDER BY o.pizza_order_id, p.name;
\echo BEFORE_07_medium_order_totals
EXPLAIN (ANALYZE, BUFFERS) SELECT o.pizza_order_id, c.full_name, coalesce(sum(oi.quantity * oi.unit_price),0) AS total_amount FROM pizza_order AS o JOIN customer AS c USING (customer_id) LEFT JOIN order_item AS oi USING (pizza_order_id) GROUP BY o.pizza_order_id, c.full_name ORDER BY total_amount DESC, o.pizza_order_id;
\echo BEFORE_10_hard_sales
EXPLAIN (ANALYZE, BUFFERS) WITH sales AS (SELECT p.pizza_id, p.name, coalesce(sum(oi.quantity) FILTER (WHERE o.status = 'completed'),0) AS units_sold, count(DISTINCT o.customer_id) FILTER (WHERE o.status = 'completed') AS unique_customers FROM pizza AS p LEFT JOIN order_item AS oi USING (pizza_id) LEFT JOIN pizza_order AS o USING (pizza_order_id) GROUP BY p.pizza_id, p.name) SELECT * FROM sales ORDER BY units_sold DESC, name;
CREATE INDEX ix_pizza_order_customer_id ON pizza_order(customer_id);
CREATE INDEX ix_order_item_pizza_id ON order_item(pizza_id);
CREATE INDEX ix_pizza_order_open_created ON pizza_order(created_at DESC) WHERE status IN ('new','confirmed','preparing','ready');
ANALYZE;
\echo PLANS_AFTER_PROJECT_INDEXES
\echo AFTER_02_easy_active_orders
EXPLAIN (ANALYZE, BUFFERS) SELECT pizza_order_id, customer_id, created_at, status FROM pizza_order WHERE status IN ('new','confirmed','preparing','ready') ORDER BY created_at DESC, pizza_order_id DESC LIMIT 5;
\echo AFTER_05_medium_order_details
EXPLAIN (ANALYZE, BUFFERS) SELECT c.full_name, o.pizza_order_id, o.status, p.name, oi.quantity, oi.unit_price FROM customer AS c JOIN pizza_order AS o USING (customer_id) JOIN order_item AS oi USING (pizza_order_id) JOIN pizza AS p USING (pizza_id) ORDER BY o.pizza_order_id, p.name;
\echo AFTER_07_medium_order_totals
EXPLAIN (ANALYZE, BUFFERS) SELECT o.pizza_order_id, c.full_name, coalesce(sum(oi.quantity * oi.unit_price),0) AS total_amount FROM pizza_order AS o JOIN customer AS c USING (customer_id) LEFT JOIN order_item AS oi USING (pizza_order_id) GROUP BY o.pizza_order_id, c.full_name ORDER BY total_amount DESC, o.pizza_order_id;
\echo AFTER_10_hard_sales
EXPLAIN (ANALYZE, BUFFERS) WITH sales AS (SELECT p.pizza_id, p.name, coalesce(sum(oi.quantity) FILTER (WHERE o.status = 'completed'),0) AS units_sold, count(DISTINCT o.customer_id) FILTER (WHERE o.status = 'completed') AS unique_customers FROM pizza AS p LEFT JOIN order_item AS oi USING (pizza_id) LEFT JOIN pizza_order AS o USING (pizza_order_id) GROUP BY p.pizza_id, p.name) SELECT * FROM sales ORDER BY units_sold DESC, name;
ROLLBACK;
