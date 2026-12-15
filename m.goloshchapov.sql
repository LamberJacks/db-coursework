--
-- PostgreSQL database dump
--

\restrict 4BQbqunHJctOTlAQkYdomUPLeYR1fZrKu12ygs4j66jgFAbYnkS8lghMcQE9gKb

-- Dumped from database version 17.12 (Debian 17.12-1.pgdg13+1)
-- Dumped by pg_dump version 17.12 (Debian 17.12-1.pgdg13+1)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

DROP DATABASE IF EXISTS "m.goloshchapov";
--
-- Name: m.goloshchapov; Type: DATABASE; Schema: -; Owner: -
--

CREATE DATABASE "m.goloshchapov" WITH TEMPLATE = template0 ENCODING = 'UTF8' LOCALE_PROVIDER = libc LOCALE = 'C';


\unrestrict 4BQbqunHJctOTlAQkYdomUPLeYR1fZrKu12ygs4j66jgFAbYnkS8lghMcQE9gKb
\connect "m.goloshchapov"
\restrict 4BQbqunHJctOTlAQkYdomUPLeYR1fZrKu12ygs4j66jgFAbYnkS8lghMcQE9gKb

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: btree_gist; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS btree_gist WITH SCHEMA public;


--
-- Name: EXTENSION btree_gist; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION btree_gist IS 'support for indexing common datatypes in GiST';


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: customer; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.customer (
    customer_id bigint NOT NULL,
    full_name text NOT NULL,
    phone text NOT NULL,
    email text,
    address text NOT NULL,
    registered_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_customer_address CHECK (((length(address) >= 5) AND (length(address) <= 240))),
    CONSTRAINT ck_customer_email CHECK (((email IS NULL) OR (email ~ '^[^@]+@[^@]+$'::text))),
    CONSTRAINT ck_customer_full_name CHECK (((length(full_name) >= 2) AND (length(full_name) <= 120))),
    CONSTRAINT ck_customer_phone CHECK ((phone ~ '^\+[1-9][0-9]{7,14}$'::text))
);


--
-- Name: customer_customer_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.customer ALTER COLUMN customer_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.customer_customer_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: ingredient; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ingredient (
    ingredient_id bigint NOT NULL,
    name text NOT NULL,
    unit text NOT NULL,
    stock_quantity numeric(10,2) DEFAULT 0 NOT NULL,
    reorder_level numeric(10,2) DEFAULT 0 NOT NULL,
    CONSTRAINT ck_ingredient_name CHECK (((length(name) >= 2) AND (length(name) <= 60))),
    CONSTRAINT ck_ingredient_reorder_level CHECK ((reorder_level >= (0)::numeric)),
    CONSTRAINT ck_ingredient_stock CHECK ((stock_quantity >= (0)::numeric)),
    CONSTRAINT ck_ingredient_unit CHECK ((unit = ANY (ARRAY['g'::text, 'ml'::text, 'piece'::text])))
);


--
-- Name: ingredient_ingredient_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.ingredient ALTER COLUMN ingredient_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.ingredient_ingredient_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: order_item; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.order_item (
    order_item_id bigint NOT NULL,
    pizza_order_id bigint NOT NULL,
    pizza_id bigint NOT NULL,
    quantity smallint NOT NULL,
    unit_price numeric(8,2) NOT NULL,
    CONSTRAINT ck_order_item_quantity CHECK (((quantity >= 1) AND (quantity <= 20))),
    CONSTRAINT ck_order_item_unit_price CHECK ((unit_price >= (0)::numeric))
);


