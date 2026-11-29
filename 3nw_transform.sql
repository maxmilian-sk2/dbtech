\set ON_ERROR_STOP on
\encoding UTF8

CREATE SCHEMA IF NOT EXISTS gold;

CREATE TABLE IF NOT EXISTS gold.sdim_day (
    day_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    day INT,
    day_of_week VARCHAR(15)
);

CREATE TABLE IF NOT EXISTS gold.sdim_month (
    month_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    month INT,
    month_name VARCHAR(15)
);

CREATE TABLE IF NOT EXISTS gold.sdim_quarter (
    quarter_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    quarter INT,
    quarter_label VARCHAR(25)
);

CREATE TABLE IF NOT EXISTS gold.dim_date (
    date_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    year INT,
    order_date DATE,
    week INT,
    sdim_day_day_id INT NOT NULL REFERENCES gold.sdim_day (day_id),
    sdim_month_month_id INT NOT NULL REFERENCES gold.sdim_month (month_id),
    sdim_quarter_quarter_id INT NOT NULL REFERENCES gold.sdim_quarter (quarter_id)
);

CREATE TABLE IF NOT EXISTS gold.sdim_hour (
    hour_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    hour INT,
    hour_12 INT
);

CREATE TABLE IF NOT EXISTS gold.sdim_part_of_day (
    id_part_of_day INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    part_of_day VARCHAR(15)
);

CREATE TABLE IF NOT EXISTS gold.dim_time (
    time_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    minute INT,
    second INT,
    ampm VARCHAR(2),
    sdim_hour_hour_id INT NOT NULL REFERENCES gold.sdim_hour (hour_id),
    sdim_part_of_day_id_part_of_day INT NOT NULL REFERENCES gold.sdim_part_of_day (id_part_of_day)
);

CREATE TABLE IF NOT EXISTS gold.sdim_address (
    address_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    address VARCHAR(80),
    postal_code VARCHAR(10)
);

CREATE TABLE IF NOT EXISTS gold.sdim_city (
    city_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    city_name VARCHAR(45)
);

CREATE TABLE IF NOT EXISTS gold.sdim_country (
    country_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    country_name VARCHAR(45)
);

CREATE TABLE IF NOT EXISTS gold.dim_customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(50),
    sdim_address_address_id INT NOT NULL REFERENCES gold.sdim_address (address_id),
    sdim_city_city_id INT NOT NULL REFERENCES gold.sdim_city (city_id),
    sdim_country_country_id INT NOT NULL REFERENCES gold.sdim_country (country_id)
);

CREATE TABLE IF NOT EXISTS gold.dim_employees (
    employee_id INT PRIMARY KEY,
    last_name VARCHAR(15),
    birth_date TIMESTAMP,
    first_name VARCHAR(15)
);

CREATE TABLE IF NOT EXISTS gold.dim_shippers (
    shipper_id INT PRIMARY KEY,
    shipper_name VARCHAR(25)
);

CREATE TABLE IF NOT EXISTS gold.sdim_categories (
    category_id INT PRIMARY KEY,
    category_name VARCHAR(25)
);

CREATE TABLE IF NOT EXISTS gold.sdim_country_supplier (
    supplier_id INT PRIMARY KEY,
    country_name VARCHAR(45)
);

CREATE TABLE IF NOT EXISTS gold.sdim_city_supplier (
    supplier_id INT PRIMARY KEY,
    city_name VARCHAR(45)
);

CREATE TABLE IF NOT EXISTS gold.sdim_address_supplier (
    supplier_id INT PRIMARY KEY,
    address VARCHAR(80),
    postal_code VARCHAR(10)
);

CREATE TABLE IF NOT EXISTS gold.dim_product (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(50),
    unit VARCHAR(25),
    sdim_categories_category_id INT NOT NULL REFERENCES gold.sdim_categories (category_id),
    supplier_name VARCHAR(50),
    sdim_country_supplier_country_id INT NOT NULL REFERENCES gold.sdim_country_supplier (supplier_id),
    sdim_address_supplier_address_id INT NOT NULL REFERENCES gold.sdim_address_supplier (supplier_id),
    sdim_city_supplier_city_id INT NOT NULL REFERENCES gold.sdim_city_supplier (supplier_id)
);

CREATE TABLE IF NOT EXISTS gold.fact_orders (
    order_detail_id INT PRIMARY KEY,
    order_id INT NOT NULL,
    quantity INT,
    product_price DECIMAL(10,2),
    dim_date_date_id INT NOT NULL REFERENCES gold.dim_date (date_id),
    dim_shippers_shipper_id INT NOT NULL REFERENCES gold.dim_shippers (shipper_id),
    dim_employees_employee_id INT NOT NULL REFERENCES gold.dim_employees (employee_id),
    dim_customers_customer_id INT NOT NULL REFERENCES gold.dim_customers (customer_id),
    dim_product_product_id INT NOT NULL REFERENCES gold.dim_product (product_id),
    dim_time_time_id INT NOT NULL REFERENCES gold.dim_time (time_id)
);

