-- =========================================================
-- Sanubari Coffee — PostgreSQL 18 Database Schema & Seed
-- =========================================================

-- 1. Core Tables (DDL)
CREATE TABLE IF NOT EXISTS Employee (
    employee_id       CHAR(6) PRIMARY KEY,
    employee_name     VARCHAR(50) NOT NULL,
    employee_gender   VARCHAR(10) NOT NULL,
    employee_role     VARCHAR(50) NOT NULL,
    employee_email    VARCHAR(50) NOT NULL,
    employee_phone    VARCHAR(50) NOT NULL,
    employee_password VARCHAR(100) NOT NULL,

    CONSTRAINT chk_employee_id    CHECK (employee_id ~ '^EM[0-9]{4}$'),
    CONSTRAINT chk_employee_email CHECK (employee_email ~ '.*@gmail\.com$'),
    CONSTRAINT chk_phone_number   CHECK (employee_phone ~ '^\+?[0-9\s\-]{8,20}$')
);

CREATE TABLE IF NOT EXISTS Customer (
    customer_id       CHAR(6) PRIMARY KEY,
    customer_name     VARCHAR(50) NOT NULL,
    customer_phone    VARCHAR(20) NOT NULL,
    customer_email    VARCHAR(100) NOT NULL,
    customer_password VARCHAR(20) NOT NULL,

    CONSTRAINT chk_customer_id    CHECK (customer_id ~ '^CU[0-9]{4}$'),
    CONSTRAINT chk_customer_phone CHECK (customer_phone ~ '^\+?[0-9\s\-]{8,20}$')
);

CREATE TABLE IF NOT EXISTS Product (
    product_id    CHAR(6) PRIMARY KEY,
    product_name  VARCHAR(50) NOT NULL,
    product_price INT NOT NULL,
    product_type  VARCHAR(20) NOT NULL DEFAULT 'Coffee',
    product_image TEXT,

    CONSTRAINT chk_product_id    CHECK (product_id ~ '^PR[0-9]{4}$'),
    CONSTRAINT chk_product_price CHECK (product_price > 0),
    CONSTRAINT chk_product_type  CHECK (product_type IN ('Coffee', 'Non-Coffee', 'Snack'))
);

CREATE TABLE IF NOT EXISTS Category (
    category_id   CHAR(6) PRIMARY KEY,
    category_name VARCHAR(50) NOT NULL,

    CONSTRAINT chk_category_id CHECK (category_id ~ '^CA[0-9]{4}$')
);

CREATE TABLE IF NOT EXISTS Supplier (
    supplier_id      CHAR(6) PRIMARY KEY,
    supplier_name    VARCHAR(50) NOT NULL,
    supplier_phone   VARCHAR(50) NOT NULL,
    supplier_address VARCHAR(50) NOT NULL,
    supplier_status  VARCHAR(50) NOT NULL,

    CONSTRAINT chk_supplier_id CHECK (supplier_id ~ '^SU[0-9]{4}$')
);

CREATE TABLE IF NOT EXISTS ingredientStock (
    ingredient_id   CHAR(6) PRIMARY KEY,
    supplier_id     CHAR(6) NOT NULL,
    category_id     CHAR(6) NOT NULL,
    ingredient_name VARCHAR(50) NOT NULL,
    unit            VARCHAR(20) NOT NULL,
    stock_qty       DECIMAL(10, 2) NOT NULL DEFAULT 0.00,

    CONSTRAINT fk_ingredient_supplier FOREIGN KEY (supplier_id) REFERENCES Supplier(supplier_id) ON DELETE RESTRICT,
    CONSTRAINT fk_ingredient_category FOREIGN KEY (category_id) REFERENCES Category(category_id) ON DELETE RESTRICT,
    CONSTRAINT chk_ingredient_id      CHECK (ingredient_id ~ '^IN[0-9]{4}$'),
    CONSTRAINT chk_positive_stock     CHECK (stock_qty >= 0)
);

CREATE TABLE IF NOT EXISTS Recipe (
    product_id    CHAR(6) NOT NULL,
    ingredient_id CHAR(6) NOT NULL,
    quantity_used DECIMAL(10, 2) NOT NULL,
    unit          VARCHAR(20) NOT NULL,

    PRIMARY KEY (product_id, ingredient_id),
    CONSTRAINT fk_recipe_product     FOREIGN KEY (product_id)    REFERENCES Product(product_id) ON DELETE CASCADE,
    CONSTRAINT fk_recipe_ingredient  FOREIGN KEY (ingredient_id) REFERENCES ingredientStock(ingredient_id) ON DELETE RESTRICT,
    CONSTRAINT chk_positive_quantity CHECK (quantity_used > 0)
);