--
-- Name: order_item_order_item_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.order_item ALTER COLUMN order_item_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.order_item_order_item_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: pizza; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pizza (
    pizza_id bigint NOT NULL,
    name text NOT NULL,
    size_cm smallint NOT NULL,
    base_price numeric(8,2) NOT NULL,
    is_vegetarian boolean DEFAULT false NOT NULL,
    is_available boolean DEFAULT true NOT NULL,
    CONSTRAINT ck_pizza_base_price CHECK ((base_price >= (0)::numeric)),
    CONSTRAINT ck_pizza_name CHECK (((length(name) >= 2) AND (length(name) <= 80))),
    CONSTRAINT ck_pizza_size CHECK ((size_cm = ANY (ARRAY[25, 30, 35])))
);


--
-- Name: pizza_ingredient; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pizza_ingredient (
    pizza_id bigint NOT NULL,
    ingredient_id bigint NOT NULL,
    quantity numeric(8,2) NOT NULL,
    CONSTRAINT ck_pizza_ingredient_quantity CHECK ((quantity > (0)::numeric))
);


--
-- Name: pizza_order; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pizza_order (
    pizza_order_id bigint NOT NULL,
    customer_id bigint NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    delivery_period tstzrange NOT NULL,
    status text DEFAULT 'new'::text NOT NULL,
    delivery_fee numeric(8,2) DEFAULT 0 NOT NULL,
    notes text,
    CONSTRAINT ck_order_delivery_period CHECK (((NOT isempty(delivery_period)) AND lower_inc(delivery_period) AND (NOT upper_inc(delivery_period)))),
    CONSTRAINT ck_pizza_order_delivery_fee CHECK ((delivery_fee >= (0)::numeric)),
    CONSTRAINT ck_pizza_order_status CHECK ((status = ANY (ARRAY['new'::text, 'confirmed'::text, 'preparing'::text, 'out_for_delivery'::text, 'delivered'::text, 'cancelled'::text])))
);


--
-- Name: pizza_order_pizza_order_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.pizza_order ALTER COLUMN pizza_order_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.pizza_order_pizza_order_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: pizza_pizza_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.pizza ALTER COLUMN pizza_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.pizza_pizza_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Data for Name: customer; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.customer (customer_id, full_name, phone, email, address, registered_at) FROM stdin;
1	Alex Morgan	+79000000001	alex@example.com	12 Green Street	2026-12-15 15:52:37.018206+00
2	Jamie Lee	+79000000002	jamie@example.com	8 River Road	2026-12-15 15:52:37.018206+00
3	Taylor Kim	+79000000003	\N	5 Oak Avenue	2026-12-15 15:52:37.018206+00
4	Jordan Smith	+79000000004	jordan@example.com	19 Hill Lane	2026-12-15 15:52:37.018206+00
5	Casey Brown	+79000000005	\N	2 Lake Street	2026-12-15 15:52:37.018206+00
6	Riley Davis	+79000000006	riley@example.com	44 Pine Road	2026-12-15 15:52:37.018206+00
7	Avery Wilson	+79000000007	\N	7 Birch Avenue	2026-12-15 15:52:37.018206+00
8	Morgan Clark	+79000000008	morgan@example.com	31 Cedar Street	2026-12-15 15:52:37.018206+00
9	Quinn Lewis	+79000000009	\N	9 Maple Road	2026-12-15 15:52:37.018206+00
10	Drew Hall	+79000000010	drew@example.com	16 Park Lane	2026-12-15 15:52:37.018206+00
11	Skyler Young	+79000000011	\N	21 Main Street	2026-12-15 15:52:37.018206+00
12	Reese Allen	+79000000012	reese@example.com	3 Sunset Boulevard	2026-12-15 15:52:37.018206+00
13	Cameron King	+79000000013	\N	27 Garden Road	2026-12-15 15:52:37.018206+00
14	Parker Scott	+79000000014	parker@example.com	10 North Street	2026-12-15 15:52:37.018206+00
15	Robin Green	+79000000015	\N	6 West Avenue	2026-12-15 15:52:37.018206+00
\.


