import sqlite3
import datetime

# Connect to the database
DB_NAME = "marcos.db"

def get_connection():
    conn = sqlite3.connect(DB_NAME)
    conn.execute("PRAGMA foreign_keys = ON;") # Enforce constraints
    return conn

# =====================================================================
# UI 1: Cashier - Create a New Order
# =====================================================================
def cashier_create_order():
    print("\n--- [UI 1] Create New Order ---")
    conn = get_connection()
    cursor = conn.cursor()

    print("Available Stores:")
    for row in cursor.execute("SELECT store_id, store_name FROM store"):
        print(f"  {row[0]}: {row[1]}")
    
    store_id = input("Enter Store ID: ")
    cashier_id = input("Enter Cashier Employee ID: ")
    cust_id = input("Enter Customer ID (leave blank for Guest): ")
    if cust_id.strip() == "":
        cust_id = None
    fulfillment = input("Fulfillment type (pickup/delivery): ").strip().lower()

    placed_at = datetime.datetime.now().strftime("%Y-%m-%d %H:%M:%S")
    
    try:
        # Insert the base order
        cursor.execute("""
            INSERT INTO customer_order (customer_id, store_id, cashier_id, placed_at, status, fulfillment_type)
            VALUES (?, ?, ?, ?, 'placed', ?)
        """, (cust_id, store_id, cashier_id, placed_at, fulfillment))
        order_id = cursor.lastrowid

        # Add items
        while True:
            print("\nAvailable Menu Variants:")
            for row in cursor.execute("""
                SELECT mv.variant_id, mi.name, mv.size, mv.current_price 
                FROM menu_variant mv JOIN menu_item mi ON mv.menu_item_id = mi.menu_item_id
            """):
                print(f"  ID {row[0]}: {row[1]} ({row[2]}) - ${row[3]/100:.2f}")

            var_id = input("Enter Variant ID to add (or press Enter to finish): ")
            if var_id.strip() == "": break
            
            qty = int(input("Quantity: "))
            
            # Get base price
            cursor.execute("SELECT current_price FROM menu_variant WHERE variant_id = ?", (var_id,))
            price = cursor.fetchone()[0]

            cursor.execute("""
                INSERT INTO order_line (order_id, variant_id, quantity, unit_price)
                VALUES (?, ?, ?, ?)
            """, (order_id, var_id, qty, price))
            line_id = cursor.lastrowid

            # Ask for toppings
            add_toppings = input("Add toppings? (y/n): ").lower()
            if add_toppings == 'y':
                while True:
                    for row in cursor.execute("SELECT topping_id, name, current_add_price FROM topping"):
                        print(f"    ID {row[0]}: {row[1]} (+${row[2]/100:.2f})")
                    top_id = input("    Enter Topping ID (or press Enter to stop): ")
                    if top_id.strip() == "": break
                    
                    cursor.execute("SELECT current_add_price FROM topping WHERE topping_id = ?", (top_id,))
                    top_price = cursor.fetchone()[0]
                    
                    cursor.execute("""
                        INSERT INTO line_topping (order_line_id, topping_id, action, unit_price_adjustment)
                        VALUES (?, ?, 'add', ?)
                    """, (line_id, top_id, top_price))

        # If delivery, ask for address and driver
        if fulfillment == "delivery":
            print("\n--- Delivery Details ---")
            driver_id = input("Assign Driver Employee ID: ")
            street = input("Street: ")
            city = input("City: ")
            state = input("State: ")
            zip_code = input("ZIP: ")
            cursor.execute("""
                INSERT INTO delivery (order_id, driver_id, street, city, state, postal_code, delivery_fee)
                VALUES (?, ?, ?, ?, ?, ?, 399)
            """, (order_id, driver_id, street, city, state, zip_code))

        conn.commit()
        print(f"\nSuccess! Order #{order_id} created.")
        
    except sqlite3.Error as e:
        conn.rollback()
        print(f"\nError creating order: {e}")
    finally:
        conn.close()


# =====================================================================
# UI 2: Cashier - Update Order Status
# =====================================================================
def cashier_update_status():
    print("\n--- [UI 2] Update Order Status ---")
    conn = get_connection()
    cursor = conn.cursor()
    
    order_id = input("Enter Order ID to update: ")
    print("Statuses: 'placed', 'completed', 'cancelled'")
    new_status = input("Enter new status: ").strip()

    try:
        cursor.execute("UPDATE customer_order SET status = ? WHERE order_id = ?", (new_status, order_id))
        if cursor.rowcount > 0:
            conn.commit()
            print(f"Order #{order_id} updated to {new_status}.")
        else:
            print("Order not found.")
    except sqlite3.Error as e:
        print(f"Error: {e}")
    finally:
        conn.close()


