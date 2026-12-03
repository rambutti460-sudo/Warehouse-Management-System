-- ============================================================================
-- Warehouse Management System (Complete Single-File MySQL Workbench Script)
-- ============================================================================


-- >>> SECTION: 01_schema.sql <<<

-- ============================================================================
-- Warehouse Management System (WMS) - Database Schema
-- Target RDBMS: MySQL 8.0+ (MySQL Workbench)
-- Entities covered (strictly matching the ER Diagram):
--   1. supplier
--   2. product
--   3. warehouse
--   4. stored_in (M:N relationship between product and warehouse)
--   5. customer
--   6. orders (Order entity; named `orders` to avoid SQL reserved keyword)
--   7. shipment
-- ============================================================================

DROP DATABASE IF EXISTS warehouse_management_db;
CREATE DATABASE warehouse_management_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE warehouse_management_db;

-- ----------------------------------------------------------------------------
-- 1. Supplier
-- ----------------------------------------------------------------------------
CREATE TABLE supplier (
    supplier_id     INT AUTO_INCREMENT PRIMARY KEY,
    s_name          VARCHAR(150) NOT NULL,
    email           VARCHAR(150) NOT NULL UNIQUE,
    contact_person  VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 2. Product
-- ----------------------------------------------------------------------------
CREATE TABLE product (
    product_id      INT AUTO_INCREMENT PRIMARY KEY,
    name            VARCHAR(150) NOT NULL,
    description     TEXT,
    price           DECIMAL(10, 2) NOT NULL CHECK (price >= 0),
    quantity        INT NOT NULL DEFAULT 0 CHECK (quantity >= 0),
    category        VARCHAR(100) NOT NULL,
    supplier_id     INT NOT NULL,
    CONSTRAINT fk_product_supplier FOREIGN KEY (supplier_id)
        REFERENCES supplier(supplier_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE INDEX idx_product_category ON product(category);

-- ----------------------------------------------------------------------------
-- 3. Warehouse
-- ----------------------------------------------------------------------------
CREATE TABLE warehouse (
    warehouse_id    INT AUTO_INCREMENT PRIMARY KEY,
    location        VARCHAR(200) NOT NULL,
    capacity        INT NOT NULL CHECK (capacity > 0),
    email           VARCHAR(150) NOT NULL UNIQUE
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 4. Stored In (M:N Junction Table between Product and Warehouse)
-- ----------------------------------------------------------------------------
CREATE TABLE stored_in (
    product_id      INT NOT NULL,
    warehouse_id    INT NOT NULL,
    stored_quantity INT NOT NULL DEFAULT 0 CHECK (stored_quantity >= 0),
    PRIMARY KEY (product_id, warehouse_id),
    CONSTRAINT fk_stored_product FOREIGN KEY (product_id)
        REFERENCES product(product_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_stored_warehouse FOREIGN KEY (warehouse_id)
        REFERENCES warehouse(warehouse_id)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 5. Customer
-- ----------------------------------------------------------------------------
CREATE TABLE customer (
    customer_id     INT AUTO_INCREMENT PRIMARY KEY,
    name            VARCHAR(150) NOT NULL,
    address         VARCHAR(255) NOT NULL,
    phone_num       VARCHAR(25) NOT NULL UNIQUE
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 6. Order (named `orders` to avoid reserved keyword `ORDER`)
-- ----------------------------------------------------------------------------
CREATE TABLE orders (
    order_id        INT AUTO_INCREMENT PRIMARY KEY,
    customer_id     INT NOT NULL,
    order_date      DATE NOT NULL,
    delivery_date   DATE,
    total_amount    DECIMAL(12, 2) NOT NULL DEFAULT 0.00 CHECK (total_amount >= 0),
    CONSTRAINT chk_order_dates CHECK (delivery_date IS NULL OR delivery_date >= order_date),
    CONSTRAINT fk_order_customer FOREIGN KEY (customer_id)
        REFERENCES customer(customer_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 7. Shipment
-- ----------------------------------------------------------------------------
CREATE TABLE shipment (
    shipment_id     INT AUTO_INCREMENT PRIMARY KEY,
    order_id        INT NOT NULL,
    warehouse_id    INT NOT NULL,
    shipment_date   DATE NOT NULL,
    status          ENUM('PENDING', 'IN_TRANSIT', 'DELIVERED', 'CANCELLED') NOT NULL DEFAULT 'PENDING',
    CONSTRAINT fk_shipment_order FOREIGN KEY (order_id)
        REFERENCES orders(order_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_shipment_warehouse FOREIGN KEY (warehouse_id)
        REFERENCES warehouse(warehouse_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE INDEX idx_shipment_status ON shipment(status);


-- >>> SECTION: 02_seed_data.sql <<<

-- ============================================================================
-- Warehouse Management System (WMS) - Seed Data (INSERT Statements)
-- Target RDBMS: MySQL 8.0+ (MySQL Workbench)
-- Prerequisite: Run 01_schema.sql first
-- ============================================================================

USE warehouse_management_db;

-- 1. Supplier
INSERT INTO supplier (s_name, email, contact_person) VALUES
('Apex Tech Manufacturing', 'orders@apextech.example.com', 'Elena Rostova'),
('IronClad Toolworks', 'sales@ironclad.example.com', 'Marcus Vance'),
('PackRight Solutions', 'supply@packright.example.com', 'Priya Nair'),
('CryoSafe Logistics', 'dispatch@cryosafe.example.com', 'David Chen');

-- 2. Product
INSERT INTO product (name, description, price, quantity, category, supplier_id) VALUES
('Wireless Barcode Scanner', '2D handheld wireless USB/Bluetooth barcode scanner', 89.99, 165, 'Electronics', 1),
('Thermal Label Printer', '4x6 direct thermal shipping label printer', 199.99, 18, 'Electronics', 1),
('Heavy-Duty Cordless Drill', '20V brushless lithium-ion cordless drill', 145.00, 65, 'Industrial Tools', 2),
('Steel-Toe Safety Boots', 'Slip-resistant waterproof safety boots', 79.50, 22, 'Industrial Tools', 2),
('Corrugated Shipping Box', '18x12x12 double-wall corrugated box (bundle)', 34.00, 320, 'Packaging', 3),
('Heavy Duty Packing Tape', '2-inch acrylic clear packing tape roll', 5.50, 450, 'Packaging', 3),
('Gel Cold Pack 500g', 'Reusable medical-grade cold chain gel pack', 4.25, 60, 'Cold Chain', 4);

-- 3. Warehouse
INSERT INTO warehouse (location, capacity, email) VALUES
('Oakland, CA', 12000, 'oakland.wh@wms.example.com'),
('Newark, NJ', 9500, 'newark.wh@wms.example.com'),
('Dallas, TX', 8000, 'dallas.wh@wms.example.com');

-- 4. Stored In (Product <-> Warehouse allocation)
INSERT INTO stored_in (product_id, warehouse_id, stored_quantity) VALUES
(1, 1, 120),
(1, 2, 45),
(2, 1, 18),
(3, 1, 65),
(4, 2, 22),
(5, 1, 200),
(5, 3, 120),
(6, 2, 450),
(7, 3, 60);

-- 5. Customer
INSERT INTO customer (name, address, phone_num) VALUES
('Pacific Retail Group', '500 Market St, San Francisco, CA', '+1-415-555-0211'),
('Metro Hardware Co.', '120 Lexington Ave, New York, NY', '+1-212-555-0245'),
('BioMed Express', '400 Congress Ave, Austin, TX', '+1-512-555-0288'),
('Summit Distributors', '750 Peachtree St, Atlanta, GA', '+1-404-555-0299');

-- 6. Orders
INSERT INTO orders (customer_id, order_date, delivery_date, total_amount) VALUES
(1, '2026-11-20', '2026-11-24', 1299.88),
(2, '2026-11-28', '2026-12-05', 724.95),
(3, '2026-12-01', '2026-12-06', 425.00),
(4, '2026-12-02', NULL, 580.00);

-- 7. Shipment
INSERT INTO shipment (order_id, warehouse_id, shipment_date, status) VALUES
(1, 1, '2026-11-21', 'DELIVERED'),
(2, 2, '2026-11-30', 'IN_TRANSIT'),
(3, 3, '2026-12-02', 'PENDING'),
(4, 1, '2026-12-03', 'PENDING');


-- >>> SECTION: 03_views.sql <<<

-- ============================================================================
-- Warehouse Management System (WMS) - Views
-- Target RDBMS: MySQL 8.0+ (MySQL Workbench)
-- Prerequisite: Run 01_schema.sql and 02_seed_data.sql first
-- ============================================================================

USE warehouse_management_db;

-- 1. Product & Supplier Catalog View
CREATE OR REPLACE VIEW vw_product_supplier_catalog AS
SELECT
    p.product_id,
    p.name AS product_name,
    p.category,
    p.price,
    p.quantity AS total_quantity,
    ROUND(p.price * p.quantity, 2) AS total_stock_value,
    s.s_name AS supplier_name,
    s.contact_person,
    s.email AS supplier_email
FROM product p
JOIN supplier s ON p.supplier_id = s.supplier_id;

-- 2. Warehouse Storage & Capacity Utilization View
CREATE OR REPLACE VIEW vw_warehouse_utilization AS
SELECT
    w.warehouse_id,
    w.location,
    w.capacity,
    COALESCE(SUM(si.stored_quantity), 0) AS current_units_stored,
    (w.capacity - COALESCE(SUM(si.stored_quantity), 0)) AS remaining_capacity,
    ROUND((COALESCE(SUM(si.stored_quantity), 0) / w.capacity) * 100, 2) AS utilization_pct
FROM warehouse w
LEFT JOIN stored_in si ON w.warehouse_id = si.warehouse_id
GROUP BY w.warehouse_id, w.location, w.capacity;

-- 3. Product Stock Distribution Across Warehouses
CREATE OR REPLACE VIEW vw_product_warehouse_stock AS
SELECT
    p.product_id,
    p.name AS product_name,
    p.category,
    w.warehouse_id,
    w.location AS warehouse_location,
    si.stored_quantity
FROM stored_in si
JOIN product p ON si.product_id = p.product_id
JOIN warehouse w ON si.warehouse_id = w.warehouse_id;

-- 4. Order & Shipment Tracking View
CREATE OR REPLACE VIEW vw_order_shipment_tracking AS
SELECT
    o.order_id,
    c.name AS customer_name,
    c.address AS customer_address,
    c.phone_num,
    o.order_date,
    o.delivery_date,
    o.total_amount,
    sh.shipment_id,
    sh.shipment_date,
    sh.status AS shipment_status,
    w.location AS shipped_from_warehouse
FROM orders o
JOIN customer c ON o.customer_id = c.customer_id
LEFT JOIN shipment sh ON o.order_id = sh.order_id
LEFT JOIN warehouse w ON sh.warehouse_id = w.warehouse_id;

-- 5. Low Stock Alert View (Products with total quantity < 30)
CREATE OR REPLACE VIEW vw_low_stock_products AS
SELECT
    p.product_id,
    p.name AS product_name,
    p.category,
    p.quantity,
    s.s_name AS supplier_name,
    s.email AS supplier_email
FROM product p
JOIN supplier s ON p.supplier_id = s.supplier_id
WHERE p.quantity < 30
ORDER BY p.quantity ASC;


-- >>> SECTION: 04_procedures_triggers.sql <<<

-- ============================================================================
-- Warehouse Management System (WMS) - Stored Procedures & Triggers
-- Target RDBMS: MySQL 8.0+ (MySQL Workbench)
-- Prerequisite: Run 01_schema.sql and 02_seed_data.sql first
-- ============================================================================

USE warehouse_management_db;

DELIMITER //

-- ----------------------------------------------------------------------------
-- 1. Triggers: Keep product.quantity synced with stored_in.stored_quantity
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_stored_in_after_insert //
CREATE TRIGGER trg_stored_in_after_insert
AFTER INSERT ON stored_in
FOR EACH ROW
BEGIN
    UPDATE product
    SET quantity = (
        SELECT COALESCE(SUM(stored_quantity), 0)
        FROM stored_in
        WHERE product_id = NEW.product_id
    )
    WHERE product_id = NEW.product_id;
END //

DROP TRIGGER IF EXISTS trg_stored_in_after_update //
CREATE TRIGGER trg_stored_in_after_update
AFTER UPDATE ON stored_in
FOR EACH ROW
BEGIN
    UPDATE product
    SET quantity = (
        SELECT COALESCE(SUM(stored_quantity), 0)
        FROM stored_in
        WHERE product_id = NEW.product_id
    )
    WHERE product_id = NEW.product_id;
END //

DROP TRIGGER IF EXISTS trg_stored_in_after_delete //
CREATE TRIGGER trg_stored_in_after_delete
AFTER DELETE ON stored_in
FOR EACH ROW
BEGIN
    UPDATE product
    SET quantity = (
        SELECT COALESCE(SUM(stored_quantity), 0)
        FROM stored_in
        WHERE product_id = OLD.product_id
    )
    WHERE product_id = OLD.product_id;
END //

-- ----------------------------------------------------------------------------
-- 2. Trigger: Auto-set orders.delivery_date when shipment is DELIVERED
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_shipment_after_update //
CREATE TRIGGER trg_shipment_after_update
AFTER UPDATE ON shipment
FOR EACH ROW
BEGIN
    IF NEW.status = 'DELIVERED' AND OLD.status <> 'DELIVERED' THEN
        UPDATE orders
        SET delivery_date = COALESCE(delivery_date, CURDATE())
        WHERE order_id = NEW.order_id;
    END IF;
END //

-- ----------------------------------------------------------------------------
-- 3. Stored Procedure: Restock Product in a Warehouse (with Capacity Check)
-- ----------------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_restock_product //
CREATE PROCEDURE sp_restock_product(
    IN p_product_id INT,
    IN p_warehouse_id INT,
    IN p_qty INT
)
BEGIN
    DECLARE v_capacity INT;
    DECLARE v_used INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_qty <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Restock quantity must be greater than zero.';
    END IF;

    START TRANSACTION;

    SELECT capacity INTO v_capacity
    FROM warehouse
    WHERE warehouse_id = p_warehouse_id
    FOR UPDATE;

    IF v_capacity IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Warehouse not found.';
    END IF;

    SELECT COALESCE(SUM(stored_quantity), 0) INTO v_used
    FROM stored_in
    WHERE warehouse_id = p_warehouse_id;

    IF (v_used + p_qty) > v_capacity THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Warehouse capacity exceeded.';
    END IF;

    INSERT INTO stored_in (product_id, warehouse_id, stored_quantity)
    VALUES (p_product_id, p_warehouse_id, p_qty)
    ON DUPLICATE KEY UPDATE
        stored_quantity = stored_quantity + p_qty;

    COMMIT;
END //

-- ----------------------------------------------------------------------------
-- 4. Stored Procedure: Transfer Product Stock Between Warehouses
-- ----------------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_transfer_between_warehouses //
CREATE PROCEDURE sp_transfer_between_warehouses(
    IN p_product_id INT,
    IN p_from_warehouse_id INT,
    IN p_to_warehouse_id INT,
    IN p_qty INT
)
BEGIN
    DECLARE v_available INT DEFAULT 0;
    DECLARE v_to_capacity INT;
    DECLARE v_to_used INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_from_warehouse_id = p_to_warehouse_id THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Source and destination warehouses must be different.';
    END IF;

    IF p_qty <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Transfer quantity must be greater than zero.';
    END IF;

    START TRANSACTION;

    SELECT stored_quantity INTO v_available
    FROM stored_in
    WHERE product_id = p_product_id AND warehouse_id = p_from_warehouse_id
    FOR UPDATE;

    IF v_available IS NULL OR v_available < p_qty THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Insufficient stock in source warehouse.';
    END IF;

    SELECT capacity INTO v_to_capacity
    FROM warehouse
    WHERE warehouse_id = p_to_warehouse_id
    FOR UPDATE;

    IF v_to_capacity IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Destination warehouse not found.';
    END IF;

    SELECT COALESCE(SUM(stored_quantity), 0) INTO v_to_used
    FROM stored_in
    WHERE warehouse_id = p_to_warehouse_id;

    IF (v_to_used + p_qty) > v_to_capacity THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Destination warehouse capacity exceeded.';
    END IF;

    UPDATE stored_in
    SET stored_quantity = stored_quantity - p_qty
    WHERE product_id = p_product_id AND warehouse_id = p_from_warehouse_id;

    INSERT INTO stored_in (product_id, warehouse_id, stored_quantity)
    VALUES (p_product_id, p_to_warehouse_id, p_qty)
    ON DUPLICATE KEY UPDATE
        stored_quantity = stored_quantity + p_qty;

    COMMIT;
END //

-- ----------------------------------------------------------------------------
-- 5. Stored Procedure: Place a New Order & Create Pending Shipment
-- ----------------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_place_order_and_shipment //
CREATE PROCEDURE sp_place_order_and_shipment(
    IN p_customer_id INT,
    IN p_warehouse_id INT,
    IN p_total_amount DECIMAL(12, 2)
)
BEGIN
    DECLARE v_new_order_id INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    INSERT INTO orders (customer_id, order_date, delivery_date, total_amount)
    VALUES (p_customer_id, CURDATE(), NULL, p_total_amount);

    SET v_new_order_id = LAST_INSERT_ID();

    INSERT INTO shipment (order_id, warehouse_id, shipment_date, status)
    VALUES (v_new_order_id, p_warehouse_id, CURDATE(), 'PENDING');

    COMMIT;
END //

DELIMITER ;


-- >>> SECTION: 05_queries_analytics.sql <<<

-- ============================================================================
-- Warehouse Management System (WMS) - DML, Queries, Joins, Subqueries & Transactions
-- Target RDBMS: MySQL 8.0+ (MySQL Workbench)
-- Prerequisite: Run scripts 01 through 04 first
-- ============================================================================

USE warehouse_management_db;

-- ----------------------------------------------------------------------------
-- 1. INSERT, UPDATE, DELETE Operations (DML)
-- ----------------------------------------------------------------------------
-- INSERT: Add a temporary customer and order
INSERT INTO customer (name, address, phone_num)
VALUES ('Temp Logistics LLC', '999 Harbor Way, Seattle, WA', '+1-206-555-0199');

-- UPDATE: Update the customer's address
UPDATE customer
SET address = '1000 Harbor Way, Suite 200, Seattle, WA'
WHERE phone_num = '+1-206-555-0199';

-- DELETE: Remove the temporary customer
DELETE FROM customer
WHERE phone_num = '+1-206-555-0199';

-- ----------------------------------------------------------------------------
-- 2. SELECT Queries (Views & Aggregations)
-- ----------------------------------------------------------------------------
SELECT * FROM vw_product_supplier_catalog;
SELECT * FROM vw_warehouse_utilization;
SELECT * FROM vw_product_warehouse_stock;
SELECT * FROM vw_order_shipment_tracking;
SELECT * FROM vw_low_stock_products;

-- Total Inventory Value by Category
SELECT
    category,
    COUNT(*) AS product_count,
    SUM(quantity) AS total_units,
    ROUND(SUM(price * quantity), 2) AS category_stock_value
FROM product
GROUP BY category
ORDER BY category_stock_value DESC;

-- ----------------------------------------------------------------------------
-- 3. JOINS (INNER JOIN, LEFT JOIN, Multi-Table JOIN)
-- ----------------------------------------------------------------------------
-- 3A. INNER JOIN: Products with their Supplier and Warehouse storage details
SELECT
    p.product_id,
    p.name AS product_name,
    s.s_name AS supplier_name,
    w.location AS warehouse_location,
    si.stored_quantity
FROM product p
INNER JOIN supplier s ON p.supplier_id = s.supplier_id
INNER JOIN stored_in si ON p.product_id = si.product_id
INNER JOIN warehouse w ON si.warehouse_id = w.warehouse_id
ORDER BY p.product_id, w.warehouse_id;

-- 3B. LEFT JOIN: All Customers and their total order count & spend
SELECT
    c.customer_id,
    c.name AS customer_name,
    COUNT(o.order_id) AS total_orders,
    ROUND(COALESCE(SUM(o.total_amount), 0), 2) AS total_spent
FROM customer c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.name
ORDER BY total_spent DESC;

-- ----------------------------------------------------------------------------
-- 4. SUBQUERIES (Scalar, IN, EXISTS, Correlated)
-- ----------------------------------------------------------------------------
-- 4A. Scalar Subquery: Products priced above the catalog average
SELECT
    product_id,
    name,
    category,
    price,
    (SELECT ROUND(AVG(price), 2) FROM product) AS avg_price
FROM product
WHERE price > (SELECT AVG(price) FROM product)
ORDER BY price DESC;

-- 4B. IN Subquery: Customers who have placed orders above $500
SELECT customer_id, name, address, phone_num
FROM customer
WHERE customer_id IN (
    SELECT DISTINCT customer_id
    FROM orders
    WHERE total_amount > 500.00
);

-- 4C. EXISTS Subquery: Warehouses currently handling at least one shipment
SELECT warehouse_id, location, capacity
FROM warehouse w
WHERE EXISTS (
    SELECT 1
    FROM shipment sh
    WHERE sh.warehouse_id = w.warehouse_id
);

-- 4D. Correlated Subquery: Each supplier and the number of products they supply
SELECT
    s.supplier_id,
    s.s_name,
    (SELECT COUNT(*) FROM product p WHERE p.supplier_id = s.supplier_id) AS products_supplied
FROM supplier s
ORDER BY products_supplied DESC;

-- ----------------------------------------------------------------------------
-- 5. TRANSACTIONS Demo (START TRANSACTION, SAVEPOINT, ROLLBACK, COMMIT)
-- ----------------------------------------------------------------------------
START TRANSACTION;

-- Step 1: Increase stored quantity of Product 1 in Warehouse 1
UPDATE stored_in
SET stored_quantity = stored_quantity + 10
WHERE product_id = 1 AND warehouse_id = 1;

SAVEPOINT after_restock;

-- Step 2: Simulate an accidental update, then roll back to savepoint
UPDATE stored_in
SET stored_quantity = 99999
WHERE product_id = 1 AND warehouse_id = 1;

ROLLBACK TO SAVEPOINT after_restock;

-- Roll back demo transaction so seed data stays unchanged (use COMMIT to persist)
ROLLBACK;

-- ----------------------------------------------------------------------------
-- 6. Test Stored Procedures (Uncomment to execute in MySQL Workbench)
-- ----------------------------------------------------------------------------
-- CALL sp_restock_product(2, 1, 20);
-- CALL sp_transfer_between_warehouses(1, 1, 3, 15);
-- CALL sp_place_order_and_shipment(1, 1, 350.00);

