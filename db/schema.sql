CREATE EXTENSION IF NOT EXISTS btree_gist;

CREATE TABLE customer (
  customer_id bigint GENERATED ALWAYS AS IDENTITY,
  full_name text NOT NULL,
  phone text NOT NULL,
  email text,
  address text NOT NULL,
  registered_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT pk_customer PRIMARY KEY (customer_id),
  CONSTRAINT uq_customer_phone UNIQUE (phone),
  CONSTRAINT uq_customer_email UNIQUE (email),
  CONSTRAINT ck_customer_full_name CHECK (length(full_name) BETWEEN 2 AND 120),
  CONSTRAINT ck_customer_phone CHECK (phone ~ '^\+[1-9][0-9]{7,14}$'),
  CONSTRAINT ck_customer_email CHECK (email IS NULL OR email ~ '^[^@]+@[^@]+$'),
  CONSTRAINT ck_customer_address CHECK (length(address) BETWEEN 5 AND 240)
);

CREATE TABLE pizza (
  pizza_id bigint GENERATED ALWAYS AS IDENTITY,
  name text NOT NULL,
  size_cm smallint NOT NULL,
  base_price numeric(8,2) NOT NULL,
  is_vegetarian boolean NOT NULL DEFAULT false,
  is_available boolean NOT NULL DEFAULT true,
  CONSTRAINT pk_pizza PRIMARY KEY (pizza_id),
  CONSTRAINT uq_pizza_name UNIQUE (name),
  CONSTRAINT ck_pizza_name CHECK (length(name) BETWEEN 2 AND 80),
  CONSTRAINT ck_pizza_size CHECK (size_cm IN (25, 30, 35)),
  CONSTRAINT ck_pizza_base_price CHECK (base_price >= 0)
);

CREATE TABLE pizza_order (
  pizza_order_id bigint GENERATED ALWAYS AS IDENTITY,
  customer_id bigint NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  pickup_period tstzrange NOT NULL,
  status text NOT NULL DEFAULT 'new',
  notes text,
  CONSTRAINT pk_pizza_order PRIMARY KEY (pizza_order_id),
  CONSTRAINT ck_pizza_order_status CHECK (status IN ('new','confirmed','preparing','ready','completed','cancelled')),
  CONSTRAINT ck_pizza_order_pickup_period CHECK (NOT isempty(pickup_period) AND lower_inc(pickup_period) AND NOT upper_inc(pickup_period)),
  CONSTRAINT fk_pizza_order_customer FOREIGN KEY (customer_id) REFERENCES customer(customer_id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT ex_customer_pickup_overlap EXCLUDE USING gist (customer_id WITH =, pickup_period WITH &&) WHERE (status <> 'cancelled')
);

CREATE TABLE order_item (
  order_item_id bigint GENERATED ALWAYS AS IDENTITY,
  pizza_order_id bigint NOT NULL,
  pizza_id bigint NOT NULL,
  quantity smallint NOT NULL,
  unit_price numeric(8,2) NOT NULL,
  CONSTRAINT pk_order_item PRIMARY KEY (order_item_id),
  CONSTRAINT ck_order_item_quantity CHECK (quantity BETWEEN 1 AND 20),
  CONSTRAINT ck_order_item_unit_price CHECK (unit_price >= 0),
  CONSTRAINT uq_order_item_pizza UNIQUE (pizza_order_id, pizza_id),
  CONSTRAINT fk_order_item_order FOREIGN KEY (pizza_order_id) REFERENCES pizza_order(pizza_order_id) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_order_item_pizza FOREIGN KEY (pizza_id) REFERENCES pizza(pizza_id) ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE INDEX ix_pizza_order_customer_id ON pizza_order(customer_id);
-- uq_order_item_pizza already indexes the FK prefix pizza_order_id.
CREATE INDEX ix_order_item_pizza_id ON order_item(pizza_id);
CREATE INDEX ix_pizza_order_open_created ON pizza_order(created_at DESC) WHERE status IN ('new','confirmed','preparing','ready');

-- New table: customer reviews of pizzas.
CREATE TABLE review (
  review_id bigint GENERATED ALWAYS AS IDENTITY,
  customer_id bigint NOT NULL,
  pizza_id bigint NOT NULL,
  rating smallint NOT NULL,
  comment text,
  created_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT pk_review PRIMARY KEY (review_id),
  CONSTRAINT ck_review_rating CHECK (rating BETWEEN 1 AND 5),
  CONSTRAINT fk_review_customer FOREIGN KEY (customer_id) REFERENCES customer(customer_id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_review_pizza FOREIGN KEY (pizza_id) REFERENCES pizza(pizza_id) ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE INDEX ix_review_customer_id ON review(customer_id);
CREATE INDEX ix_review_pizza_id ON review(pizza_id);
