-- ============================================================
-- Part 1: 3NF Schema Design for orders_flat.csv
-- Student: Pranav Singhal | Student ID: BA2511208
-- ============================================================

-- Drop tables in reverse dependency order (for re-runnability)
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS sales_reps;

-- ============================================================
-- TABLE: customers
-- Eliminates: customer info repeated for every order row
-- ============================================================
CREATE TABLE customers (
    customer_id   VARCHAR(10)  NOT NULL,
    customer_name VARCHAR(100) NOT NULL,
    customer_email VARCHAR(100) NOT NULL,
    customer_city VARCHAR(50)  NOT NULL,
    CONSTRAINT pk_customers PRIMARY KEY (customer_id)
);

-- ============================================================
-- TABLE: products
-- Eliminates: product name/category/price repeated per order
-- ============================================================
CREATE TABLE products (
    product_id   VARCHAR(10)    NOT NULL,
    product_name VARCHAR(100)   NOT NULL,
    category     VARCHAR(50)    NOT NULL,
    unit_price   DECIMAL(10, 2) NOT NULL,
    CONSTRAINT pk_products PRIMARY KEY (product_id)
);

-- ============================================================
-- TABLE: sales_reps
-- Eliminates: rep name/email/office repeated per order
-- ============================================================
CREATE TABLE sales_reps (
    sales_rep_id    VARCHAR(10)  NOT NULL,
    sales_rep_name  VARCHAR(100) NOT NULL,
    sales_rep_email VARCHAR(100) NOT NULL,
    office_address  VARCHAR(200) NOT NULL,
    CONSTRAINT pk_sales_reps PRIMARY KEY (sales_rep_id)
);

-- ============================================================
-- TABLE: orders
-- Fact of a transaction: who ordered, handled by whom, when
-- ============================================================
CREATE TABLE orders (
    order_id     VARCHAR(10) NOT NULL,
    customer_id  VARCHAR(10) NOT NULL,
    sales_rep_id VARCHAR(10) NOT NULL,
    order_date   DATE        NOT NULL,
    CONSTRAINT pk_orders PRIMARY KEY (order_id),
    CONSTRAINT fk_orders_customer  FOREIGN KEY (customer_id)  REFERENCES customers(customer_id),
    CONSTRAINT fk_orders_sales_rep FOREIGN KEY (sales_rep_id) REFERENCES sales_reps(sales_rep_id)
);

-- ============================================================
-- TABLE: order_items
-- Line-item detail: what product, how many, at what price
-- Allows multi-product orders and preserves historical price
-- ============================================================
CREATE TABLE order_items (
    order_item_id INT            NOT NULL AUTO_INCREMENT,
    order_id      VARCHAR(10)    NOT NULL,
    product_id    VARCHAR(10)    NOT NULL,
    quantity      INT            NOT NULL,
    unit_price    DECIMAL(10, 2) NOT NULL,   -- price at time of order
    CONSTRAINT pk_order_items PRIMARY KEY (order_item_id),
    CONSTRAINT fk_oi_order   FOREIGN KEY (order_id)   REFERENCES orders(order_id),
    CONSTRAINT fk_oi_product FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- ============================================================
-- INSERT DATA: customers (8 rows from orders_flat.csv)
-- ============================================================
INSERT INTO customers (customer_id, customer_name, customer_email, customer_city) VALUES
('C001', 'Rohan Mehta',  'rohan@gmail.com',  'Mumbai'),
('C002', 'Priya Sharma', 'priya@gmail.com',  'Delhi'),
('C003', 'Amit Verma',   'amit@gmail.com',   'Bangalore'),
('C004', 'Sneha Iyer',   'sneha@gmail.com',  'Chennai'),
('C005', 'Vikram Singh', 'vikram@gmail.com', 'Mumbai'),
('C006', 'Neha Gupta',   'neha@gmail.com',   'Delhi'),
('C007', 'Arjun Nair',   'arjun@gmail.com',  'Bangalore'),
('C008', 'Kavya Rao',    'kavya@gmail.com',  'Hyderabad');

-- ============================================================
-- INSERT DATA: products (9 rows — P009 intentionally not ordered, for Q5)
-- ============================================================
INSERT INTO products (product_id, product_name, category, unit_price) VALUES
('P001', 'Laptop',        'Electronics', 55000.00),
('P002', 'Mouse',         'Electronics',   800.00),
('P003', 'Desk Chair',    'Furniture',    8500.00),
('P004', 'Notebook',      'Stationery',    120.00),
('P005', 'Headphones',    'Electronics',  3200.00),
('P006', 'Standing Desk', 'Furniture',   22000.00),
('P007', 'Pen Set',       'Stationery',    250.00),
('P008', 'Webcam',        'Electronics',  2100.00),
('P009', 'Printer',       'Electronics', 15000.00);  -- Never ordered: tests Q5

-- ============================================================
-- INSERT DATA: sales_reps (3 rows from orders_flat.csv)
-- ============================================================
INSERT INTO sales_reps (sales_rep_id, sales_rep_name, sales_rep_email, office_address) VALUES
('SR01', 'Deepak Joshi', 'deepak@corp.com', 'Mumbai HQ, Nariman Point, Mumbai - 400021'),
('SR02', 'Anita Desai',  'anita@corp.com',  'Delhi Office, Connaught Place, New Delhi - 110001'),
('SR03', 'Ravi Kumar',   'ravi@corp.com',   'South Zone, MG Road, Bangalore - 560001');

-- ============================================================
-- INSERT DATA: orders (10 rows from orders_flat.csv)
-- ============================================================
INSERT INTO orders (order_id, customer_id, sales_rep_id, order_date) VALUES
('ORD1027', 'C002', 'SR02', '2023-11-02'),
('ORD1114', 'C001', 'SR01', '2023-08-06'),
('ORD1153', 'C006', 'SR01', '2023-02-14'),
('ORD1002', 'C002', 'SR02', '2023-01-17'),
('ORD1118', 'C006', 'SR02', '2023-11-10'),
('ORD1132', 'C003', 'SR02', '2023-03-07'),
('ORD1037', 'C002', 'SR03', '2023-03-06'),
('ORD1075', 'C005', 'SR03', '2023-04-18'),
('ORD1083', 'C006', 'SR01', '2023-07-03'),
('ORD1091', 'C001', 'SR01', '2023-07-24');

-- ============================================================
-- INSERT DATA: order_items (10 rows covering the orders above)
-- ============================================================
INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
('ORD1027', 'P004', 4,   120.00),   -- Notebook x4
('ORD1114', 'P007', 2,   250.00),   -- Pen Set x2
('ORD1153', 'P007', 3,   250.00),   -- Pen Set x3
('ORD1002', 'P005', 1,  3200.00),   -- Headphones x1
('ORD1118', 'P007', 5,   250.00),   -- Pen Set x5
('ORD1132', 'P007', 5,   250.00),   -- Pen Set x5
('ORD1037', 'P007', 2,   250.00),   -- Pen Set x2
('ORD1075', 'P003', 3,  8500.00),   -- Desk Chair x3
('ORD1083', 'P007', 2,   250.00),   -- Pen Set x2
('ORD1091', 'P006', 3, 22000.00);   -- Standing Desk x3
