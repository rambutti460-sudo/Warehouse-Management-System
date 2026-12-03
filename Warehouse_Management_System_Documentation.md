# B.RAM CGH - 4305
# Warehouse Management System
## MySQL Database Documentation
*Schema, SQL operations, relationships, reporting, stored programs, triggers, transactions, and execution guidance*

---

## Project Overview

The **Warehouse Management System (WMS)** is a relational database project developed using **MySQL 8.0+ (MySQL Workbench)**. It is designed to store and manage information about suppliers, products, warehouses, product-to-warehouse storage allocations, customers, customer orders, and shipments.

The database organizes information into **seven related tables** (`supplier`, `product`, `warehouse`, `stored_in`, `customer`, `orders`, and `shipment`). Primary keys uniquely identify records, while foreign keys connect related data and maintain referential integrity. The project demonstrates fundamental and advanced SQL operations, including data manipulation (`INSERT`, `UPDATE`, `DELETE`), data retrieval (`SELECT`), joins, subqueries, views, stored procedures, triggers, and transaction control.

### Project Objectives
- Maintain details of suppliers and the products they supply.
- Track product catalog details including price, total quantity, description, and category.
- Manage warehouse locations, storage capacities, and contact emails.
- Track product stock distribution across multiple warehouses via the `stored_in` relationship.
- Maintain customer records and track customer orders with order dates, delivery dates, and total amounts.
- Track outbound shipments linking orders to dispatching warehouses and shipment statuses.
- Practice relational database design and MySQL programming concepts in MySQL Workbench.

### Project Scope
The scope of this project is limited to the database layer. It covers the storage, organization, and retrieval of warehouse, inventory, order, and shipment information. The implemented schema does not, by itself, represent a web or mobile application, barcode scanner hardware integration, or external carrier tracking API.

### Database at a Glance

| Item | Project Details |
| :--- | :--- |
| **Student / Author** | B.RAM CGH - 4305 |
| **Project Name** | Warehouse Management System |
| **Database Technology** | MySQL 8.0+ (MySQL Workbench) |
| **Database Name** | `warehouse_management_db` |
| **Main Tables** | `supplier`, `product`, `warehouse`, `stored_in`, `customer`, `orders`, `shipment` |
| **Number of Main Tables** | 7 |
| **Core Concepts** | Primary keys, foreign keys, `UNIQUE`, `CHECK`, `NOT NULL`, `ENUM`, and relationships |
| **SQL Operations** | `INSERT`, `UPDATE`, `DELETE`, and `SELECT` |
| **Advanced SQL** | `JOIN`s, subqueries, views, stored procedures, triggers, and transactions |

---

## 1. Business Requirements

### Project Scope
The system is intended to maintain organized warehouse and order fulfillment records. A database user can add supplier and product details, manage warehouse capacities, allocate product stock across warehouses, register customers, place orders, and track shipments.

### Business Rules
- Each supplier is uniquely identified by `supplier_id` and has a unique `email`.
- Each product belongs to one supplier through `product.supplier_id`.
- A product can be stored in multiple warehouses, and a warehouse can store multiple products, modeled via the `stored_in` table with composite primary key `(product_id, warehouse_id)`.
- Each warehouse has a positive `capacity` and a unique `email`.
- Each customer is uniquely identified by `customer_id` and has a unique `phone_num`.
- Each order belongs to one customer through `orders.customer_id`, and `delivery_date` (when present) must be on or after `order_date`.
- Each shipment references one order (`shipment.order_id`) and one dispatching warehouse (`shipment.warehouse_id`), with `status` constrained to `'PENDING'`, `'IN_TRANSIT'`, `'DELIVERED'`, or `'CANCELLED'`.

### Functional Requirements and Implementation Coverage

| Requirement | Database Support | Coverage |
| :--- | :--- | :--- |
| **Manage suppliers & products** | `supplier` and `product` tables; `INSERT`, `UPDATE`, `DELETE`, `SELECT` | Implemented at database-query level |
| **Manage warehouses & stock** | `warehouse` and `stored_in` tables with composite PK & FKs | Implemented at database-query level |
| **Manage customers & orders** | `customer` and `orders` tables with foreign keys & date checks | Implemented in schema |
| **Track shipments** | `shipment` table linked to `orders` and `warehouse` | Implemented in schema |
| **Retrieve related information** | `SELECT`, `JOIN` (`INNER`, `LEFT`), and subquery examples | Practice queries completed |
| **Reusable query logic** | 5 Views and 3 Stored Procedures | Created and tested in SQL scripts |
| **Data validation & sync** | Triggers to sync `product.quantity` and auto-set `delivery_date` | Four triggers created |
| **Transaction control** | `START TRANSACTION`, `COMMIT`, `ROLLBACK`, and `SAVEPOINT` | Transaction exercises completed |

