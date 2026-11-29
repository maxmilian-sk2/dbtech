\set ON_ERROR_STOP on
\encoding UTF8

CREATE SCHEMA IF NOT EXISTS silver;

CREATE OR REPLACE VIEW silver.stg_categories AS
SELECT categories.categoryid AS category_id,
       TRIM(categories.categoryname) AS category_name,
       TRIM(categories.description) AS description
FROM bronze.categories;

CREATE OR REPLACE VIEW silver.stg_customers AS
SELECT customers.customerid AS customer_id,
       TRIM(customers.customername) AS customer_name,
       TRIM(customers.contactname) AS contact_name,
       TRIM(customers.address) AS address,
       TRIM(customers.city) AS city,
       NULLIF(TRIM(customers.postalcode), '') AS postal_code,
       TRIM(customers.country) AS country
FROM bronze.customers;

CREATE OR REPLACE VIEW silver.stg_employees AS
SELECT employees.employeeid AS employee_id,
       TRIM(employees.lastname) AS last_name,
       TRIM(employees.firstname) AS first_name,
       employees.birthdate AS birth_date,
       TRIM(employees.photo) AS photo,
       TRIM(employees.notes) AS notes
FROM bronze.employees;

CREATE OR REPLACE VIEW silver.stg_order_details AS
SELECT orderdetails.orderdetailid AS order_detail_id,
       orderdetails.orderid AS order_id,
       orderdetails.productid AS product_id,
       orderdetails.quantity AS quantity
FROM bronze.orderdetails;

CREATE OR REPLACE VIEW silver.stg_orders AS
SELECT orders.orderid AS order_id,
       orders.customerid AS customer_id,
       orders.employeeid AS employee_id,
       orders.orderdate AS order_date,
       orders.shipperid AS shipper_id
FROM bronze.orders;

CREATE OR REPLACE VIEW silver.stg_products AS
SELECT products.productid AS product_id,
       TRIM(products.productname) AS product_name,
       products.supplierid AS supplier_id,
       products.categoryid AS category_id,
       TRIM(products.unit) AS unit,
       products.price AS price
FROM bronze.products;

CREATE OR REPLACE VIEW silver.stg_shippers AS
SELECT shippers.shipperid AS shipper_id,
       TRIM(shippers.shippername) AS shipper_name,
       TRIM(shippers.phone) AS phone
FROM bronze.shippers;

CREATE OR REPLACE VIEW silver.stg_suppliers AS
SELECT suppliers.supplierid AS supplier_id,
       TRIM(suppliers.suppliername) AS supplier_name,
       TRIM(suppliers.contactname) AS contact_name,
       TRIM(suppliers.address) AS address,
       TRIM(suppliers.city) AS city,
       NULLIF(TRIM(suppliers.postalcode), '') AS postal_code,
       TRIM(suppliers.country) AS country,
       TRIM(suppliers.phone) AS phone
FROM bronze.suppliers;