CREATE TABLE IF NOT EXISTS CustomerOrder (
    order_id     CHAR(6) PRIMARY KEY,
    customer_id  CHAR(6) NOT NULL,
    employee_id  CHAR(6),
    product_id   CHAR(6) NOT NULL,
    total        INT NOT NULL,
    order_date   DATE NOT NULL DEFAULT CURRENT_DATE,
    order_status VARCHAR(20) NOT NULL,

    CONSTRAINT fk_order_customer FOREIGN KEY (customer_id) REFERENCES Customer(customer_id) ON DELETE CASCADE,
    CONSTRAINT fk_order_employee FOREIGN KEY (employee_id) REFERENCES Employee(employee_id) ON DELETE SET NULL,
    CONSTRAINT fk_order_product  FOREIGN KEY (product_id)  REFERENCES Product(product_id)  ON DELETE RESTRICT,
    CONSTRAINT chk_order_id      CHECK (order_id ~ '^OR[0-9]{4}$')
);

CREATE TABLE IF NOT EXISTS OrderItem (
    order_item_id SERIAL PRIMARY KEY,
    order_id      CHAR(6) NOT NULL REFERENCES CustomerOrder(order_id) ON DELETE CASCADE,
    product_id    CHAR(6) NOT NULL REFERENCES Product(product_id) ON DELETE RESTRICT,
    quantity      INT NOT NULL CHECK (quantity > 0),
    unit_price    INT NOT NULL CHECK (unit_price > 0),
    notes         VARCHAR(120) DEFAULT 'Iced • Regular Ice • Fresh Milk'
);

CREATE TABLE IF NOT EXISTS Payment (
    payment_id     CHAR(6) PRIMARY KEY,
    order_id       CHAR(6) NOT NULL,
    payment_method VARCHAR(50) NOT NULL,
    amount         INT NOT NULL,
    payment_status VARCHAR(20) NOT NULL,
    payment_date   DATE NOT NULL DEFAULT CURRENT_DATE,

    CONSTRAINT fk_customer_order FOREIGN KEY (order_id) REFERENCES CustomerOrder(order_id) ON DELETE CASCADE,
    CONSTRAINT chk_payment_id    CHECK (payment_id ~ '^PY[0-9]{4}$')
);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_customerorder_customer ON CustomerOrder (customer_id);
CREATE INDEX IF NOT EXISTS idx_orderitem_order        ON OrderItem (order_id);
CREATE INDEX IF NOT EXISTS idx_payment_order          ON Payment (order_id);

-- =========================================================
-- 2. Seed Data (DML — Parent Tables Before Child Tables)
-- =========================================================
INSERT INTO Employee (employee_id, employee_name, employee_gender, employee_role, employee_email, employee_phone, employee_password)
VALUES
    ('EM0001', 'Danny', 'Female', 'Manager', 'danny@gmail.com', '+627890909867', 'danny123'),
    ('EM0002', 'Robb',  'Male',   'Barista', 'robb@gmail.com',  '+628767876787', 'robb123'),
    ('EM0003', 'Jon',   'Male',   'Chef',    'jon@gmail.com',   '+628196789783', 'jon123'),
    ('EM0004', 'Jaime', 'Male',   'Barista', 'jaime@gmail.com', '+626787678767', 'jaime123')
ON CONFLICT (employee_id) DO UPDATE
    SET employee_email    = EXCLUDED.employee_email,
        employee_password = COALESCE(Employee.employee_password, EXCLUDED.employee_password);

INSERT INTO Customer (customer_id, customer_name, customer_phone, customer_email, customer_password)
VALUES
    ('CU0001', 'Hal',     '+628142814281', 'hal@gmail.com',     'hal123'),
    ('CU0002', 'Stewart', '+620148739840', 'stewart@gmail.com', 'stewart123'),
    ('CU0003', 'Clark',   '+628174920394', 'clark@gmail.com',   'clark123'),
    ('CU0004', 'Selena',  '+629900182736', 'selena@gmail.com',  'selena123')
ON CONFLICT (customer_id) DO UPDATE
    SET customer_email    = EXCLUDED.customer_email,
        customer_password = COALESCE(Customer.customer_password, EXCLUDED.customer_password);

INSERT INTO Product (product_id, product_name, product_price, product_type)
VALUES
    ('PR0001', 'Matcha Latte',     35000, 'Non-Coffee'),
    ('PR0002', 'Americano',        28000, 'Coffee'),
    ('PR0003', 'Cappucino',        30000, 'Coffee'),
    ('PR0004', 'Biscoffe',         35000, 'Coffee'),
    ('PR0005', 'Iced Chocolate',   20000, 'Non-Coffee'),
    ('PR0006', 'Lychee Tea',       20000, 'Non-Coffee'),
    ('PR0007', 'Fried Onion Ring', 20000, 'Snack'),
    ('PR0008', 'Tahu Cabe Garam',  20000, 'Snack'),
    ('PR0009', 'Tempe Malangan',   20000, 'Snack'),
    ('PR0010', 'Caramel Latte',    30000, 'Coffee')