CREATE INDEX IF NOT EXISTS idx_fact_orders_date_id ON gold.fact_orders (dim_date_date_id);
CREATE INDEX IF NOT EXISTS idx_fact_orders_shipper_id ON gold.fact_orders (dim_shippers_shipper_id);
CREATE INDEX IF NOT EXISTS idx_fact_orders_employee_id ON gold.fact_orders (dim_employees_employee_id);
CREATE INDEX IF NOT EXISTS idx_fact_orders_customer_id ON gold.fact_orders (dim_customers_customer_id);
CREATE INDEX IF NOT EXISTS idx_fact_orders_product_id ON gold.fact_orders (dim_product_product_id);
CREATE INDEX IF NOT EXISTS idx_fact_orders_time_id ON gold.fact_orders (dim_time_time_id);

BEGIN;

TRUNCATE gold.fact_orders,
gold.dim_date,
gold.sdim_day,
gold.sdim_month,
gold.sdim_quarter,
gold.dim_time,
gold.sdim_hour,
gold.sdim_part_of_day,
gold.dim_customers,
gold.sdim_address,
gold.sdim_city,
gold.sdim_country,
gold.dim_employees,
gold.dim_shippers,
gold.dim_product,
gold.sdim_categories,
gold.sdim_country_supplier,
gold.sdim_city_supplier,
gold.sdim_address_supplier
RESTART IDENTITY;

INSERT INTO gold.sdim_day (day, day_of_week)
SELECT gs.n AS day,
       TRIM(TO_CHAR(MAKE_DATE(2024, 1, gs.n), 'Day')) AS day_of_week
FROM GENERATE_SERIES(1, 7) AS gs(n)
ORDER BY gs.n ASC;

INSERT INTO gold.sdim_month (month, month_name)
SELECT gs.n AS month,
       TRIM(TO_CHAR(MAKE_DATE(2024, gs.n, 1), 'Month')) AS month_name
FROM GENERATE_SERIES(1, 12) AS gs(n)
ORDER BY gs.n ASC;

INSERT INTO gold.sdim_quarter (quarter, quarter_label)
SELECT gs.n AS quarter,
       'Q' || gs.n AS quarter_label
FROM GENERATE_SERIES(1, 4) AS gs(n)
ORDER BY gs.n ASC;

INSERT INTO gold.dim_date (year, order_date, week, sdim_day_day_id, sdim_month_month_id, sdim_quarter_quarter_id)
SELECT EXTRACT(YEAR FROM gs.d)::INT AS year,
       gs.d::DATE AS order_date,
       EXTRACT(WEEK FROM gs.d)::INT AS week,
       sdim_day.day_id,
       sdim_month.month_id,
       sdim_quarter.quarter_id
FROM GENERATE_SERIES(
    (SELECT MIN(stg_orders.order_date)::DATE FROM silver.stg_orders),
    (SELECT MAX(stg_orders.order_date)::DATE FROM silver.stg_orders),
    INTERVAL '1 day'
) AS gs(d)
JOIN gold.sdim_day ON sdim_day.day = EXTRACT(ISODOW FROM gs.d)
JOIN gold.sdim_month ON sdim_month.month = EXTRACT(MONTH FROM gs.d)
JOIN gold.sdim_quarter ON sdim_quarter.quarter = EXTRACT(QUARTER FROM gs.d)
ORDER BY gs.d ASC;

INSERT INTO gold.sdim_hour (hour, hour_12)
SELECT gs.n AS hour,
       CASE WHEN gs.n % 12 = 0 THEN 12 ELSE gs.n % 12 END AS hour_12
FROM GENERATE_SERIES(0, 23) AS gs(n)
ORDER BY gs.n ASC;

INSERT INTO gold.sdim_part_of_day (part_of_day)
VALUES ('morning'), ('afternoon'), ('evening'), ('night');

INSERT INTO gold.dim_time (minute, second, ampm, sdim_hour_hour_id, sdim_part_of_day_id_part_of_day)
SELECT (gs.sec / 60) % 60 AS minute,
       gs.sec % 60 AS second,
       CASE WHEN gs.sec / 3600 < 12 THEN 'AM' ELSE 'PM' END AS ampm,
       sdim_hour.hour_id,
       sdim_part_of_day.id_part_of_day
FROM GENERATE_SERIES(0, 86399) AS gs(sec)
JOIN gold.sdim_hour ON sdim_hour.hour = gs.sec / 3600
JOIN gold.sdim_part_of_day ON sdim_part_of_day.part_of_day = CASE
    WHEN gs.sec / 3600 BETWEEN 5 AND 11 THEN 'morning'
    WHEN gs.sec / 3600 BETWEEN 12 AND 17 THEN 'afternoon'
    WHEN gs.sec / 3600 BETWEEN 18 AND 21 THEN 'evening'
    ELSE 'night'
