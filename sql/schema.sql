PRAGMA foreign_keys = ON;

BEGIN;

CREATE TABLE customer (
    customer_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    phone TEXT,
    email TEXT
);

CREATE TABLE store (
    store_id INTEGER PRIMARY KEY,
    store_name TEXT NOT NULL,
    street TEXT NOT NULL,
    city TEXT NOT NULL,
    state TEXT NOT NULL,
    postal_code TEXT NOT NULL,
    phone TEXT NOT NULL
);

-- Store money in integer cents.
CREATE TABLE menu_item (
    menu_item_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    category TEXT NOT NULL,
    is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1))
);

CREATE TABLE menu_variant (
    variant_id INTEGER PRIMARY KEY,
    menu_item_id INTEGER NOT NULL REFERENCES menu_item,
    size TEXT,
    crust TEXT,
    current_price INTEGER NOT NULL CHECK (current_price >= 0)
);

CREATE TABLE topping (
    topping_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL UNIQUE,
    current_add_price INTEGER NOT NULL CHECK (current_add_price >= 0)
);

CREATE TABLE customer_order (
    order_id INTEGER PRIMARY KEY,
    customer_id INTEGER REFERENCES customer,
    store_id INTEGER NOT NULL REFERENCES store,
    placed_at TEXT NOT NULL,
    status TEXT NOT NULL CHECK (status IN ('placed', 'completed', 'cancelled')),
    fulfillment_type TEXT NOT NULL CHECK (fulfillment_type IN ('pickup', 'delivery'))
);

CREATE TABLE delivery (
    order_id INTEGER PRIMARY KEY REFERENCES customer_order,
    street TEXT NOT NULL,
    city TEXT NOT NULL,
    state TEXT NOT NULL,
    postal_code TEXT NOT NULL,
    delivery_fee INTEGER NOT NULL CHECK (delivery_fee >= 0),
    delivered_at TEXT
);

CREATE TABLE order_line (
    order_line_id INTEGER PRIMARY KEY,
    order_id INTEGER NOT NULL REFERENCES customer_order,
    variant_id INTEGER NOT NULL REFERENCES menu_variant,
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    unit_price INTEGER NOT NULL CHECK (unit_price >= 0)
);

CREATE TABLE line_topping (
    order_line_id INTEGER NOT NULL REFERENCES order_line,
    topping_id INTEGER NOT NULL REFERENCES topping,
    action TEXT NOT NULL CHECK (action IN ('add', 'remove')),
    unit_price_adjustment INTEGER NOT NULL,
    PRIMARY KEY (order_line_id, topping_id)
);

CREATE TABLE payment (
    payment_id INTEGER PRIMARY KEY,
    order_id INTEGER NOT NULL REFERENCES customer_order,
    amount INTEGER NOT NULL CHECK (amount > 0),
    method TEXT NOT NULL,
    status TEXT NOT NULL CHECK (status IN ('pending', 'paid', 'failed')),
    recorded_at TEXT NOT NULL
);

COMMIT;