*Implementation note: The coverage descriptions summarize the database work implemented in the project SQL scripts (`01_schema.sql` through `05_queries_analytics.sql` and `Warehouse Management System.sql`).*

---

## 2. ER Diagram and Cardinalities

The ER model contains six core entities (`Supplier`, `Product`, `Warehouse`, `Customer`, `Order`, `Shipment`) and one M:N relationship table (`Stored In`).

```mermaid
erDiagram
    SUPPLIER ||--o{ PRODUCT : "Supplies"
    PRODUCT ||--o{ STORED_IN : "stored"
    WAREHOUSE ||--o{ STORED_IN : "stores"
    CUSTOMER ||--o{ ORDERS : "places"
    ORDERS ||--o{ SHIPMENT : "Places"
    WAREHOUSE ||--o{ SHIPMENT : "Ships"

    SUPPLIER {
        int supplier_id PK
        varchar s_name
        varchar email UK
        varchar contact_person
    }
    PRODUCT {
        int product_id PK
        varchar name
        text description
        decimal price
        int quantity
        varchar category
        int supplier_id FK
    }
    WAREHOUSE {
        int warehouse_id PK
        varchar location
        int capacity
        varchar email UK
    }
    STORED_IN {
        int product_id PK,FK
        int warehouse_id PK,FK
        int stored_quantity
    }
    CUSTOMER {
        int customer_id PK
        varchar name
        varchar address
        varchar phone_num UK
    }
    ORDERS {
        int order_id PK
        int customer_id FK
        date order_date
        date delivery_date
        decimal total_amount
    }
    SHIPMENT {
        int shipment_id PK
        int order_id FK
        int warehouse_id FK
        date shipment_date
        enum status
    }
```

| Relationship | Cardinality | Foreign-Key Path |
| :--- | :--- | :--- |
| **Supplier -> Product** | One supplier to many products (`1:N`) | `product.supplier_id` |
| **Product <-> Warehouse** | Many products stored in many warehouses (`M:N`) | `stored_in.product_id`, `stored_in.warehouse_id` |
| **Customer -> Orders** | One customer places many orders (`1:N`) | `orders.customer_id` |
| **Orders -> Shipment** | One order can have shipments (`1:N`) | `shipment.order_id` |
| **Warehouse -> Shipment** | One warehouse dispatches many shipments (`1:N`) | `shipment.warehouse_id` |

*Cardinality note: The `Order` entity is named `orders` in SQL because `ORDER` is a reserved keyword in MySQL.*

---

## 3. Database and Table Creation

The project database is named `warehouse_management_db`. Select this database before executing table definitions or other project queries:

```sql
CREATE DATABASE IF NOT EXISTS warehouse_management_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE warehouse_management_db;
```

### Table Structure Summary

| Table | Purpose and Important Columns | Key Relationships / Constraints |
| :--- | :--- | :--- |
| `supplier` | `supplier_id`, `s_name`, `email`, `contact_person` | `supplier_id` PK; `email` `UNIQUE` |
| `product` | `product_id`, `name`, `description`, `price`, `quantity`, `category`, `supplier_id` | `product_id` PK; `supplier_id` FK -> `supplier`; `CHECK (price >= 0)`, `CHECK (quantity >= 0)` |
| `warehouse` | `warehouse_id`, `location`, `capacity`, `email` | `warehouse_id` PK; `email` `UNIQUE`; `CHECK (capacity > 0)` |
| `stored_in` | `product_id`, `warehouse_id`, `stored_quantity` | Composite PK `(product_id, warehouse_id)`; FKs to `product` & `warehouse`; `CHECK (stored_quantity >= 0)` |
| `customer` | `customer_id`, `name`, `address`, `phone_num` | `customer_id` PK; `phone_num` `UNIQUE` |
| `orders` | `order_id`, `customer_id`, `order_date`, `delivery_date`, `total_amount` | `order_id` PK; `customer_id` FK -> `customer`; `CHECK (total_amount >= 0)`, `CHECK (delivery_date >= order_date)` |
| `shipment` | `shipment_id`, `order_id`, `warehouse_id`, `shipment_date`, `status` | `shipment_id` PK; FKs to `orders` & `warehouse`; `ENUM('PENDING','IN_TRANSIT','DELIVERED','CANCELLED')` |

---

## 4. Sample Data

Sample records were inserted into all seven project tables in `02_seed_data.sql` to test relationships and SQL operations:

