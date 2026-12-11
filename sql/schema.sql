-- Procure-to-Pay analytics: table definitions (MariaDB)
-- Run with: mysql procure_to_pay < schema.sql

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS payments, invoices, goods_receipts, po_items, purchase_orders,
                     products, categories, employees, department, vendors;
SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE vendors (
  vendor_id VARCHAR(10) PRIMARY KEY,
  vendor_name VARCHAR(100), vendor_type VARCHAR(50),
  city VARCHAR(50), state VARCHAR(50), country VARCHAR(50),
  contact_email VARCHAR(100), contact_phone VARCHAR(30),
  tax_identifier VARCHAR(30), payment_terms_days INT,
  onboarding_date DATE, vendor_status VARCHAR(20), risk_rating VARCHAR(20)
);

CREATE TABLE department (
  department_id VARCHAR(10) PRIMARY KEY,
  department_name VARCHAR(50), department_code VARCHAR(10),
  department_head VARCHAR(50), location_city VARCHAR(50),
  location_state VARCHAR(50), department_status VARCHAR(20),
  created_date DATE
);

CREATE TABLE employees (
  employee_id VARCHAR(10) PRIMARY KEY,
  first_name VARCHAR(50), last_name VARCHAR(50),
  department_id VARCHAR(10), job_title VARCHAR(60),
  location_city VARCHAR(50), employment_status VARCHAR(20),
  joining_date DATE,
  FOREIGN KEY (department_id) REFERENCES department(department_id)
);

CREATE TABLE categories (
  category_id VARCHAR(10) PRIMARY KEY,
  category_name VARCHAR(50), category_code VARCHAR(10),
  category_group VARCHAR(50), category_description VARCHAR(200),
  category_status VARCHAR(20)
);

CREATE TABLE products (
  product_id VARCHAR(12) PRIMARY KEY,
  product_name VARCHAR(100), category_id VARCHAR(10),
  unit_of_measure VARCHAR(20), estimated_unit_price DECIMAL(12,2),
  currency VARCHAR(5), product_status VARCHAR(20),
  product_description VARCHAR(200),
  FOREIGN KEY (category_id) REFERENCES categories(category_id)
);

CREATE TABLE purchase_orders (
  po_id VARCHAR(12) PRIMARY KEY,
  vendor_id VARCHAR(10), department_id VARCHAR(10),
  requested_by_employee_id VARCHAR(10), approved_by_employee_id VARCHAR(10),
  po_date DATE, required_delivery_date DATE,
  po_status VARCHAR(20), currency VARCHAR(5),
  delivery_city VARCHAR(50), delivery_state VARCHAR(50),
  FOREIGN KEY (vendor_id) REFERENCES vendors(vendor_id),
  FOREIGN KEY (department_id) REFERENCES department(department_id),
  FOREIGN KEY (requested_by_employee_id) REFERENCES employees(employee_id),
  FOREIGN KEY (approved_by_employee_id) REFERENCES employees(employee_id)
);

CREATE TABLE po_items (
  po_item_id VARCHAR(12) PRIMARY KEY,
  po_id VARCHAR(12), product_id VARCHAR(12),
  quantity_ordered INT, unit_price DECIMAL(12,2), line_total DECIMAL(14,2),
  FOREIGN KEY (po_id) REFERENCES purchase_orders(po_id),
  FOREIGN KEY (product_id) REFERENCES products(product_id)
);

CREATE TABLE goods_receipts (
  goods_receipt_id VARCHAR(12) PRIMARY KEY,
  po_item_id VARCHAR(12), received_date DATE,
  quantity_received INT, receipt_status VARCHAR(20),
  received_by_employee_id VARCHAR(10),
  FOREIGN KEY (po_item_id) REFERENCES po_items(po_item_id),
  FOREIGN KEY (received_by_employee_id) REFERENCES employees(employee_id)
);

CREATE TABLE invoices (
  invoice_id VARCHAR(12) PRIMARY KEY,
  po_id VARCHAR(12), invoice_number VARCHAR(20) UNIQUE,
  invoice_date DATE, due_date DATE, invoice_amount DECIMAL(14,2),
  currency VARCHAR(5), invoice_status VARCHAR(20),
  FOREIGN KEY (po_id) REFERENCES purchase_orders(po_id)
);

CREATE TABLE payments (
  payment_id VARCHAR(12) PRIMARY KEY,
  invoice_id VARCHAR(12), payment_date DATE,
  payment_amount DECIMAL(14,2), payment_method VARCHAR(20),
  payment_reference VARCHAR(30), payment_status VARCHAR(20),
  FOREIGN KEY (invoice_id) REFERENCES invoices(invoice_id)
);