ON CONFLICT (product_id) DO UPDATE
    SET product_price = EXCLUDED.product_price,
        product_type  = EXCLUDED.product_type;

INSERT INTO Category (category_id, category_name)
VALUES
    ('CA0001', 'Dairy & Milk'),
    ('CA0002', 'Coffee Beans'),
    ('CA0003', 'Syrups & Flavors'),
    ('CA0004', 'Tea & Powders')
ON CONFLICT (category_id) DO NOTHING;

INSERT INTO Supplier (supplier_id, supplier_name, supplier_phone, supplier_address, supplier_status)
VALUES
    ('SU0001', 'KOPEN',         '+628111111111', 'Jl. Tumpang Jawa Tengah',      'Active'),
    ('SU0002', 'DIAMONDfair',   '+628222222222', 'Jl. Hanoman Jawa Timur',       'Active'),
    ('SU0003', 'Matchasii',     '+628333333333', 'Jl. Cipunegara Jawa Timur',    'Active'),
    ('SU0004', 'ES TUBE ATLAS', '+628444444444', 'Jl. Simpang Janti Jawa Timur', 'Active')
ON CONFLICT (supplier_id) DO NOTHING;

INSERT INTO ingredientStock (ingredient_id, supplier_id, category_id, ingredient_name, unit, stock_qty)
VALUES
    ('IN0001', 'SU0001', 'CA0001', 'Diamond Fresh Whole Milk', 'ml',    20000.00),
    ('IN0002', 'SU0002', 'CA0002', 'Arabica Espresso Beans',   'grams', 10000.00),
    ('IN0003', 'SU0003', 'CA0004', 'Matcha Powder',            'grams',  3000.00),
    ('IN0004', 'SU0001', 'CA0001', 'Oat Milk',                 'ml',    20000.00)
ON CONFLICT (ingredient_id) DO NOTHING;

INSERT INTO Recipe (product_id, ingredient_id, quantity_used, unit)
VALUES
    ('PR0001', 'IN0003',  10.00, 'grams'),
    ('PR0001', 'IN0001', 200.00, 'ml'),
    ('PR0002', 'IN0002',  18.00, 'grams'),
    ('PR0003', 'IN0002',  18.00, 'grams'),
    ('PR0003', 'IN0001', 150.00, 'ml'),
    ('PR0004', 'IN0002',  18.00, 'grams'),
    ('PR0004', 'IN0001', 150.00, 'ml'),
    ('PR0010', 'IN0002',  18.00, 'grams'),
    ('PR0010', 'IN0001', 200.00, 'ml')
ON CONFLICT (product_id, ingredient_id) DO NOTHING;

INSERT INTO CustomerOrder (order_id, customer_id, employee_id, product_id, total, order_date, order_status)
VALUES
    ('OR0001', 'CU0001', 'EM0001', 'PR0001', 38500, '2026-10-01', 'Completed'),
    ('OR0002', 'CU0002', 'EM0002', 'PR0001', 38500, '2026-10-01', 'Completed'),
    ('OR0003', 'CU0003', 'EM0003', 'PR0003', 32000, '2026-10-02', 'Pending'),
    ('OR0004', 'CU0001', 'EM0001', 'PR0002', 30800, '2026-10-02', 'Completed')
ON CONFLICT (order_id) DO NOTHING;

INSERT INTO OrderItem (order_item_id, order_id, product_id, quantity, unit_price, notes)
VALUES
    (1, 'OR0001', 'PR0001', 1, 35000, 'Iced • Regular Ice • Fresh Milk'),
    (2, 'OR0002', 'PR0001', 1, 35000, 'Iced • Less Ice • Oat Milk'),
    (3, 'OR0003', 'PR0003', 1, 30000, 'Iced • Regular Ice • Fresh Milk'),
    (4, 'OR0004', 'PR0002', 1, 28000, 'Hot • Fresh Milk')
ON CONFLICT (order_item_id) DO NOTHING;

SELECT setval(
    pg_get_serial_sequence('orderitem', 'order_item_id'),
    COALESCE((SELECT MAX(order_item_id) FROM OrderItem), 1)
);

INSERT INTO Payment (payment_id, order_id, payment_method, amount, payment_status, payment_date)
VALUES
    ('PY0001', 'OR0001', 'Bank Transfer', 38500, 'Pending', '2026-10-01'),
    ('PY0002', 'OR0002', 'Cash',          38500, 'Paid',    '2026-10-01'),
    ('PY0003', 'OR0003', 'Credit Card',   32000, 'Paid',    '2026-10-02'),
    ('PY0004', 'OR0004', 'Cash',          30800, 'Paid',    '2026-10-02')
