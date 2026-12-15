\connect "m.goloshchapov"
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

CREATE TABLE ingredient (
  ingredient_id bigint GENERATED ALWAYS AS IDENTITY,
  name text NOT NULL,
  unit text NOT NULL,
  stock_quantity numeric(10,2) NOT NULL DEFAULT 0,
  reorder_level numeric(10,2) NOT NULL DEFAULT 0,
  CONSTRAINT pk_ingredient PRIMARY KEY (ingredient_id),
  CONSTRAINT uq_ingredient_name UNIQUE (name),
  CONSTRAINT ck_ingredient_name CHECK (length(name) BETWEEN 2 AND 60),
  CONSTRAINT ck_ingredient_unit CHECK (unit IN ('g','ml','piece')),
  CONSTRAINT ck_ingredient_stock CHECK (stock_quantity >= 0),
  CONSTRAINT ck_ingredient_reorder_level CHECK (reorder_level >= 0)
);

CREATE TABLE pizza_ingredient (
  pizza_id bigint NOT NULL,
  ingredient_id bigint NOT NULL,
  quantity numeric(8,2) NOT NULL CHECK (quantity > 0),
  CONSTRAINT pk_pizza_ingredient PRIMARY KEY (pizza_id, ingredient_id),
  CONSTRAINT fk_pizza_ingredient_pizza FOREIGN KEY (pizza_id) REFERENCES pizza(pizza_id) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_pizza_ingredient_ingredient FOREIGN KEY (ingredient_id) REFERENCES ingredient(ingredient_id) ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE pizza_order (
  pizza_order_id bigint GENERATED ALWAYS AS IDENTITY,
  customer_id bigint NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  delivery_period tstzrange NOT NULL,
  status text NOT NULL DEFAULT 'new',
  delivery_fee numeric(8,2) NOT NULL DEFAULT 0,
  notes text,
  CONSTRAINT pk_pizza_order PRIMARY KEY (pizza_order_id),
  CONSTRAINT ck_pizza_order_status CHECK (status IN ('new','confirmed','preparing','out_for_delivery','delivered','cancelled')),
  CONSTRAINT ck_pizza_order_delivery_fee CHECK (delivery_fee >= 0),
  CONSTRAINT ck_pizza_order_delivery_period CHECK (NOT isempty(delivery_period) AND lower_inc(delivery_period) AND NOT upper_inc(delivery_period)),
  CONSTRAINT fk_pizza_order_customer FOREIGN KEY (customer_id) REFERENCES customer(customer_id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT ex_customer_delivery_overlap EXCLUDE USING gist (customer_id WITH =, delivery_period WITH &&) WHERE (status <> 'cancelled')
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
CREATE INDEX ix_order_item_pizza_order_id ON order_item(pizza_order_id) INCLUDE (pizza_id, quantity, unit_price);
CREATE INDEX ix_order_item_pizza_id ON order_item(pizza_id);
CREATE INDEX ix_pizza_ingredient_ingredient_id ON pizza_ingredient(ingredient_id);
CREATE INDEX ix_pizza_order_active_created ON pizza_order(created_at DESC) WHERE status IN ('new','confirmed','preparing','out_for_delivery');
