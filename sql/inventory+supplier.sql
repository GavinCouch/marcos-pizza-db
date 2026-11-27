CREATE TABLE supplier (
    supplier_id INTEGER PRIMARY KEY,
    supplier_name TEXT NOT NULL UNIQUE,
    phone       TEXT,
    email       TEXT
);
CREATE TABLE ingredient (
    ingredient_id INTEGER PRIMARY KEY,
    name          TEXT NOT NULL UNIQUE,
    unit          TEXT NOT NULL,
    reorder_level INTEGER NOT NULL DEFAULT 0 CHECK (reorder_level >= 0),
    preferred_supplier_id INTEGER REFERENCES supplier
);

CREATE TABLE inventory (
    store_id        INTEGER NOT NULL REFERENCES store,
    ingredient_id   INTEGER NOT NULL REFERENCES ingredient,
    quantity_on_hand INTEGER NOT NULL DEFAULT 0 CHECK (quantity_on_hand >= 0),
    updated_at      TEXT NOT NULL,
    PRIMARY KEY (store_id, ingredient_id)
);

CREATE TABLE purchase_order (
    purchase_order_id INTEGER PRIMARY KEY,
    supplier_id INTEGER NOT NULL REFERENCES supplier,
    store_id    INTEGER NOT NULL REFERENCES store,
    manager_id  INTEGER NOT NULL REFERENCES employee,
    status      TEXT NOT NULL CHECK (status IN ('ordered','received','cancelled')),
    ordered_at  TEXT NOT NULL,
    received_at TEXT
);

CREATE TABLE purchase_order_line (
    purchase_order_line_id INTEGER PRIMARY KEY,
    purchase_order_id INTEGER NOT NULL REFERENCES purchase_order,
    ingredient_id     INTEGER NOT NULL REFERENCES ingredient,
    quantity          INTEGER NOT NULL CHECK (quantity > 0),
    unit_cost         INTEGER NOT NULL CHECK (unit_cost >= 0)
);