ON CONFLICT (payment_id) DO NOTHING;

-- =========================================================
-- 3. Trigger, Stored Procedure & Function
-- =========================================================

-- Trigger: Auto-deduct ingredient stock when an OrderItem is inserted
CREATE OR REPLACE FUNCTION deduct_ingredient_stock()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    UPDATE ingredientStock i
    SET stock_qty = GREATEST(0, i.stock_qty - (r.quantity_used * NEW.quantity))
    FROM Recipe r
    WHERE r.product_id = NEW.product_id
      AND r.ingredient_id = i.ingredient_id;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_deduct_stock_after_orderitem ON OrderItem;
CREATE TRIGGER trg_deduct_stock_after_orderitem
AFTER INSERT ON OrderItem
FOR EACH ROW
EXECUTE FUNCTION deduct_ingredient_stock();

-- Stored Procedure: Restock an ingredient safely
CREATE OR REPLACE PROCEDURE RestockIngredient(
    IN p_ingredient_id CHAR(6),
    IN p_add_qty       DECIMAL(10, 2)
)
LANGUAGE plpgsql
AS $$
BEGIN
    IF p_add_qty <= 0 THEN
        RAISE EXCEPTION 'Restock quantity must be greater than 0';
    END IF;

    UPDATE ingredientStock
    SET stock_qty = stock_qty + p_add_qty
    WHERE ingredient_id = p_ingredient_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Ingredient % not found', p_ingredient_id;
    END IF;
END;
$$;

-- Function: Get total non-cancelled spending for a customer
CREATE OR REPLACE FUNCTION GetCustomerTotalSpent(p_customer_id CHAR(6))
RETURNS INT
LANGUAGE plpgsql
AS $$
DECLARE
    v_total INT;
BEGIN
    SELECT COALESCE(SUM(total), 0)::INT
    INTO v_total
    FROM CustomerOrder
    WHERE customer_id = p_customer_id
      AND LOWER(order_status) <> 'cancelled';

    RETURN v_total;
END;
$$;

-- =========================================================
-- 4. Complex Query & Reporting Views
-- =========================================================

-- View 1: Full Order Details (4-Table Join — Order Queue & Customer History)
CREATE OR REPLACE VIEW vw_full_order_details AS
SELECT
    o.order_id,
    c.customer_name,
    c.customer_phone,
    p.product_name,
    o.total,
    o.order_date,
    o.order_status,
    pay.payment_method,
    pay.payment_status
FROM CustomerOrder o
JOIN Customer c     ON o.customer_id = c.customer_id
JOIN Product p      ON o.product_id  = p.product_id
LEFT JOIN Payment pay ON o.order_id  = pay.order_id
ORDER BY o.order_id DESC;

-- View 2: Customer Spending & Order Summary (Admin Reports)
CREATE OR REPLACE VIEW vw_customer_spending_summary AS
SELECT
    TRIM(c.customer_id) AS id,
    c.customer_name     AS name,
    c.customer_phone    AS phone,
    c.customer_email    AS email,
    COUNT(o.order_id)   AS order_count,
    COALESCE(SUM(o.total) FILTER (WHERE LOWER(o.order_status) <> 'cancelled'), 0) AS total_spent
FROM Customer c
LEFT JOIN CustomerOrder o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name, c.customer_phone, c.customer_email
ORDER BY total_spent DESC;

-- View 3: Aggregation — Revenue, units sold, average price, and highest price by product category
CREATE OR REPLACE VIEW vw_category_sales_summary AS
SELECT
    p.product_type,
    COUNT(DISTINCT o.order_id)        AS total_orders,
    SUM(oi.quantity)                  AS total_units_sold,
    SUM(oi.quantity * oi.unit_price)  AS total_revenue,
    ROUND(AVG(oi.unit_price), 0)      AS avg_unit_price,
    MAX(oi.unit_price)                AS highest_item_price
FROM Product p
JOIN OrderItem oi     ON p.product_id = oi.product_id
JOIN CustomerOrder o  ON o.order_id   = oi.order_id
WHERE LOWER(o.order_status) <> 'cancelled'
GROUP BY p.product_type
HAVING SUM(oi.quantity) >= 1
ORDER BY total_revenue DESC;

-- =========================================================
-- 5. App User Permissions
-- =========================================================
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'sanubari') THEN
        CREATE USER sanubari WITH PASSWORD 'sanubari123';
    END IF;
END $$;

GRANT USAGE ON SCHEMA public TO sanubari;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO sanubari;
GRANT USAGE, SELECT, UPDATE ON ALL SEQUENCES IN SCHEMA public TO sanubari;
