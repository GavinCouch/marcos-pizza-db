PRAGMA foreign_keys = ON;

BEGIN;

INSERT INTO customer (customer_id, name, phone, email)
VALUES (1, 'Morgan Reed', '225-555-0101', 'morgan@example.test');

INSERT INTO store (store_id, store_name, street, city, state, postal_code, phone)
VALUES
    (1, 'College Drive', '100 Example Way', 'Baton Rouge', 'LA', '70808', '225-555-0102'),
    (2, 'Mid City', '200 Example Way', 'Baton Rouge', 'LA', '70806', '225-555-0103');

INSERT INTO menu_item (menu_item_id, name, category)
VALUES (1, 'Build Your Own Pizza', 'Pizza'), (2, 'CheezyBread', 'Sides');

INSERT INTO menu_variant (variant_id, menu_item_id, size, crust, current_price)
VALUES
    (1, 1, 'Medium', 'Original', 1299),
    (2, 1, 'Large', 'Thin', 1599),
    (3, 2, NULL, NULL, 699);

INSERT INTO topping (topping_id, name, current_add_price)
VALUES (1, 'Mushrooms', 149), (2, 'Pepperoni', 199);

INSERT INTO customer_order (order_id, customer_id, store_id, placed_at, status, fulfillment_type)
VALUES
    (1, NULL, 1, '2026-11-25 18:00:00', 'completed', 'pickup'),
    (2, 1, 2, '2026-11-25 18:10:00', 'completed', 'delivery'),
    (3, 1, 1, '2026-11-25 18:20:00', 'placed', 'pickup');

INSERT INTO order_line (order_line_id, order_id, variant_id, quantity, unit_price)
VALUES (1, 1, 1, 1, 1299), (2, 2, 2, 2, 1599), (3, 2, 3, 1, 699), (4, 3, 3, 1, 699);

INSERT INTO line_topping (order_line_id, topping_id, action, unit_price_adjustment)
VALUES (2, 1, 'add', 149), (2, 2, 'add', 199);

INSERT INTO delivery (order_id, street, city, state, postal_code, delivery_fee, delivered_at)
VALUES (2, '300 Example Way', 'Baton Rouge', 'LA', '70806', 399, '2026-11-25 18:45:00');

INSERT INTO payment (payment_id, order_id, amount, method, status, recorded_at)
VALUES
    (1, 1, 1299, 'cash', 'paid', '2026-11-25 18:15:00'),
    (2, 2, 4992, 'card', 'failed', '2026-11-25 18:11:00'),
    (3, 2, 4992, 'card', 'paid', '2026-11-25 18:12:00');

COMMIT;
