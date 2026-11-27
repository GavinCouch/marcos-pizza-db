CREATE TABLE employee (
    employee_id INTEGER PRIMARY KEY,
    store_id    INTEGER NOT NULL REFERENCES store,
    name        TEXT NOT NULL,
    role        TEXT NOT NULL CHECK (role IN ('manager', 'cashier', 'driver')),
    hire_date   TEXT NOT NULL
);