# =====================================================================
# UI 3: Driver - View and Complete Deliveries
# =====================================================================
def driver_delivery():
    print("\n--- [UI 3] Driver Delivery Dashboard ---")
    conn = get_connection()
    cursor = conn.cursor()

    driver_id = input("Enter your Driver Employee ID: ")
    
    print("\nYour Pending Deliveries:")
    query = """
        SELECT d.order_id, d.street, d.city, d.delivery_fee, co.placed_at
        FROM delivery d
        JOIN customer_order co ON d.order_id = co.order_id
        WHERE d.driver_id = ? AND d.delivered_at IS NULL AND co.status != 'cancelled'
    """
    deliveries = cursor.execute(query, (driver_id,)).fetchall()
    
    if not deliveries:
        print("You have no pending deliveries!")
        conn.close()
        return

    for d in deliveries:
        print(f"  Order #{d[0]} | Address: {d[1]}, {d[2]} | Placed: {d[4]}")

    order_to_complete = input("\nEnter Order ID to mark as Delivered (or Enter to cancel): ")
    if order_to_complete.strip() != "":
        now = datetime.datetime.now().strftime("%Y-%m-%d %H:%M:%S")
        try:
            # Update delivery time
            cursor.execute("UPDATE delivery SET delivered_at = ? WHERE order_id = ? AND driver_id = ?", 
                           (now, order_to_complete, driver_id))
            # Update order status (assuming your business rule handles status='delivered' or 'completed')
            cursor.execute("UPDATE customer_order SET status = 'completed' WHERE order_id = ?", (order_to_complete,))
            
            conn.commit()
            print(f"Order #{order_to_complete} marked as delivered!")
        except sqlite3.Error as e:
            conn.rollback()
            print(f"Error: {e}")
    conn.close()


# =====================================================================
# UI 4: Manager - Edit Menu Pricing
# =====================================================================
def manager_edit_menu():
    print("\n--- [UI 4] Manager - Edit Menu Prices ---")
    conn = get_connection()
    cursor = conn.cursor()

    print("Current Menu Variants:")
    query = """
        SELECT mv.variant_id, mi.name, mv.size, mv.current_price 
        FROM menu_variant mv JOIN menu_item mi ON mv.menu_item_id = mi.menu_item_id
    """
    for row in cursor.execute(query):
        print(f"  ID {row[0]}: {row[1]} ({row[2]}) - Current: ${row[3]/100:.2f}")

    var_id = input("\nEnter Variant ID to update: ")
    new_price = int(input("Enter new price in cents (e.g., 1499 for $14.99): "))

    try:
        cursor.execute("UPDATE menu_variant SET current_price = ? WHERE variant_id = ?", (new_price, var_id))
        conn.commit()
        print(f"Variant {var_id} price updated to ${new_price/100:.2f}!")
    except sqlite3.Error as e:
        print(f"Error: {e}")
    finally:
        conn.close()


# =====================================================================
# UI 5: Manager - Check Low Stock & Create Purchase Order
# =====================================================================
def manager_restock():
    print("\n--- [UI 5] Manager - Low Stock & Restocking ---")
    conn = get_connection()
    cursor = conn.cursor()

    print("Current Ingredients Below Reorder Level:")
    query = """
        SELECT s.store_name, i.ingredient_id, i.name, inv.quantity_on_hand, i.reorder_level
        FROM inventory inv
        JOIN ingredient i ON i.ingredient_id = inv.ingredient_id
        JOIN store s ON s.store_id = inv.store_id
        WHERE inv.quantity_on_hand < i.reorder_level
    """
    low_stock = cursor.execute(query).fetchall()
    
    if not low_stock:
        print("All ingredients are sufficiently stocked!")
        conn.close()
        return
        
    for row in low_stock:
        print(f"  {row[0]} | ID {row[1]}: {row[2]} | On Hand: {row[3]} (Reorder at: {row[4]})")

    print("\n--- Create Purchase Order ---")
    po_id = int(input("Enter a new Purchase Order ID (e.g., 2): "))
    sup_id = input("Enter Supplier ID: ")
    store_id = input("Enter Store ID to restock: ")
    manager_id = input("Enter your Manager Employee ID: ")
    now = datetime.datetime.now().strftime("%Y-%m-%d %H:%M:%S")

    try:
        cursor.execute("""
            INSERT INTO purchase_order (purchase_order_id, supplier_id, store_id, manager_id, status, ordered_at)
            VALUES (?, ?, ?, ?, 'ordered', ?)
        """, (po_id, sup_id, store_id, manager_id, now))

        print("\nAdd items to this Purchase Order:")
        while True:
            ing_id = input("Enter Ingredient ID (or press Enter to finish): ")
            if ing_id.strip() == "": break
            
            qty = int(input("Quantity to order: "))
            unit_cost = int(input("Unit cost in cents (e.g., 325 for $3.25): "))
            line_id = int(input("Enter a unique line ID (e.g., 3): "))

            cursor.execute("""
                INSERT INTO purchase_order_line (purchase_order_line_id, purchase_order_id, ingredient_id, quantity, unit_cost)
                VALUES (?, ?, ?, ?, ?)
            """, (line_id, po_id, ing_id, qty, unit_cost))

        conn.commit()
        print(f"\nPurchase Order #{po_id} successfully created!")
    except sqlite3.Error as e:
        conn.rollback()
        print(f"\nError creating purchase order: {e}")
    finally:
        conn.close()


# =====================================================================
# Main Menu
# =====================================================================
def main():
    while True:
        print("\n" + "="*40)
        print(" MARCO'S PIZZA DATABASE SYSTEM ")
        print("="*40)
        print("1. [Cashier] Create New Order")
        print("2. [Cashier] Update Order Status")
        print("3. [Driver]  View & Complete Deliveries")
        print("4. [Manager] Edit Menu Pricing")
        print("5. [Manager] Restock & Purchase Orders")
        print("q. Quit")
        print("="*40)
        
        choice = input("Select an interface (1-5): ").strip().lower()
        
        if choice == '1':
            cashier_create_order()
        elif choice == '2':
            cashier_update_status()
        elif choice == '3':
            driver_delivery()
        elif choice == '4':
            manager_edit_menu()
        elif choice == '5':
            manager_restock()
        elif choice == 'q':
            print("Goodbye!")
            break
        else:
            print("Invalid choice. Please try again.")

if __name__ == "__main__":
    main()