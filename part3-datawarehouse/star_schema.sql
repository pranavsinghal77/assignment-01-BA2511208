-- ============================================================
-- Part 3.1 — Star Schema Design for retail_transactions.csv
-- Student: Pranav Singhal | Student ID: BA2511208
-- ============================================================
-- ETL Cleaning applied:
--   1. Date formats standardized to YYYY-MM-DD
--   2. NULL store_city values inferred from store_name
--   3. Category casing normalized; 'Groceries' and 'Grocery' unified to 'Grocery'
--      'electronics' → 'Electronics'
-- ============================================================

-- Drop in reverse dependency order
DROP TABLE IF EXISTS fact_sales;
DROP TABLE IF EXISTS dim_date;
DROP TABLE IF EXISTS dim_store;
DROP TABLE IF EXISTS dim_product;

-- ============================================================
-- DIMENSION: dim_date
-- Supports time-based slicing: daily, monthly, quarterly, yearly
-- ============================================================
CREATE TABLE dim_date (
    date_id     INT         NOT NULL,   -- Surrogate key (YYYYMMDD format e.g. 20230829)
    full_date   DATE        NOT NULL,
    day_of_month TINYINT    NOT NULL,
    month_num   TINYINT     NOT NULL,
    month_name  VARCHAR(15) NOT NULL,
    quarter     TINYINT     NOT NULL,
    year        SMALLINT    NOT NULL,
    CONSTRAINT pk_dim_date PRIMARY KEY (date_id)
);

-- ============================================================
-- DIMENSION: dim_store
-- ============================================================
CREATE TABLE dim_store (
    store_id    INT          NOT NULL AUTO_INCREMENT,
    store_name  VARCHAR(100) NOT NULL,
    store_city  VARCHAR(50)  NOT NULL,
    CONSTRAINT pk_dim_store PRIMARY KEY (store_id)
);

-- ============================================================
-- DIMENSION: dim_product
-- ============================================================
CREATE TABLE dim_product (
    product_id   INT          NOT NULL AUTO_INCREMENT,
    product_name VARCHAR(100) NOT NULL,
    category     VARCHAR(50)  NOT NULL,
    unit_price   DECIMAL(10, 2) NOT NULL,
    CONSTRAINT pk_dim_product PRIMARY KEY (product_id)
);

-- ============================================================
-- FACT TABLE: fact_sales
-- Measures: units_sold, unit_price (at time of sale), total_revenue
-- ============================================================
CREATE TABLE fact_sales (
    sale_id          INT            NOT NULL AUTO_INCREMENT,
    transaction_id   VARCHAR(10)    NOT NULL,
    date_id          INT            NOT NULL,
    store_id         INT            NOT NULL,
    product_id       INT            NOT NULL,
    units_sold       INT            NOT NULL,
    unit_price       DECIMAL(10, 2) NOT NULL,
    total_revenue    DECIMAL(14, 2) NOT NULL,
    CONSTRAINT pk_fact_sales PRIMARY KEY (sale_id),
    CONSTRAINT fk_fs_date    FOREIGN KEY (date_id)    REFERENCES dim_date(date_id),
    CONSTRAINT fk_fs_store   FOREIGN KEY (store_id)   REFERENCES dim_store(store_id),
    CONSTRAINT fk_fs_product FOREIGN KEY (product_id) REFERENCES dim_product(product_id)
);

-- ============================================================
-- INSERT: dim_date (dates appearing in first 10 fact rows)
-- ============================================================
INSERT INTO dim_date (date_id, full_date, day_of_month, month_num, month_name, quarter, year) VALUES
(20230829, '2023-08-29', 29,  8, 'August',    3, 2023),
(20231212, '2023-12-12', 12, 12, 'December',  4, 2023),
(20230205, '2023-02-05',  5,  2, 'February',  1, 2023),
(20230220, '2023-02-20', 20,  2, 'February',  1, 2023),
(20230115, '2023-01-15', 15,  1, 'January',   1, 2023),
(20230809, '2023-08-09',  9,  8, 'August',    3, 2023),
(20230331, '2023-03-31', 31,  3, 'March',     1, 2023),
(20231026, '2023-10-26', 26, 10, 'October',   4, 2023),
(20231208, '2023-12-08',  8, 12, 'December',  4, 2023),
(20230815, '2023-08-15', 15,  8, 'August',    3, 2023),
(20230604, '2023-06-04',  4,  6, 'June',      2, 2023),
(20231020, '2023-10-20', 20, 10, 'October',   4, 2023);