--
-- Data for Name: ingredient; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.ingredient (ingredient_id, name, unit, stock_quantity, reorder_level) FROM stdin;
1	Tomato sauce	g	12000.00	2000.00
2	Mozzarella	g	9000.00	1500.00
3	Pepperoni	g	5000.00	1000.00
4	Basil	g	800.00	200.00
5	Parmesan	g	2500.00	400.00
6	Mushroom	g	3500.00	700.00
7	Pineapple	g	1800.00	300.00
8	Ham	g	2800.00	500.00
9	Chicken	g	4000.00	800.00
10	Bell pepper	g	3200.00	600.00
11	Olive	g	1600.00	300.00
12	Spinach	g	1900.00	350.00
13	Feta	g	1700.00	350.00
14	Flour	g	0.00	10000.00
15	BBQ sauce	g	2600.00	500.00
\.


--
-- Data for Name: order_item; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.order_item (order_item_id, pizza_order_id, pizza_id, quantity, unit_price) FROM stdin;
1	1	1	2	490.00
2	2	2	3	790.00
3	3	3	1	690.00
4	4	4	2	750.00
5	5	5	3	640.00
6	6	6	1	710.00
7	7	7	2	760.00
8	8	8	3	560.00
9	9	9	1	890.00
10	10	10	2	780.00
11	11	11	3	520.00
12	12	12	1	820.00
13	13	13	2	990.00
14	14	14	3	720.00
15	15	15	1	0.00
16	16	1	2	490.00
17	17	2	3	790.00
18	18	3	1	690.00
\.


--
-- Data for Name: pizza; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.pizza (pizza_id, name, size_cm, base_price, is_vegetarian, is_available) FROM stdin;
1	Margherita	25	490.00	f	t
2	Margherita Large	35	790.00	f	t
3	Pepperoni	30	690.00	f	t
4	Four Cheese	30	750.00	t	t
5	Garden Veggie	30	640.00	t	t
6	Hawaiian	30	710.00	f	t
7	BBQ Chicken	30	760.00	f	t
8	Mushroom	25	560.00	t	t
9	Spicy Salami	35	890.00	f	t
10	Pesto Chicken	30	780.00	f	t
11	Neapolitan	25	520.00	f	t
12	Olive Garden	35	820.00	t	t
13	Meat Feast	35	990.00	f	t
14	Spinach Feta	30	720.00	t	t
15	Kids Cheese	25	0.00	t	t
\.


--
-- Data for Name: pizza_ingredient; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.pizza_ingredient (pizza_id, ingredient_id, quantity) FROM stdin;
1	3	80.00
1	7	80.00
1	11	80.00
1	15	80.00
2	2	80.00
2	6	80.00
2	10	80.00
2	14	80.00
3	1	80.00
3	5	80.00
3	9	80.00
3	13	80.00
4	4	80.00
4	8	80.00
4	12	80.00
5	3	80.00
5	7	80.00
5	11	80.00
5	15	80.00
6	2	80.00
6	6	80.00
6	10	80.00
6	14	80.00
7	1	80.00
7	5	80.00
7	9	80.00
7	13	80.00
8	4	80.00
8	8	80.00
8	12	80.00
9	3	80.00
9	7	80.00
9	11	80.00
9	15	80.00
10	2	80.00
10	6	80.00
10	10	80.00
10	14	80.00
11	1	80.00
11	5	80.00
11	9	80.00
11	13	80.00
12	4	80.00
12	8	80.00
12	12	80.00
13	3	80.00
13	7	80.00
13	11	80.00
13	15	80.00
14	2	80.00
14	6	80.00
14	10	80.00
14	14	80.00
15	1	80.00
15	5	80.00
15	9	80.00
15	13	80.00
\.


