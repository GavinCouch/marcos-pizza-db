-- =====================================================================
-- Marco's Pizza Database - Test Queries
-- Run this after loading schema.sql, employee_table.sql, 
-- inventory+supplier.sql, roles+rules.sql, and seed.sql
-- =====================================================================

-- ---------------------------------------------------------------------
-- QUERY 1: Top 5 best-selling menu items by quantity
-- Business Use: Owner wants to know which items to feature on the menu.
-- ---------------------------------------------------------------------
SELECT 
    mi.name AS menu_item,
    SUM(ol.quantity) AS total_units_sold
FROM order_line ol
JOIN menu_variant mv ON mv.variant_id = ol.variant_id
JOIN menu_item mi ON mi.menu_item_id = mv.menu_item_id
JOIN customer_order co ON co.order_id = ol.order_id
WHERE co.status = 'completed'
GROUP BY mi.menu_item_id, mi.name
ORDER BY total_units_sold DESC
LIMIT 5;

-- ---------------------------------------------------------------------
-- QUERY 2: Total revenue and order count by month and fulfillment type
-- Business Use: Financial reporting. 
-- NOTE: Uses your Gavin's CTE logic to calculate totals dynamically.
-- (Result is in integer cents)
-- ---------------------------------------------------------------------
WITH topping_totals AS (
    SELECT order_line_id, SUM(unit_price_adjustment) AS adjustment
    FROM line_topping
    GROUP BY order_line_id
),
line_totals AS (
    SELECT line.order_id,
           SUM(line.quantity * (line.unit_price + COALESCE(topping.adjustment, 0))) AS subtotal
    FROM order_line AS line
    LEFT JOIN topping_totals AS topping USING (order_line_id)
    GROUP BY line.order_id
)
SELECT 
    strftime('%Y-%m', orders.placed_at) AS order_month,
    orders.fulfillment_type,
    COUNT(orders.order_id) AS total_orders,
    SUM(lines.subtotal + COALESCE(delivery.delivery_fee, 0)) AS total_revenue_cents
FROM customer_order AS orders
JOIN line_totals AS lines USING (order_id)
LEFT JOIN delivery USING (order_id)
WHERE orders.status = 'completed'
GROUP BY order_month, orders.fulfillment_type
ORDER BY order_month DESC, orders.fulfillment_type;

-- ---------------------------------------------------------------------
-- QUERY 3: Top 5 toppings by how often they are added
-- Business Use: Inventory planning (buy more of what customers love).
-- ---------------------------------------------------------------------
SELECT 
    t.name AS topping_name,
    COUNT(*) AS times_added,
    SUM(lt.unit_price_adjustment) AS total_topping_revenue_cents
FROM line_topping lt
JOIN topping t ON t.topping_id = lt.topping_id
WHERE lt.action = 'add'
GROUP BY t.topping_id, t.name
ORDER BY times_added DESC
LIMIT 5;

-- ---------------------------------------------------------------------
-- QUERY 4: Driver delivery performance
-- Business Use: Manager wants to see how many deliveries each driver 
-- completed and the average order value they delivered.
-- NOTE: Subquery is used to pull the total for each order.
-- ---------------------------------------------------------------------
WITH order_totals AS (
    SELECT 
        ol.order_id, 
        SUM(ol.quantity * (ol.unit_price + COALESCE(
            (SELECT SUM(unit_price_adjustment) FROM line_topping WHERE order_line_id = ol.order_line_id), 0
        ))) + COALESCE(d.delivery_fee, 0) AS total_cents
    FROM order_line ol
    LEFT JOIN delivery d ON d.order_id = ol.order_id
    GROUP BY ol.order_id
)
SELECT 
    e.name AS driver_name,
    COUNT(d.order_id) AS completed_deliveries,
    CAST(AVG(ot.total_cents) AS INTEGER) AS avg_order_value_cents
FROM delivery d
JOIN employee e ON e.employee_id = d.driver_id
JOIN order_totals ot ON ot.order_id = d.order_id
JOIN customer_order co ON co.order_id = d.order_id
WHERE co.status = 'completed' AND d.delivered_at IS NOT NULL
GROUP BY e.employee_id, e.name
ORDER BY completed_deliveries DESC;

-- ---------------------------------------------------------------------
--QUERY 5: Ingredients below reorder level with supplier info
-- Business Use: Manager dashboard alert to place a restock order.
-- ---------------------------------------------------------------------
SELECT 
    s.store_name,
    i.name AS ingredient_name,
    inv.quantity_on_hand,
    i.reorder_level,
    sup.supplier_name,
    sup.phone AS supplier_phone
FROM inventory inv
JOIN ingredient i ON i.ingredient_id = inv.ingredient_id
JOIN store s ON s.store_id = inv.store_id
LEFT JOIN supplier sup ON sup.supplier_id = i.preferred_supplier_id
WHERE inv.quantity_on_hand < i.reorder_level
ORDER BY inv.quantity_on_hand ASC;