-- ============================================================
-- INSERT: dim_store (5 unique stores — NULL cities inferred from name)
-- ============================================================
INSERT INTO dim_store (store_id, store_name, store_city) VALUES
(1, 'Chennai Anna',    'Chennai'),
(2, 'Bangalore MG',   'Bangalore'),
(3, 'Pune FC Road',   'Pune'),
(4, 'Delhi South',    'Delhi'),
(5, 'Mumbai Central', 'Mumbai');

-- ============================================================
-- INSERT: dim_product (16 unique products — category standardized)
-- ============================================================
INSERT INTO dim_product (product_id, product_name, category, unit_price) VALUES
(1,  'Speaker',     'Electronics',  49262.78),
(2,  'Tablet',      'Electronics',  23226.12),
(3,  'Phone',       'Electronics',  48703.39),
(4,  'Smartwatch',  'Electronics',  58851.01),
(5,  'Atta 10kg',   'Grocery',      52464.00),
(6,  'Jeans',       'Clothing',      2317.47),
(7,  'Biscuits',    'Grocery',      27469.99),
(8,  'Jacket',      'Clothing',     30187.24),
(9,  'Laptop',      'Electronics',  42343.15),
(10, 'Milk 1L',     'Grocery',      43374.39),
(11, 'Saree',       'Clothing',     35451.81),
(12, 'Headphones',  'Electronics',  39854.96),
(13, 'Pulses 1kg',  'Grocery',      31604.47),
(14, 'T-Shirt',     'Clothing',     29770.19),
(15, 'Rice 5kg',    'Grocery',      52195.05),
(16, 'Oil 1L',      'Grocery',      26500.00);

-- ============================================================
-- INSERT: fact_sales (12 rows — cleaned from retail_transactions.csv)
-- Raw dates normalized; NULL cities resolved; categories standardized
-- ============================================================
INSERT INTO fact_sales (transaction_id, date_id, store_id, product_id, units_sold, unit_price, total_revenue) VALUES
('TXN5000', 20230829, 1,  1,   3, 49262.78,  147788.34),  -- Speaker, Chennai Anna
('TXN5001', 20231212, 1,  2,  11, 23226.12,  255487.32),  -- Tablet,  Chennai Anna (date: 12-12-2023 → 2023-12-12)
('TXN5002', 20230205, 1,  3,  20, 48703.39,  974067.80),  -- Phone,   Chennai Anna
('TXN5003', 20230220, 4,  2,  14, 23226.12,  325165.68),  -- Tablet,  Delhi South (date: 20-02-2023 → 2023-02-20)
('TXN5004', 20230115, 1,  4,  10, 58851.01,  588510.10),  -- Smartwatch, Chennai Anna
('TXN5005', 20230809, 2,  5,  12, 52464.00,  629568.00),  -- Atta 10kg, Bangalore MG
('TXN5006', 20230331, 3,  4,   6, 58851.01,  353106.06),  -- Smartwatch, Pune FC Road
('TXN5007', 20231026, 3,  6,  16,  2317.47,   37079.52),  -- Jeans,   Pune FC Road (date: 26-10-2023 → 2023-10-26)
('TXN5008', 20231208, 2,  7,   9, 27469.99,  247229.91),  -- Biscuits, Bangalore MG
('TXN5009', 20230815, 2,  4,   3, 58851.01,  176553.03),  -- Smartwatch, Bangalore MG (date: 15/08/2023 → 2023-08-15)
('TXN5010', 20230604, 1,  8,  15, 30187.24,  452808.60),  -- Jacket,  Chennai Anna
('TXN5011', 20231020, 5,  6,  13,  2317.47,   30127.11);  -- Jeans,   Mumbai Central (date: 20/10/2023 → 2023-10-20)
