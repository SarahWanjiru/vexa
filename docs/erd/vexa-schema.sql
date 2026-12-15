-- VEXA schema for the ERD diagram. Matches docs/ERD.md.

-- Catalogue

CREATE TABLE departments (
  id uuid NOT NULL,
  slug text NOT NULL UNIQUE,
  name text NOT NULL,
  noun text NOT NULL,
  sort_order int NOT NULL,
  PRIMARY KEY (id)
);

CREATE TABLE categories (
  id uuid NOT NULL,
  department_id uuid NOT NULL,
  slug text NOT NULL,
  label text NOT NULL,
  sort_order int NOT NULL,
  PRIMARY KEY (id)
);

CREATE TABLE products (
  id uuid NOT NULL,
  department_id uuid NOT NULL,
  category_id uuid,
  slug text NOT NULL UNIQUE,
  name text NOT NULL,
  description text,
  alt_text text,
  price_kes int NOT NULL,
  duration_min int,
  stand_height numeric,
  swatch_hex text,
  active boolean NOT NULL,
  sort_order int NOT NULL,
  created_at timestamptz NOT NULL,
  updated_at timestamptz NOT NULL,
  PRIMARY KEY (id)
);

CREATE TABLE options (
  id uuid NOT NULL,
  product_id uuid NOT NULL,
  label text NOT NULL,
  recolours boolean NOT NULL,
  sort_order int NOT NULL,
  PRIMARY KEY (id)
);

CREATE TABLE option_values (
  id uuid NOT NULL,
  option_id uuid NOT NULL,
  label text NOT NULL,
  colour_hex text,
  is_default boolean NOT NULL,
  sort_order int NOT NULL,
  PRIMARY KEY (id)
);

CREATE TABLE variants (
  id uuid NOT NULL,
  product_id uuid NOT NULL,
  sku text NOT NULL UNIQUE,
  price_kes int,
  stock_qty int,
  active boolean NOT NULL,
  PRIMARY KEY (id)
);

CREATE TABLE variant_option_values (
  variant_id uuid NOT NULL,
  option_value_id uuid NOT NULL,
  PRIMARY KEY (variant_id, option_value_id)
);

CREATE TABLE product_images (
  id uuid NOT NULL,
  product_id uuid NOT NULL,
  option_value_id uuid,
  role text NOT NULL,
  storage_key text NOT NULL,
  width int NOT NULL,
  height int NOT NULL,
  sort_order int NOT NULL,
  PRIMARY KEY (id)
);

CREATE TABLE size_guides (
  id uuid NOT NULL,
  department_id uuid NOT NULL UNIQUE,
  columns text[] NOT NULL,
  note text,
  PRIMARY KEY (id)
);

CREATE TABLE size_guide_rows (
  id uuid NOT NULL,
  size_guide_id uuid NOT NULL,
  size text NOT NULL,
  measurements numeric[] NOT NULL,
  sort_order int NOT NULL,
  PRIMARY KEY (id)
);

-- Shop settings

CREATE TABLE opening_hours (
  id uuid NOT NULL,
  scope text NOT NULL,
  weekday int NOT NULL,
  opens_at time,
  closes_at time,
  closed boolean NOT NULL,
  PRIMARY KEY (id)
);

CREATE TABLE closed_dates (
  id uuid NOT NULL,
  day date NOT NULL,
  scope text NOT NULL,
  reason text,
  PRIMARY KEY (id)
);

CREATE TABLE delivery_zones (
  id uuid NOT NULL,
  name text NOT NULL,
  price_kes int NOT NULL,
  eta_text text NOT NULL,
  free_over_kes int,
  active boolean NOT NULL,
  sort_order int NOT NULL,
  PRIMARY KEY (id)
);

CREATE TABLE settings (
  key text NOT NULL,
  value jsonb NOT NULL,
  updated_at timestamptz NOT NULL,
  PRIMARY KEY (key)
);

-- People, orders and bookings

CREATE TABLE users (
  id uuid NOT NULL,
  role text NOT NULL,
  name text NOT NULL,
  email text UNIQUE,
  phone text UNIQUE,
  password_hash text,
  google_id text UNIQUE,
  preferences jsonb,
  created_at timestamptz NOT NULL,
  updated_at timestamptz NOT NULL,
  PRIMARY KEY (id)
);

CREATE TABLE sessions (
  id text NOT NULL,
  user_id uuid NOT NULL,
  data jsonb NOT NULL,
  expires_at timestamptz NOT NULL,
  PRIMARY KEY (id)
);

CREATE TABLE carts (
  id uuid NOT NULL,
  user_id uuid NOT NULL UNIQUE,
  updated_at timestamptz NOT NULL,
  PRIMARY KEY (id)
);

CREATE TABLE cart_items (
  id uuid NOT NULL,
  cart_id uuid NOT NULL,
  variant_id uuid NOT NULL,
  qty int NOT NULL,
  PRIMARY KEY (id)
);

CREATE TABLE orders (
  id uuid NOT NULL,
  number text NOT NULL UNIQUE,
  user_id uuid,
  customer_name text NOT NULL,
  phone text NOT NULL,
  delivery_zone_id uuid NOT NULL,
  delivery_address text,
  subtotal_kes int NOT NULL,
  delivery_kes int NOT NULL,
  total_kes int NOT NULL,
  status text NOT NULL,
  payment_method text NOT NULL,
  notes text,
  created_at timestamptz NOT NULL,
  updated_at timestamptz NOT NULL,
  PRIMARY KEY (id)
);

