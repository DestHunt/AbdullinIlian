CREATE TABLE roles (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL UNIQUE
) STRICT;

CREATE TABLE users (
    id INTEGER PRIMARY KEY,
    role_id INTEGER NOT NULL REFERENCES roles(id),
    last_name TEXT NOT NULL,
    first_name TEXT NOT NULL,
    patronymic TEXT NOT NULL,
    login TEXT NOT NULL UNIQUE CHECK (length(trim(login)) > 0)
) STRICT;

CREATE TABLE categories (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL UNIQUE
) STRICT;

CREATE TABLE subcategories (
    id INTEGER PRIMARY KEY,
    category_id INTEGER NOT NULL REFERENCES categories(id),
    name TEXT NOT NULL,
    UNIQUE (category_id, name)
) STRICT;

CREATE TABLE suppliers (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL UNIQUE
) STRICT;

CREATE TABLE products (
    id INTEGER PRIMARY KEY,
    subcategory_id INTEGER NOT NULL REFERENCES subcategories(id),
    supplier_id INTEGER NOT NULL REFERENCES suppliers(id),
    sku TEXT NOT NULL UNIQUE,
    name TEXT NOT NULL,
    image_file TEXT,
    description TEXT NOT NULL,
    price_kopecks INTEGER NOT NULL CHECK (price_kopecks >= 0)
) STRICT;

CREATE TABLE materials (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL UNIQUE
) STRICT;

CREATE TABLE product_materials (
    product_id INTEGER NOT NULL REFERENCES products(id),
    material_id INTEGER NOT NULL REFERENCES materials(id),
    PRIMARY KEY (product_id, material_id)
) STRICT;

CREATE TABLE variants (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL UNIQUE
) STRICT;

CREATE TABLE stock_items (
    id INTEGER PRIMARY KEY,
    product_id INTEGER NOT NULL REFERENCES products(id),
    variant_id INTEGER NOT NULL REFERENCES variants(id),
    quantity INTEGER NOT NULL CHECK (quantity >= 0),
    UNIQUE (product_id, variant_id)
) STRICT;

CREATE TABLE orders (
    id INTEGER PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES users(id),
    order_number INTEGER NOT NULL UNIQUE,
    order_date TEXT NOT NULL CHECK (date(order_date, '+0 days') IS order_date)
) STRICT;

CREATE TABLE order_items (
    id INTEGER PRIMARY KEY,
    order_id INTEGER NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    stock_item_id INTEGER NOT NULL REFERENCES stock_items(id),
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    unit_price_kopecks INTEGER NOT NULL CHECK (unit_price_kopecks >= 0)
) STRICT;

CREATE INDEX orders_date_idx ON orders(order_date);
CREATE INDEX order_items_order_idx ON order_items(order_id);
CREATE INDEX order_items_stock_idx ON order_items(stock_item_id);