END
ORDER BY gs.sec ASC;

INSERT INTO gold.sdim_address (address, postal_code)
SELECT DISTINCT stg_customers.address,
       stg_customers.postal_code
FROM silver.stg_customers
ORDER BY stg_customers.address ASC;

INSERT INTO gold.sdim_city (city_name)
SELECT DISTINCT stg_customers.city
FROM silver.stg_customers
ORDER BY stg_customers.city ASC;

INSERT INTO gold.sdim_country (country_name)
SELECT DISTINCT stg_customers.country
FROM silver.stg_customers
ORDER BY stg_customers.country ASC;

INSERT INTO gold.dim_customers (customer_id, customer_name, sdim_address_address_id, sdim_city_city_id, sdim_country_country_id)
SELECT stg_customers.customer_id,
       stg_customers.customer_name,
       sdim_address.address_id,
       sdim_city.city_id,
       sdim_country.country_id
FROM silver.stg_customers
JOIN gold.sdim_address ON sdim_address.address = stg_customers.address
    AND sdim_address.postal_code IS NOT DISTINCT FROM stg_customers.postal_code
JOIN gold.sdim_city ON sdim_city.city_name = stg_customers.city
JOIN gold.sdim_country ON sdim_country.country_name = stg_customers.country
ORDER BY stg_customers.customer_id ASC;

INSERT INTO gold.dim_employees (employee_id, last_name, birth_date, first_name)
SELECT stg_employees.employee_id,
       stg_employees.last_name,
       stg_employees.birth_date,
       stg_employees.first_name
FROM silver.stg_employees
ORDER BY stg_employees.employee_id ASC;

INSERT INTO gold.dim_shippers (shipper_id, shipper_name)
SELECT stg_shippers.shipper_id,
       stg_shippers.shipper_name
FROM silver.stg_shippers
ORDER BY stg_shippers.shipper_id ASC;

INSERT INTO gold.sdim_categories (category_id, category_name)
SELECT stg_categories.category_id,
       stg_categories.category_name
FROM silver.stg_categories
ORDER BY stg_categories.category_id ASC;

INSERT INTO gold.sdim_country_supplier (supplier_id, country_name)
SELECT stg_suppliers.supplier_id,
       stg_suppliers.country
FROM silver.stg_suppliers
ORDER BY stg_suppliers.supplier_id ASC;

INSERT INTO gold.sdim_city_supplier (supplier_id, city_name)
SELECT stg_suppliers.supplier_id,
       stg_suppliers.city
FROM silver.stg_suppliers
ORDER BY stg_suppliers.supplier_id ASC;

INSERT INTO gold.sdim_address_supplier (supplier_id, address, postal_code)
SELECT stg_suppliers.supplier_id,
       stg_suppliers.address,
       stg_suppliers.postal_code
FROM silver.stg_suppliers
ORDER BY stg_suppliers.supplier_id ASC;

INSERT INTO gold.dim_product (product_id, product_name, unit, sdim_categories_category_id, supplier_name, sdim_country_supplier_country_id, sdim_address_supplier_address_id, sdim_city_supplier_city_id)
SELECT stg_products.product_id,
       stg_products.product_name,
       stg_products.unit,
       stg_products.category_id,
       stg_suppliers.supplier_name,
       stg_suppliers.supplier_id,
       stg_suppliers.supplier_id,
       stg_suppliers.supplier_id
FROM silver.stg_products
JOIN silver.stg_suppliers ON stg_suppliers.supplier_id = stg_products.supplier_id
ORDER BY stg_products.product_id ASC;

INSERT INTO gold.fact_orders (order_detail_id, order_id, quantity, product_price, dim_date_date_id, dim_shippers_shipper_id, dim_employees_employee_id, dim_customers_customer_id, dim_product_product_id, dim_time_time_id)
SELECT stg_order_details.order_detail_id,
       stg_order_details.order_id,
       stg_order_details.quantity,
       stg_products.price,
       dim_date.date_id,
       stg_orders.shipper_id,
       stg_orders.employee_id,
       stg_orders.customer_id,
       stg_order_details.product_id,
       dim_time.time_id
FROM silver.stg_order_details
JOIN silver.stg_orders ON stg_orders.order_id = stg_order_details.order_id
JOIN silver.stg_products ON stg_products.product_id = stg_order_details.product_id
JOIN gold.dim_date ON dim_date.order_date = stg_orders.order_date::DATE
JOIN gold.sdim_hour ON sdim_hour.hour = EXTRACT(HOUR FROM stg_orders.order_date)
JOIN gold.dim_time ON dim_time.sdim_hour_hour_id = sdim_hour.hour_id
    AND dim_time.minute = EXTRACT(MINUTE FROM stg_orders.order_date)
    AND dim_time.second = EXTRACT(SECOND FROM stg_orders.order_date)
ORDER BY stg_order_details.order_detail_id ASC;

COMMIT;