CREATE TABLE order_items (
  id uuid NOT NULL,
  order_id uuid NOT NULL,
  variant_id uuid,
  product_name text NOT NULL,
  option_text text,
  unit_price_kes int NOT NULL,
  qty int NOT NULL,
  line_total_kes int NOT NULL,
  PRIMARY KEY (id)
);

CREATE TABLE bookings (
  id uuid NOT NULL,
  number text NOT NULL UNIQUE,
  product_id uuid NOT NULL,
  shape_value_id uuid,
  user_id uuid,
  customer_name text NOT NULL,
  phone text NOT NULL,
  design_name text NOT NULL,
  price_kes int NOT NULL,
  starts_at timestamptz NOT NULL,
  ends_at timestamptz NOT NULL,
  status text NOT NULL,
  deposit_kes int NOT NULL,
  deposit_paid boolean NOT NULL,
  notes text,
  created_at timestamptz NOT NULL,
  updated_at timestamptz NOT NULL,
  PRIMARY KEY (id)
);

CREATE TABLE payments (
  id uuid NOT NULL,
  order_id uuid,
  booking_id uuid,
  provider text NOT NULL,
  phone text NOT NULL,
  amount_kes int NOT NULL,
  status text NOT NULL,
  checkout_request_id text UNIQUE,
  mpesa_receipt text UNIQUE,
  raw_callback jsonb,
  created_at timestamptz NOT NULL,
  PRIMARY KEY (id)
);

CREATE TABLE notifications (
  id uuid NOT NULL,
  order_id uuid,
  booking_id uuid,
  channel text NOT NULL,
  recipient text NOT NULL,
  template text NOT NULL,
  status text NOT NULL,
  error text,
  sent_at timestamptz,
  created_at timestamptz NOT NULL,
  PRIMARY KEY (id)
);

-- Relationships

ALTER TABLE categories ADD CONSTRAINT fk_categories_department FOREIGN KEY (department_id) REFERENCES departments (id);
ALTER TABLE products ADD CONSTRAINT fk_products_department FOREIGN KEY (department_id) REFERENCES departments (id);
ALTER TABLE products ADD CONSTRAINT fk_products_category FOREIGN KEY (category_id) REFERENCES categories (id);
ALTER TABLE options ADD CONSTRAINT fk_options_product FOREIGN KEY (product_id) REFERENCES products (id);
ALTER TABLE option_values ADD CONSTRAINT fk_option_values_option FOREIGN KEY (option_id) REFERENCES options (id);
ALTER TABLE variants ADD CONSTRAINT fk_variants_product FOREIGN KEY (product_id) REFERENCES products (id);
ALTER TABLE variant_option_values ADD CONSTRAINT fk_vov_variant FOREIGN KEY (variant_id) REFERENCES variants (id);
ALTER TABLE variant_option_values ADD CONSTRAINT fk_vov_option_value FOREIGN KEY (option_value_id) REFERENCES option_values (id);
ALTER TABLE product_images ADD CONSTRAINT fk_product_images_product FOREIGN KEY (product_id) REFERENCES products (id);
ALTER TABLE product_images ADD CONSTRAINT fk_product_images_option_value FOREIGN KEY (option_value_id) REFERENCES option_values (id);
ALTER TABLE size_guides ADD CONSTRAINT fk_size_guides_department FOREIGN KEY (department_id) REFERENCES departments (id);
ALTER TABLE size_guide_rows ADD CONSTRAINT fk_size_guide_rows_guide FOREIGN KEY (size_guide_id) REFERENCES size_guides (id);
ALTER TABLE sessions ADD CONSTRAINT fk_sessions_user FOREIGN KEY (user_id) REFERENCES users (id);
ALTER TABLE carts ADD CONSTRAINT fk_carts_user FOREIGN KEY (user_id) REFERENCES users (id);
ALTER TABLE cart_items ADD CONSTRAINT fk_cart_items_cart FOREIGN KEY (cart_id) REFERENCES carts (id);
ALTER TABLE cart_items ADD CONSTRAINT fk_cart_items_variant FOREIGN KEY (variant_id) REFERENCES variants (id);
ALTER TABLE orders ADD CONSTRAINT fk_orders_user FOREIGN KEY (user_id) REFERENCES users (id);
ALTER TABLE orders ADD CONSTRAINT fk_orders_delivery_zone FOREIGN KEY (delivery_zone_id) REFERENCES delivery_zones (id);
ALTER TABLE order_items ADD CONSTRAINT fk_order_items_order FOREIGN KEY (order_id) REFERENCES orders (id);
ALTER TABLE order_items ADD CONSTRAINT fk_order_items_variant FOREIGN KEY (variant_id) REFERENCES variants (id);
ALTER TABLE bookings ADD CONSTRAINT fk_bookings_product FOREIGN KEY (product_id) REFERENCES products (id);
ALTER TABLE bookings ADD CONSTRAINT fk_bookings_shape FOREIGN KEY (shape_value_id) REFERENCES option_values (id);
ALTER TABLE bookings ADD CONSTRAINT fk_bookings_user FOREIGN KEY (user_id) REFERENCES users (id);
ALTER TABLE payments ADD CONSTRAINT fk_payments_order FOREIGN KEY (order_id) REFERENCES orders (id);
ALTER TABLE payments ADD CONSTRAINT fk_payments_booking FOREIGN KEY (booking_id) REFERENCES bookings (id);
ALTER TABLE notifications ADD CONSTRAINT fk_notifications_order FOREIGN KEY (order_id) REFERENCES orders (id);
ALTER TABLE notifications ADD CONSTRAINT fk_notifications_booking FOREIGN KEY (booking_id) REFERENCES bookings (id);
