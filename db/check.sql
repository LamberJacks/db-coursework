\connect "m.goloshchapov"
\set ON_ERROR_STOP on

DO $$
BEGIN
  IF (SELECT count(*) FROM customer) < 15
     OR (SELECT count(*) FROM pizza) < 9
     OR (SELECT count(*) FROM pizza_order) < 15
     OR (SELECT count(*) FROM order_item) < 9 THEN
    RAISE EXCEPTION 'Seed data does not meet minimum row counts';
  END IF;
END $$;

DO $$
BEGIN
  BEGIN
    INSERT INTO customer(full_name, phone, address)
    SELECT 'Duplicate phone test', phone, 'Test address'
    FROM customer ORDER BY customer_id LIMIT 1;
    RAISE EXCEPTION 'UNIQUE check failed: duplicate phone was accepted';
  EXCEPTION WHEN unique_violation THEN NULL;
  END;

  BEGIN
    INSERT INTO order_item(pizza_order_id, pizza_id, quantity, unit_price)
    SELECT pizza_order_id, pizza_id, 21, unit_price
    FROM order_item ORDER BY order_item_id LIMIT 1;
    RAISE EXCEPTION 'CHECK test failed: quantity above maximum was accepted';
  EXCEPTION WHEN check_violation THEN NULL;
  END;

  BEGIN
    INSERT INTO pizza_order(customer_id, pickup_period)
    VALUES (-1, tstzrange(now(), now() + interval '30 minutes', '[)'));
    RAISE EXCEPTION 'FOREIGN KEY test failed: missing customer was accepted';
  EXCEPTION WHEN foreign_key_violation THEN NULL;
  END;

  BEGIN
    INSERT INTO pizza_order(customer_id, pickup_period, status)
    SELECT customer_id, pickup_period, 'confirmed'
    FROM pizza_order WHERE status <> 'cancelled' ORDER BY pizza_order_id LIMIT 1;
    RAISE EXCEPTION 'EXCLUDE test failed: overlapping pickup was accepted';
  EXCEPTION WHEN exclusion_violation THEN NULL;
  END;
END $$;

SELECT 'validation checks passed' AS result;
\echo 'Query 01'
\ir ../queries/01_easy.sql
\echo 'Query 02'
\ir ../queries/02_easy.sql
\echo 'Query 03'
\ir ../queries/03_easy.sql
\echo 'Query 04'
\ir ../queries/04_easy.sql
\echo 'Query 05'
\ir ../queries/05_medium.sql
\echo 'Query 06'
\ir ../queries/06_medium.sql
\echo 'Query 07'
\ir ../queries/07_medium.sql
\echo 'Query 08'
\ir ../queries/08_hard.sql
\echo 'Query 09'
\ir ../queries/09_hard.sql
\echo 'Query 10'
\ir ../queries/10_hard.sql