| Table | Example Records / Purpose |
| :--- | :--- |
| `supplier` | 4 suppliers including *Apex Tech Manufacturing*, *IronClad Toolworks*, *PackRight Solutions*, *CryoSafe Logistics*. |
| `product` | 7 products across *Electronics*, *Industrial Tools*, *Packaging*, and *Cold Chain*. |
| `warehouse` | 3 warehouses in *Oakland, CA*, *Newark, NJ*, and *Dallas, TX*. |
| `stored_in` | 9 product-warehouse stock allocations matching each product's total quantity. |
| `customer` | 4 customers including *Pacific Retail Group*, *Metro Hardware Co.*, *BioMed Express*, *Summit Distributors*. |
| `orders` | 4 customer orders with order dates, delivery dates, and total amounts. |
| `shipment` | 4 shipments across `'DELIVERED'`, `'IN_TRANSIT'`, and `'PENDING'` statuses. |

*Data-state note: The DML demo in Section 5 inserts, updates, and deletes a temporary customer record so the core seed data remains intact.*

---

## 5. Project Operations and Business Scenarios

### INSERT Operations
```sql
INSERT INTO customer (name, address, phone_num)
VALUES ('Temp Logistics LLC', '999 Harbor Way, Seattle, WA', '+1-206-555-0199');
```

### UPDATE Operations
```sql
UPDATE customer
SET address = '1000 Harbor Way, Suite 200, Seattle, WA'
WHERE phone_num = '+1-206-555-0199';
```

### DELETE Operations
```sql
DELETE FROM customer
WHERE phone_num = '+1-206-555-0199';
```

*Caution: Execute `DELETE` statements only after checking the `WHERE` condition and confirming that the selected record is intended to be removed.*

---

## 6. Basic SELECT Queries

```sql
-- Display all suppliers
SELECT * FROM supplier;

-- Display product names, categories, and prices
SELECT name, category, price FROM product;

-- Find products with quantity below 30
SELECT * FROM product WHERE quantity < 30;

-- Find orders with total_amount between 400 and 1000
SELECT * FROM orders WHERE total_amount BETWEEN 400 AND 1000;

-- Sort products by price in descending order
SELECT * FROM product ORDER BY price DESC;

-- Display the first 5 products
SELECT * FROM product LIMIT 5;
```

---

## 7. JOIN Queries and Subqueries

### INNER JOIN — Products with Supplier and Warehouse Storage
```sql
SELECT p.product_id, p.name AS product_name, s.s_name AS supplier_name,
       w.location AS warehouse_location, si.stored_quantity
FROM product p
INNER JOIN supplier s ON p.supplier_id = s.supplier_id
INNER JOIN stored_in si ON p.product_id = si.product_id
INNER JOIN warehouse w ON si.warehouse_id = w.warehouse_id
ORDER BY p.product_id, w.warehouse_id;
```

### LEFT JOIN — All Customers and Their Order Totals
```sql
SELECT c.customer_id, c.name AS customer_name,
       COUNT(o.order_id) AS total_orders,
       ROUND(COALESCE(SUM(o.total_amount), 0), 2) AS total_spent
FROM customer c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.name
ORDER BY total_spent DESC;
```

### Scalar Subquery — Products Priced Above Average
```sql
SELECT product_id, name, category, price,
       (SELECT ROUND(AVG(price), 2) FROM product) AS avg_price
FROM product
WHERE price > (SELECT AVG(price) FROM product)
ORDER BY price DESC;
```

### IN Subquery — Customers with Orders Above $500
```sql
SELECT customer_id, name, address, phone_num
FROM customer
WHERE customer_id IN (
    SELECT DISTINCT customer_id FROM orders WHERE total_amount > 500.00
);
```

### EXISTS Subquery — Warehouses Handling Shipments
```sql
SELECT warehouse_id, location, capacity
FROM warehouse w
WHERE EXISTS (
    SELECT 1 FROM shipment sh WHERE sh.warehouse_id = w.warehouse_id
);
```

### Correlated Subquery — Products Supplied per Supplier
```sql
SELECT s.supplier_id, s.s_name,
       (SELECT COUNT(*) FROM product p WHERE p.supplier_id = s.supplier_id) AS products_supplied
FROM supplier s
ORDER BY products_supplied DESC;
```

---

## 8. Views

Five views are defined in `03_views.sql`:
- `vw_product_supplier_catalog`: Combines product details, stock value, and supplier contact info.
- `vw_warehouse_utilization`: Computes stored units, remaining capacity, and utilization percentage per warehouse.
- `vw_product_warehouse_stock`: Shows per-warehouse stock distribution for each product.
- `vw_order_shipment_tracking`: Joins customers, orders, shipments, and dispatching warehouses.
- `vw_low_stock_products`: Lists products with `quantity < 30` and supplier email.

