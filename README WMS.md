# Warehouse Management System (MySQL Workbench Project)

**Author:** B.RAM CGH - 4305  
**Database:** `warehouse_management_db` (MySQL 8.0+ / MySQL Workbench)

A relational **Warehouse Management System (WMS)** built purely in MySQL, covering strictly the 7 tables from the project ER diagram:

1. `supplier` (`supplier_id`, `s_name`, `email`, `contact_person`)
2. `product` (`product_id`, `name`, `description`, `price`, `quantity`, `category`, `supplier_id`)
3. `warehouse` (`warehouse_id`, `location`, `capacity`, `email`)
4. `stored_in` (`product_id`, `warehouse_id`, `stored_quantity`) — M:N relationship between `product` and `warehouse`
5. `customer` (`customer_id`, `name`, `address`, `phone_num`)
6. `orders` (`order_id`, `customer_id`, `order_date`, `delivery_date`, `total_amount`)
7. `shipment` (`shipment_id`, `order_id`, `warehouse_id`, `shipment_date`, `status`)

---

## Project Files

| File | Purpose |
| :--- | :--- |
| `Warehouse Management System.sql` | Complete single-file MySQL Workbench script (schema, seed data, views, triggers, procedures, queries, transactions) |
| `Warehouse_Management_System_Documentation.md` | Full 15-section project documentation (Business Requirements, ER Diagram, SQL Operations, Reports, Limitations, Outcome) |
| `REQUIREMENTS_AND_ERD.md` | Requirement Analysis, Mermaid ER Diagram, and rubric mapping |
| `01_schema.sql` | Creates `warehouse_management_db` and all 7 tables with PKs, FKs, and constraints |
| `02_seed_data.sql` | Inserts sample records into all 7 tables |
| `03_views.sql` | Creates 5 operational & reporting views |
| `04_procedures_triggers.sql` | Creates 4 triggers and 3 transactional stored procedures |
| `05_queries_analytics.sql` | `INSERT`/`UPDATE`/`DELETE`, `SELECT`, `JOIN`s, Subqueries, Transactions, and procedure test calls |

---

## How to Run in MySQL Workbench

### Option A: Single-File Execution (Fastest)
1. Open **MySQL Workbench** and connect to your MySQL 8.0+ server.
2. Open `Warehouse Management System.sql` (`File > Open SQL Script...`).
3. Click the **Execute** (lightning bolt) button to run the entire project.

### Option B: Step-by-Step Execution
Run these scripts in order:
1. `01_schema.sql`
2. `02_seed_data.sql`
3. `03_views.sql`
4. `04_procedures_triggers.sql`
5. `05_queries_analytics.sql`

### Generate the Visual EER Diagram
1. After running `01_schema.sql`, click **Database > Reverse Engineer...** (`Ctrl+R`) in MySQL Workbench.
2. Select your connection and choose `warehouse_management_db`.
3. Complete the wizard to view the live EER diagram of all 7 tables.
