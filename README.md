# Marco's Pizza Database Project (CSC4402)

## Prerequisites
- Python 3.x
- SQLite (optional, but recommended for viewing the DB)

## Project Structure
- `sql/` : Contains all database schema files, seed data, and test queries.
- `sql/app_cli.py` : The Python application containing the 5 User Interfaces.
- `sql/marcos.db` : The populated SQLite database file (ready to use).
- `README.md` : This file.

## How to Run the Database & Test Queries

**Option A: Use the included database file (Fastest)**
The `marcos.db` file is already populated and ready to go. If you are using VS Code, install the `SQLite` extension (by alexcvzz), open the command palette (Ctrl+Shift+P), select `SQLite: Open Database`, and choose `sql/marcos.db`. Then open `sql/test_queries.sql` and run the queries.

**Option B: Rebuild from scratch (If you need to verify the schema)**
Navigate into the `sql` folder in your terminal and run these commands in order:
1. `sqlite3 marcos.db < schema.sql`
2. `sqlite3 marcos.db < employee_table.sql`
3. `sqlite3 marcos.db < inventory+supplier.sql`
4. `sqlite3 marcos.db < business_rules.sql`
5. `sqlite3 marcos.db < seed.sql`

*(Note for Windows PowerShell users: The `<` operator does not work in PowerShell. Use Command Prompt (cmd) or open sqlite3 and use the `.read filename.sql` command).*

## How to Run the Application User Interfaces
Navigate to the `sql` folder in your terminal and run:
```bash
python app_cli.py