```sql
SELECT * FROM vw_product_supplier_catalog;
SELECT * FROM vw_warehouse_utilization;
SELECT * FROM vw_order_shipment_tracking;
```

---

## 9. Stored Procedures

Three transactional stored procedures are implemented in `04_procedures_triggers.sql`:

1. **`sp_restock_product(p_product_id, p_warehouse_id, p_qty)`**: Checks warehouse remaining capacity with `FOR UPDATE` locking and updates `stored_in`.
2. **`sp_transfer_between_warehouses(p_product_id, p_from_warehouse_id, p_to_warehouse_id, p_qty)`**: Atomically moves stock from one warehouse to another while validating source stock and destination capacity.
3. **`sp_place_order_and_shipment(p_customer_id, p_warehouse_id, p_total_amount)`**: Inserts a new row into `orders` and creates its `'PENDING'` `shipment` record in one transaction.

```sql
CALL sp_restock_product(2, 1, 20);
CALL sp_transfer_between_warehouses(1, 1, 3, 15);
CALL sp_place_order_and_shipment(1, 1, 350.00);
```

---

## 10. Triggers

Four triggers are defined in `04_procedures_triggers.sql` and can be verified using `SHOW TRIGGERS;`:

| Trigger | Timing / Table | Purpose |
| :--- | :--- | :--- |
| `trg_stored_in_after_insert` | `AFTER INSERT` on `stored_in` | Recalculates `product.quantity` as `SUM(stored_quantity)`. |
| `trg_stored_in_after_update` | `AFTER UPDATE` on `stored_in` | Keeps `product.quantity` synchronized on stock updates. |
| `trg_stored_in_after_delete` | `AFTER DELETE` on `stored_in` | Keeps `product.quantity` synchronized when a warehouse allocation is removed. |
| `trg_shipment_after_update` | `AFTER UPDATE` on `shipment` | Sets `orders.delivery_date = CURDATE()` when `shipment.status` becomes `'DELIVERED'`. |

---

## 11. Transaction Management

```sql
START TRANSACTION;

UPDATE stored_in
SET stored_quantity = stored_quantity + 10
WHERE product_id = 1 AND warehouse_id = 1;

SAVEPOINT after_restock;

UPDATE stored_in
SET stored_quantity = 99999
WHERE product_id = 1 AND warehouse_id = 1;

ROLLBACK TO SAVEPOINT after_restock;

COMMIT;
```

*Transaction note: Transaction behavior requires the `InnoDB` storage engine and executing statements within the same MySQL session.*

---

## 12. Reports

```sql
-- 1. Inventory Value by Category
SELECT category, COUNT(*) AS product_count, SUM(quantity) AS total_units,
       ROUND(SUM(price * quantity), 2) AS category_stock_value
FROM product
GROUP BY category
ORDER BY category_stock_value DESC;

-- 2. Warehouse Capacity Utilization Report
SELECT * FROM vw_warehouse_utilization;

-- 3. Order & Shipment Fulfillment Report
SELECT * FROM vw_order_shipment_tracking;

-- 4. Low-Stock Products Report
SELECT * FROM vw_low_stock_products;
```

---

## 13. Important Notes for Execution
1. Run `01_schema.sql` -> `02_seed_data.sql` -> `03_views.sql` -> `04_procedures_triggers.sql` -> `05_queries_analytics.sql` in sequence (or run the combined [Warehouse Management System.sql](file:///C:/Users/dell/.gemini/antigravity/scratch/warehouse-management-system-sql/Warehouse%20Management%20System.sql)).
2. Create parent tables (`supplier`, `warehouse`, `customer`) before child tables (`product`, `stored_in`, `orders`, `shipment`).
3. Use `DELIMITER //` when creating stored procedures and triggers in MySQL Workbench.
4. Use **Database > Reverse Engineer...** (`Ctrl+R`) in MySQL Workbench to capture the live EER Diagram screenshot for submission.

---

## 14. Known Implementation Notes and Limitations

| Area | Implementation Note | Practical Impact |
| :--- | :--- | :--- |
| **Application Layer** | Pure MySQL database project. | No web/mobile UI is included. |
| **Order Line Items** | Follows the 7-table ER diagram (`orders` stores `total_amount` directly). | Per-item order breakdown is outside the diagram's schema. |
| **Stock Sync** | Triggers on `stored_in` automatically maintain `product.quantity`. | Direct manual edits to `product.quantity` should be avoided in favor of updating `stored_in`. |

---

## 15. Project Outcome
The **Warehouse Management System** provides a structured relational database for managing suppliers, products, warehouses, stock allocations, customer orders, and shipments. Using primary keys, foreign keys, constraints, views, stored procedures, triggers, and ACID transactions, the project demonstrates end-to-end relational database design and MySQL Workbench implementation.
