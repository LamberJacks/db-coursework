--
-- PostgreSQL database dump
--

\restrict xwDkwzVFyKxaTF98uAaG9MpWLEWZ6AJYctgIgPFi0YwzRkuVXzJcRXzgVBbnmaV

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


\unrestrict xwDkwzVFyKxaTF98uAaG9MpWLEWZ6AJYctgIgPFi0YwzRkuVXzJcRXzgVBbnmaV
\connect "m.goloshchapov"
\restrict xwDkwzVFyKxaTF98uAaG9MpWLEWZ6AJYctgIgPFi0YwzRkuVXzJcRXzgVBbnmaV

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
-- Name: pizza_order; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pizza_order (
    pizza_order_id bigint NOT NULL,
    customer_id bigint NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    pickup_period tstzrange NOT NULL,
    status text DEFAULT 'new'::text NOT NULL,
    notes text,
    CONSTRAINT ck_pizza_order_pickup_period CHECK (((NOT isempty(pickup_period)) AND lower_inc(pickup_period) AND (NOT upper_inc(pickup_period)))),
    CONSTRAINT ck_pizza_order_status CHECK ((status = ANY (ARRAY['new'::text, 'confirmed'::text, 'preparing'::text, 'ready'::text, 'completed'::text, 'cancelled'::text])))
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
-- Name: review; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.review (
    review_id bigint NOT NULL,
    customer_id bigint NOT NULL,
    pizza_id bigint NOT NULL,
    rating smallint NOT NULL,
    comment text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_review_rating CHECK (((rating >= 1) AND (rating <= 5)))
);


--
-- Name: review_review_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.review ALTER COLUMN review_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.review_review_id_seq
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
1	Alex Morgan	+79000000001	customer1@example.com	1 Main Street	2026-12-18 09:38:42.471397+00
2	Jamie Lee	+79000000002	customer2@example.com	2 Main Street	2026-12-17 09:38:42.471397+00
3	Taylor Kim	+79000000003	\N	3 Main Street	2026-12-16 09:38:42.471397+00
4	Jordan Smith	+79000000004	customer4@example.com	4 Main Street	2026-12-15 09:38:42.471397+00
5	Casey Brown	+79000000005	customer5@example.com	5 Main Street	2026-12-14 09:38:42.471397+00
6	Riley Davis	+79000000006	\N	6 Main Street	2026-12-13 09:38:42.471397+00
7	Avery Wilson	+79000000007	customer7@example.com	7 Main Street	2026-12-12 09:38:42.471397+00
8	Morgan Clark	+79000000008	customer8@example.com	8 Main Street	2026-12-11 09:38:42.471397+00
9	Quinn Lewis	+79000000009	\N	9 Main Street	2026-12-10 09:38:42.471397+00
10	Drew Hall	+79000000010	customer10@example.com	10 Main Street	2026-12-09 09:38:42.471397+00
11	Skyler Young	+79000000011	customer11@example.com	11 Main Street	2026-12-08 09:38:42.471397+00
12	Reese Allen	+79000000012	\N	12 Main Street	2026-12-07 09:38:42.471397+00
13	Cameron King	+79000000013	customer13@example.com	13 Main Street	2026-12-06 09:38:42.471397+00
14	Parker Scott	+79000000014	customer14@example.com	14 Main Street	2026-12-05 09:38:42.471397+00
15	Robin Green	+79000000015	\N	15 Main Street	2026-12-04 09:38:42.471397+00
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
15	15	15	20	0.00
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
-- Data for Name: pizza_order; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.pizza_order (pizza_order_id, customer_id, created_at, pickup_period, status, notes) FROM stdin;
1	1	2026-12-18 09:38:42.473075+00	["2026-12-19 12:38:42.473075+00","2026-12-19 13:38:42.473075+00")	completed	Customer note 1
2	1	2026-12-17 09:38:42.473075+00	["2026-12-19 15:38:42.473075+00","2026-12-19 16:38:42.473075+00")	completed	Customer note 2
3	2	2026-12-16 09:38:42.473075+00	["2026-12-19 18:38:42.473075+00","2026-12-19 19:38:42.473075+00")	completed	Customer note 3
4	2	2026-12-15 09:38:42.473075+00	["2026-12-19 21:38:42.473075+00","2026-12-19 22:38:42.473075+00")	confirmed	Customer note 4
5	3	2026-12-14 09:38:42.473075+00	["2026-12-20 00:38:42.473075+00","2026-12-20 01:38:42.473075+00")	preparing	\N
6	3	2026-12-13 09:38:42.473075+00	["2026-12-20 03:38:42.473075+00","2026-12-20 04:38:42.473075+00")	cancelled	Customer note 6
7	4	2026-12-12 09:38:42.473075+00	["2026-12-20 06:38:42.473075+00","2026-12-20 07:38:42.473075+00")	completed	Customer note 7
8	5	2026-12-11 09:38:42.473075+00	["2026-12-20 09:38:42.473075+00","2026-12-20 10:38:42.473075+00")	completed	Customer note 8
9	6	2026-12-10 09:38:42.473075+00	["2026-12-20 12:38:42.473075+00","2026-12-20 13:38:42.473075+00")	completed	Customer note 9
10	7	2026-12-09 09:38:42.473075+00	["2026-12-20 15:38:42.473075+00","2026-12-20 16:38:42.473075+00")	confirmed	\N
11	8	2026-12-08 09:38:42.473075+00	["2026-12-20 18:38:42.473075+00","2026-12-20 19:38:42.473075+00")	preparing	Customer note 11
12	9	2026-12-07 09:38:42.473075+00	["2026-12-20 21:38:42.473075+00","2026-12-20 22:38:42.473075+00")	cancelled	Customer note 12
13	10	2026-12-06 09:38:42.473075+00	["2026-12-21 00:38:42.473075+00","2026-12-21 01:38:42.473075+00")	completed	Customer note 13
14	11	2026-12-05 09:38:42.473075+00	["2026-12-21 03:38:42.473075+00","2026-12-21 04:38:42.473075+00")	completed	Customer note 14
15	12	2026-12-04 09:38:42.473075+00	["2026-12-21 06:38:42.473075+00","2026-12-21 07:38:42.473075+00")	confirmed	\N
16	13	2026-12-03 09:38:42.473075+00	["2026-12-21 09:38:42.473075+00","2026-12-21 10:38:42.473075+00")	preparing	Customer note 16
17	14	2026-12-02 09:38:42.473075+00	["2026-12-21 12:38:42.473075+00","2026-12-21 13:38:42.473075+00")	cancelled	Customer note 17
18	15	2026-12-01 09:38:42.473075+00	["2026-12-21 15:38:42.473075+00","2026-12-21 16:38:42.473075+00")	completed	Customer note 18
\.


--
-- Data for Name: review; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.review (review_id, customer_id, pizza_id, rating, comment, created_at) FROM stdin;
1	1	1	5	Classic taste and a good thin crust.	2026-12-05 09:38:42.475028+00
2	2	3	5	Great pepperoni, nicely balanced flavor.	2026-12-06 09:38:42.475028+00
3	3	4	4	Rich cheese flavor, very filling.	2026-12-07 09:38:42.475028+00
4	4	5	5	Fresh vegetables and a light taste.	2026-12-08 09:38:42.475028+00
5	5	6	4	Good combination of sweet and savory.	2026-12-09 09:38:42.475028+00
6	6	7	5	The barbecue sauce tastes excellent.	2026-12-10 09:38:42.475028+00
7	7	8	4	Lots of mushrooms and a soft base.	2026-12-11 09:38:42.475028+00
8	8	9	5	Spicy and flavorful, just as expected.	2026-12-12 09:38:42.475028+00
9	9	10	4	The pesto gives it a distinctive taste.	2026-12-13 09:38:42.475028+00
10	10	11	5	Simple, fresh, and delicious.	2026-12-14 09:38:42.475028+00
11	11	12	4	Good vegetarian option.	2026-12-15 09:38:42.475028+00
12	12	13	5	Plenty of toppings and a generous portion.	2026-12-16 09:38:42.475028+00
13	13	14	4	Nice balance of spinach and feta.	2026-12-17 09:38:42.475028+00
14	14	2	5	Large size is worth the price.	2026-12-18 09:38:42.475028+00
15	15	15	5	A good small pizza for kids.	2026-12-19 09:38:42.475028+00
\.


--
-- Name: customer_customer_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.customer_customer_id_seq', 16, true);


--
-- Name: order_item_order_item_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.order_item_order_item_id_seq', 19, true);


--
-- Name: pizza_order_pizza_order_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.pizza_order_pizza_order_id_seq', 20, true);


--
-- Name: pizza_pizza_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.pizza_pizza_id_seq', 15, true);


--
-- Name: review_review_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.review_review_id_seq', 15, true);


--
-- Name: pizza_order ex_customer_pickup_overlap; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pizza_order
    ADD CONSTRAINT ex_customer_pickup_overlap EXCLUDE USING gist (customer_id WITH =, pickup_period WITH &&) WHERE ((status <> 'cancelled'::text));


--
-- Name: customer pk_customer; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.customer
    ADD CONSTRAINT pk_customer PRIMARY KEY (customer_id);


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
-- Name: pizza_order pk_pizza_order; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pizza_order
    ADD CONSTRAINT pk_pizza_order PRIMARY KEY (pizza_order_id);


--
-- Name: review pk_review; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.review
    ADD CONSTRAINT pk_review PRIMARY KEY (review_id);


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
-- Name: ix_pizza_order_customer_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_pizza_order_customer_id ON public.pizza_order USING btree (customer_id);


--
-- Name: ix_pizza_order_open_created; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_pizza_order_open_created ON public.pizza_order USING btree (created_at DESC) WHERE (status = ANY (ARRAY['new'::text, 'confirmed'::text, 'preparing'::text, 'ready'::text]));


--
-- Name: ix_review_customer_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_review_customer_id ON public.review USING btree (customer_id);


--
-- Name: ix_review_pizza_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_review_pizza_id ON public.review USING btree (pizza_id);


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
-- Name: pizza_order fk_pizza_order_customer; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pizza_order
    ADD CONSTRAINT fk_pizza_order_customer FOREIGN KEY (customer_id) REFERENCES public.customer(customer_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: review fk_review_customer; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.review
    ADD CONSTRAINT fk_review_customer FOREIGN KEY (customer_id) REFERENCES public.customer(customer_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: review fk_review_pizza; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.review
    ADD CONSTRAINT fk_review_pizza FOREIGN KEY (pizza_id) REFERENCES public.pizza(pizza_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- PostgreSQL database dump complete
--

\unrestrict xwDkwzVFyKxaTF98uAaG9MpWLEWZ6AJYctgIgPFi0YwzRkuVXzJcRXzgVBbnmaV

