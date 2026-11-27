PRAGMA foreign_keys = ON;
BEGIN;

-- independent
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

CREATE TABLE supplier (
    supplier_id INTEGER PRIMARY KEY,
    supplier_name TEXT NOT NULL UNIQUE,
    phone TEXT,
    email TEXT
);

CREATE TABLE employee (
    employee_id INTEGER PRIMARY KEY,
    store_id INTEGER NOT NULL REFERENCES store,
    name TEXT NOT NULL,
    role TEXT NOT NULL CHECK (role IN ('manager','cashier','driver')),
    hire_date TEXT NOT NULL
);

CREATE TABLE ingredient (
    ingredient_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL UNIQUE,
    unit TEXT NOT NULL,
    reorder_level INTEGER NOT NULL DEFAULT 0 CHECK (reorder_level >= 0),
    preferred_supplier_id INTEGER REFERENCES supplier
);

CREATE TABLE menu_item (
    menu_item_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    category TEXT NOT NULL,
    is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0,1))
);

CREATE TABLE topping (
    topping_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL UNIQUE,
    current_add_price INTEGER NOT NULL CHECK (current_add_price >= 0)
);

CREATE TABLE menu_variant (
    variant_id INTEGER PRIMARY KEY,
    menu_item_id INTEGER NOT NULL REFERENCES menu_item,
    size TEXT,
    crust TEXT,
    current_price INTEGER NOT NULL CHECK (current_price >= 0)
);

-- order flow
CREATE TABLE customer_order (
    order_id INTEGER PRIMARY KEY,
    customer_id INTEGER REFERENCES customer,           -- NULL = guest
    store_id INTEGER NOT NULL REFERENCES store,
    cashier_id INTEGER NOT NULL REFERENCES employee,   -- ADDED
    placed_at TEXT NOT NULL,
    status TEXT NOT NULL CHECK (status IN ('placed','completed','cancelled')),
    fulfillment_type TEXT NOT NULL CHECK (fulfillment_type IN ('pickup','delivery'))
);

CREATE TABLE delivery (
    order_id INTEGER PRIMARY KEY REFERENCES customer_order,
    driver_id INTEGER NOT NULL REFERENCES employee,    -- ADDED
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
    action TEXT NOT NULL CHECK (action IN ('add','remove')),
    unit_price_adjustment INTEGER NOT NULL,
    PRIMARY KEY (order_line_id, topping_id)
);

CREATE TABLE payment (
    payment_id INTEGER PRIMARY KEY,
    order_id INTEGER NOT NULL REFERENCES customer_order,
    amount INTEGER NOT NULL CHECK (amount > 0),
    method TEXT NOT NULL,
    status TEXT NOT NULL CHECK (status IN ('pending','paid','failed')),
    recorded_at TEXT NOT NULL
);

-- supply chain
CREATE TABLE inventory (
    store_id INTEGER NOT NULL REFERENCES store,
    ingredient_id INTEGER NOT NULL REFERENCES ingredient,
    quantity_on_hand INTEGER NOT NULL DEFAULT 0 CHECK (quantity_on_hand >= 0),
    updated_at TEXT NOT NULL,
    PRIMARY KEY (store_id, ingredient_id)
);

CREATE TABLE purchase_order (
    purchase_order_id INTEGER PRIMARY KEY,
    supplier_id INTEGER NOT NULL REFERENCES supplier,
    store_id INTEGER NOT NULL REFERENCES store,
    manager_id INTEGER NOT NULL REFERENCES employee,
    status TEXT NOT NULL CHECK (status IN ('ordered','received','cancelled')),
    ordered_at TEXT NOT NULL,
    received_at TEXT
);

CREATE TABLE purchase_order_line (
    purchase_order_line_id INTEGER PRIMARY KEY,
    purchase_order_id INTEGER NOT NULL REFERENCES purchase_order,
    ingredient_id INTEGER NOT NULL REFERENCES ingredient,
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    unit_cost INTEGER NOT NULL CHECK (unit_cost >= 0)
);

-- indexes for the 5 test queries
CREATE INDEX idx_order_placed_at ON customer_order(placed_at);
CREATE INDEX idx_order_status ON customer_order(status);
CREATE INDEX idx_orderline_order ON order_line(order_id);
CREATE INDEX idx_linetopping_topping ON line_topping(topping_id);
CREATE INDEX idx_delivery_driver ON delivery(driver_id);
CREATE INDEX idx_payment_order ON payment(order_id);
CREATE INDEX idx_inventory_ingredient ON inventory(ingredient_id);

-- role triggers
CREATE TRIGGER trg_delivery_driver_role
BEFORE INSERT ON delivery FOR EACH ROW
BEGIN
    SELECT CASE WHEN (SELECT role FROM employee WHERE employee_id=NEW.driver_id) <> 'driver'
        THEN RAISE(ABORT,'delivery.driver_id must be role=driver') END;
END;

CREATE TRIGGER trg_order_cashier_role
BEFORE INSERT ON customer_order FOR EACH ROW
BEGIN
    SELECT CASE WHEN (SELECT role FROM employee WHERE employee_id=NEW.cashier_id)
                     NOT IN ('cashier','manager')
        THEN RAISE(ABORT,'customer_order.cashier_id must be cashier or manager') END;
END;

COMMIT;