--
-- Data for Name: pizza_order; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.pizza_order (pizza_order_id, customer_id, created_at, delivery_period, status, delivery_fee, notes) FROM stdin;
1	1	2026-11-29 15:52:37.022032+00	["2026-12-17 16:52:37.022032+00","2026-12-17 17:52:37.022032+00")	delivered	0.00	Leave at the door
2	1	2026-12-14 15:52:37.022032+00	["2026-12-15 19:52:37.022032+00","2026-12-15 20:52:37.022032+00")	delivered	99.00	Leave at the door
3	2	2026-11-28 15:52:37.022032+00	["2026-12-17 19:52:37.022032+00","2026-12-17 20:52:37.022032+00")	confirmed	99.00	Leave at the door
4	2	2026-12-13 15:52:37.022032+00	["2026-12-15 22:52:37.022032+00","2026-12-15 23:52:37.022032+00")	confirmed	99.00	Leave at the door
5	3	2026-11-27 15:52:37.022032+00	["2026-12-17 22:52:37.022032+00","2026-12-17 23:52:37.022032+00")	preparing	99.00	\N
6	3	2026-12-12 15:52:37.022032+00	["2026-12-16 01:52:37.022032+00","2026-12-16 02:52:37.022032+00")	preparing	99.00	Leave at the door
7	4	2026-12-11 15:52:37.022032+00	["2026-12-16 04:52:37.022032+00","2026-12-16 05:52:37.022032+00")	cancelled	0.00	Leave at the door
8	5	2026-12-10 15:52:37.022032+00	["2026-12-16 07:52:37.022032+00","2026-12-16 08:52:37.022032+00")	delivered	99.00	Leave at the door
9	6	2026-12-09 15:52:37.022032+00	["2026-12-16 10:52:37.022032+00","2026-12-16 11:52:37.022032+00")	delivered	99.00	\N
10	7	2026-12-08 15:52:37.022032+00	["2026-12-16 13:52:37.022032+00","2026-12-16 14:52:37.022032+00")	confirmed	99.00	Leave at the door
11	8	2026-12-07 15:52:37.022032+00	["2026-12-16 16:52:37.022032+00","2026-12-16 17:52:37.022032+00")	preparing	0.00	Leave at the door
12	9	2026-12-06 15:52:37.022032+00	["2026-12-16 19:52:37.022032+00","2026-12-16 20:52:37.022032+00")	cancelled	99.00	Leave at the door
13	10	2026-12-05 15:52:37.022032+00	["2026-12-16 22:52:37.022032+00","2026-12-16 23:52:37.022032+00")	delivered	99.00	Leave at the door
14	11	2026-12-04 15:52:37.022032+00	["2026-12-17 01:52:37.022032+00","2026-12-17 02:52:37.022032+00")	delivered	99.00	Leave at the door
15	12	2026-12-03 15:52:37.022032+00	["2026-12-17 04:52:37.022032+00","2026-12-17 05:52:37.022032+00")	confirmed	0.00	\N
16	13	2026-12-02 15:52:37.022032+00	["2026-12-17 07:52:37.022032+00","2026-12-17 08:52:37.022032+00")	preparing	99.00	Leave at the door
17	14	2026-12-01 15:52:37.022032+00	["2026-12-17 10:52:37.022032+00","2026-12-17 11:52:37.022032+00")	cancelled	99.00	Leave at the door
18	15	2026-11-30 15:52:37.022032+00	["2026-12-17 13:52:37.022032+00","2026-12-17 14:52:37.022032+00")	delivered	99.00	Leave at the door
\.


--
-- Name: customer_customer_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.customer_customer_id_seq', 23, true);


--
-- Name: ingredient_ingredient_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.ingredient_ingredient_id_seq', 15, true);


--
-- Name: order_item_order_item_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.order_item_order_item_id_seq', 18, true);


--
-- Name: pizza_order_pizza_order_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.pizza_order_pizza_order_id_seq', 34, true);


--
-- Name: pizza_pizza_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.pizza_pizza_id_seq', 23, true);


--
-- Name: pizza_order ex_customer_delivery_overlap; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pizza_order
    ADD CONSTRAINT ex_customer_delivery_overlap EXCLUDE USING gist (customer_id WITH =, delivery_period WITH &&) WHERE ((status <> 'cancelled'::text));


