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
),
paid_totals AS (
    SELECT order_id, SUM(amount) AS paid
    FROM payment
    WHERE status = 'paid'
    GROUP BY order_id
)
SELECT orders.order_id,
       orders.fulfillment_type,
       lines.subtotal + COALESCE(delivery.delivery_fee, 0) AS total_cents,
       COALESCE(payments.paid, 0) AS paid_cents
FROM customer_order AS orders
JOIN line_totals AS lines USING (order_id)
LEFT JOIN delivery USING (order_id)
LEFT JOIN paid_totals AS payments USING (order_id)
ORDER BY orders.order_id;
