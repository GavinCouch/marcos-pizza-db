CREATE TRIGGER trg_delivery_driver_role
BEFORE INSERT ON delivery
FOR EACH ROW
BEGIN
    SELECT CASE WHEN (SELECT role FROM employee WHERE employee_id = NEW.driver_id) <> 'driver'
        THEN RAISE(ABORT, 'delivery.driver_id must be role=driver') END;
END;

CREATE TRIGGER trg_order_cashier_role
BEFORE INSERT ON customer_order
FOR EACH ROW
BEGIN
    SELECT CASE WHEN (SELECT role FROM employee WHERE employee_id = NEW.cashier_id)
                     NOT IN ('cashier','manager')
        THEN RAISE(ABORT, 'customer_order.cashier_id must be cashier or manager') END;
END;