--
-- Name: customer pk_customer; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.customer
    ADD CONSTRAINT pk_customer PRIMARY KEY (customer_id);


--
-- Name: ingredient pk_ingredient; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ingredient
    ADD CONSTRAINT pk_ingredient PRIMARY KEY (ingredient_id);


--
-- Name: order_item pk_order_item; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_item
    ADD CONSTRAINT pk_order_item PRIMARY KEY (order_item_id);


--
-- Name: pizza pk_pizza; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pizza
    ADD CONSTRAINT pk_pizza PRIMARY KEY (pizza_id);


--
-- Name: pizza_ingredient pk_pizza_ingredient; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pizza_ingredient
    ADD CONSTRAINT pk_pizza_ingredient PRIMARY KEY (pizza_id, ingredient_id);


--
-- Name: pizza_order pk_pizza_order; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pizza_order
    ADD CONSTRAINT pk_pizza_order PRIMARY KEY (pizza_order_id);


--
-- Name: customer uq_customer_email; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.customer
    ADD CONSTRAINT uq_customer_email UNIQUE (email);


--
-- Name: customer uq_customer_phone; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.customer
    ADD CONSTRAINT uq_customer_phone UNIQUE (phone);


--
-- Name: ingredient uq_ingredient_name; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ingredient
    ADD CONSTRAINT uq_ingredient_name UNIQUE (name);


--
-- Name: order_item uq_order_item_pizza; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_item
    ADD CONSTRAINT uq_order_item_pizza UNIQUE (pizza_order_id, pizza_id);


--
-- Name: pizza uq_pizza_name; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pizza
    ADD CONSTRAINT uq_pizza_name UNIQUE (name);


--
-- Name: ix_order_item_pizza_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_order_item_pizza_id ON public.order_item USING btree (pizza_id);


--
-- Name: ix_order_item_pizza_order_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_order_item_pizza_order_id ON public.order_item USING btree (pizza_order_id) INCLUDE (pizza_id, quantity, unit_price);


--
-- Name: ix_pizza_ingredient_ingredient_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_pizza_ingredient_ingredient_id ON public.pizza_ingredient USING btree (ingredient_id);


--
-- Name: ix_pizza_order_active_created; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_pizza_order_active_created ON public.pizza_order USING btree (created_at DESC) WHERE (status = ANY (ARRAY['new'::text, 'confirmed'::text, 'preparing'::text, 'out_for_delivery'::text]));


--
-- Name: ix_pizza_order_customer_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_pizza_order_customer_id ON public.pizza_order USING btree (customer_id);


--
-- Name: order_item fk_order_item_order; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_item
    ADD CONSTRAINT fk_order_item_order FOREIGN KEY (pizza_order_id) REFERENCES public.pizza_order(pizza_order_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: order_item fk_order_item_pizza; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_item
    ADD CONSTRAINT fk_order_item_pizza FOREIGN KEY (pizza_id) REFERENCES public.pizza(pizza_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: pizza_ingredient fk_pizza_ingredient_ingredient; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pizza_ingredient
    ADD CONSTRAINT fk_pizza_ingredient_ingredient FOREIGN KEY (ingredient_id) REFERENCES public.ingredient(ingredient_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: pizza_ingredient fk_pizza_ingredient_pizza; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pizza_ingredient
    ADD CONSTRAINT fk_pizza_ingredient_pizza FOREIGN KEY (pizza_id) REFERENCES public.pizza(pizza_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: pizza_order fk_pizza_order_customer; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pizza_order
    ADD CONSTRAINT fk_pizza_order_customer FOREIGN KEY (customer_id) REFERENCES public.customer(customer_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- PostgreSQL database dump complete
--

\unrestrict 4BQbqunHJctOTlAQkYdomUPLeYR1fZrKu12ygs4j66jgFAbYnkS8lghMcQE9gKb

