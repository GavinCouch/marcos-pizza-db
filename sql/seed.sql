PRAGMA foreign_keys = ON;

BEGIN;

INSERT INTO customer (customer_id, name, phone, email)
VALUES (1, 'Morgan Reed', '225-555-0101', 'morgan@example.test');

INSERT INTO store (store_id, store_name, street, city, state, postal_code, phone)
VALUES
    (1, 'College Drive', '100 Example Way', 'Baton Rouge', 'LA', '70808', '225-555-0102'),
    (2, 'Mid City', '200 Example Way', 'Baton Rouge', 'LA', '70806', '225-555-0103');

INSERT INTO employee (employee_id, store_id, name, role, hire_date)
VALUES
    (1, 1, 'Alex Cashier',  'cashier', '2024-01-15'),
    (2, 1, 'Dana Manager',  'manager', '2022-03-01'),
    (3, 1, 'Sam Driver',    'driver',  '2023-06-10'),
    (4, 2, 'Riley Cashier', 'cashier', '2025-02-20'),
    (5, 2, 'Kai Driver',    'driver',  '2024-08-05');

INSERT INTO menu_item (menu_item_id, name, category)
VALUES (1, 'Build Your Own Pizza', 'Pizza'), (2, 'CheezyBread', 'Sides');

INSERT INTO menu_variant (variant_id, menu_item_id, size, crust, current_price)
VALUES
    (1, 1, 'Medium', 'Original', 1299),
    (2, 1, 'Large', 'Thin', 1599),
    (3, 2, NULL, NULL, 699);

INSERT INTO topping (topping_id, name, current_add_price)
VALUES (1, 'Mushrooms', 149), (2, 'Pepperoni', 199);

-- Fixed: Removed the CREATE TABLE syntax that was pasted here
INSERT INTO customer_order (order_id, customer_id, store_id, cashier_id, placed_at, status, fulfillment_type)
VALUES
    (1, NULL, 1, 1, '2026-11-25 18:00:00', 'completed', 'pickup'),
    (2, 1,    2, 4, '2026-11-25 18:10:00', 'completed', 'delivery'),
    (3, 1,    1, 1, '2026-11-25 18:20:00', 'placed',    'pickup');

INSERT INTO order_line (order_line_id, order_id, variant_id, quantity, unit_price)
VALUES (1, 1, 1, 1, 1299), (2, 2, 2, 2, 1599), (3, 2, 3, 1, 699), (4, 3, 3, 1, 699);

INSERT INTO line_topping (order_line_id, topping_id, action, unit_price_adjustment)
VALUES (2, 1, 'add', 149), (2, 2, 'add', 199);

-- Fixed: Removed the CREATE TABLE syntax that was pasted here
INSERT INTO delivery (order_id, driver_id, street, city, state, postal_code, delivery_fee, delivered_at)
VALUES (2, 5, '300 Example Way', 'Baton Rouge', 'LA', '70806', 399, '2026-11-25 18:45:00');

INSERT INTO supplier (supplier_id, supplier_name, phone, email)
VALUES (1, 'Baton Rouge Foodservice', '225-555-0200', 'orders@brfs.test');

INSERT INTO ingredient (ingredient_id, name, unit, reorder_level, preferred_supplier_id)
VALUES
    (1, 'Pizza Dough', 'each',  100, 1),
    (2, 'Mozzarella',  'lb',     40, 1),
    (3, 'Pepperoni',   'lb',     20, 1),
    (4, 'Mushrooms',   'lb',     15, 1),
    (5, 'Pizza Sauce', 'gal',    10, 1),
    (6, 'Flour',       'lb',     50, 1);

INSERT INTO inventory (store_id, ingredient_id, quantity_on_hand, updated_at)
VALUES
    (1, 1, 250, '2026-11-25 08:00:00'),
    (1, 2,  35, '2026-11-25 08:00:00'),   
    (1, 3,  18, '2026-11-25 08:00:00'),   
    (1, 4,  60, '2026-11-25 08:00:00'),
    (1, 5,  12, '2026-11-25 08:00:00'),
    (2, 1, 140, '2026-11-25 08:00:00'),
    (2, 2,  55, '2026-11-25 08:00:00');

INSERT INTO purchase_order (purchase_order_id, supplier_id, store_id, manager_id, status, ordered_at)
VALUES (1, 1, 1, 2, 'ordered', '2026-11-24 09:00:00');

INSERT INTO purchase_order_line (purchase_order_line_id, purchase_order_id, ingredient_id, quantity, unit_cost)
VALUES
    (1, 1, 2, 100, 325),
    (2, 1, 3,  60, 450);

INSERT INTO payment (payment_id, order_id, amount, method, status, recorded_at)
VALUES
    (1, 1, 1299, 'cash', 'paid', '2026-11-25 18:15:00'),
    (2, 2, 4992, 'card', 'failed', '2026-11-25 18:11:00'),
    (3, 2, 4992, 'card', 'paid', '2026-11-25 18:12:00');

COMMIT;