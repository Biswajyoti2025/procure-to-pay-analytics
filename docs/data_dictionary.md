# Data Dictionary

All data is synthetic. All monetary values are in INR. PO dates run from 2025-01-01 to 2025-12-31, invoice dates from 2025-01-08 to 2026-01-30 and payment dates from 2025-01-18 to 2026-04-01.

## 1. Source tables (10)

Tables are listed in load order. **PK** = primary key, **FK** = foreign key.

### vendors (100 rows)
| Column | Description |
|---|---|
| vendor_id (PK) | Unique vendor ID, e.g. VEN-0001 |
| vendor_name | Fictional vendor name |
| vendor_type | Distributor, Facilities Supplier, Logistics Provider, Manufacturer, Professional Services, Technology Service Provider |
| city, state, country | Vendor location (country is India for all) |
| contact_email, contact_phone | Synthetic contact details |
| tax_identifier | Synthetic tax ID |
| payment_terms_days | Agreed payment terms: 15, 30, 45 or 60 days |
| onboarding_date | Date the vendor was onboarded |
| vendor_status | Active, Inactive, Under Review |
| risk_rating | Low, Medium, High |

### department (8 rows)
| Column | Description |
|---|---|
| department_id (PK) | e.g. DEPT-001 |
| department_name, department_code | Name and short code |
| department_head | Head of department |
| location_city, location_state | Department location |
| department_status | Active or Inactive |
| created_date | Date the department was created |

### employees (150 rows)
| Column | Description |
|---|---|
| employee_id (PK) | e.g. EMP-0001 |
| first_name, last_name | Employee name |
| department_id (FK) | Links to department |
| job_title | Job title |
| location_city | Work location |
| employment_status | Active, Inactive or On Leave |
| joining_date | Date of joining |

### categories (10 rows)
| Column | Description |
|---|---|
| category_id (PK) | e.g. CAT-001 |
| category_name, category_code | Name and short code |
| category_group | Technology, Operations, Marketing, Corporate Services, Business Services |
| category_description | Plain-text description |
| category_status | Active |

### products (100 rows, file Products.csv)
| Column | Description |
|---|---|
| product_id (PK) | e.g. PROD-0001 |
| product_name | Product or service name |
| category_id (FK) | Links to categories |
| unit_of_measure | Unit, Month, Year, License, Shipment, Service, Project and others |
| estimated_unit_price | Price-list estimate per unit of measure |
| currency | INR |
| product_status | Active or Inactive |
| product_description | Plain-text description |

### purchase_orders (2,000 rows)
| Column | Description |
|---|---|
| po_id (PK) | e.g. PO-000001 |
| vendor_id (FK) | Links to vendors |
| department_id (FK) | Department that placed the order |
| requested_by_employee_id (FK) | Employee who requested it |
| approved_by_employee_id (FK) | Employee who approved it |
| po_date | Date the PO was created |
| required_delivery_date | Date goods were due |
| po_status | Draft, Pending Approval, Approved, Sent to Vendor, Partially Received, Fully Received, Closed, Cancelled |
| currency | INR |
| delivery_city, delivery_state | Delivery location |

### po_items (5,000 rows)
| Column | Description |
|---|---|
| po_item_id (PK) | e.g. POI-000001 |
| po_id (FK) | Links to purchase_orders |
| product_id (FK) | Links to products |
| quantity_ordered | Quantity ordered |
| unit_price | Price per unit on the PO |
| line_total | quantity_ordered x unit_price (verified: no mismatches) |

### goods_receipts (3,500 rows)
| Column | Description |
|---|---|
| goods_receipt_id (PK) | e.g. GR-000001 |
| po_item_id (FK) | PO line the goods belong to |
| received_date | Date goods arrived |
| quantity_received | Quantity received |
| receipt_status | Accepted (the only value present) |
| received_by_employee_id (FK) | Employee who received the goods |

### invoices (2,000 rows)
| Column | Description |
|---|---|
| invoice_id (PK) | e.g. INV-000001 |
| po_id (FK) | PO the invoice relates to (one invoice per PO) |
| invoice_number | Vendor invoice number, unique |
| invoice_date, due_date | Invoice date and payment due date |
| invoice_amount | Invoiced amount |
| currency | INR |
| invoice_status | Paid, Unpaid, Partially Paid, Disputed |

### payments (1,800 rows)
| Column | Description |
|---|---|
| payment_id (PK) | e.g. PAY-000001 |
| invoice_id (FK) | Invoice being paid |
| payment_date | Date of payment |
| payment_amount | Amount paid |
| payment_method | Bank Transfer, IMPS, NEFT, RTGS, UPI |
| payment_reference | Synthetic reference |
| payment_status | Completed (the only value present) |

## 2. SQL views (3)

| View | One row per | Adds to the source data |
|---|---|---|
| vw_po_lines | PO line item | Vendor, department, product and category details; quantity_received and last_received_date |
| vw_receipts | Goods receipt | Vendor, department, product, category and the PO's required_delivery_date |
| vw_invoices | Invoice | Vendor, department and PO status; paid_amount, outstanding_amount, first/last payment date, payment_count |

## 3. Tableau export files (4)

These are the views after Python cleaning, plus new calculated columns.

| File | Rows | Level of detail |
|---|---|---|
| po_lines.csv | 5,000 | One row per PO line |
| receipts.csv | 3,500 | One row per goods receipt |
| invoices.csv | 2,000 | One row per invoice |
| vendor_scorecard.csv | one per vendor with committed spend | One row per vendor |

### Calculated columns added in Python

| Column | File | Definition |
|---|---|---|
| po_month | po_lines | Month of po_date, as YYYY-MM |
| days_late | receipts | received_date minus required_delivery_date, in days. Positive = late, negative = early |
| on_time | receipts | True when days_late is 0 or less |
| days_to_pay | invoices | Last payment date minus invoice date, in days. Blank if unpaid |
| paid_late | invoices | True when the last payment date is after due_date |
| paid_amount | invoices | Sum of all payments for the invoice |
| outstanding_amount | invoices | invoice_amount minus paid_amount |

### vendor_scorecard.csv columns

| Column | Definition |
|---|---|
| vendor_name, vendor_type, risk_rating | Vendor details |
| committed_spend | Sum of line_total on committed POs (excludes Cancelled and Draft) |
| receipts | Number of goods receipts |
| on_time_pct | Share of receipts on or before the due date, as a percentage (0 to 100) |
| avg_days_late | Average days_late across the vendor's receipts |
| invoiced | Total invoice_amount |
| outstanding | Total outstanding_amount |

### Calculated fields in Tableau

| Field | Formula |
|---|---|
| Committed Spend | `IF [po_status] != "Cancelled" AND [po_status] != "Draft" THEN [line_total] END` |
| On-Time % | `SUM(IF [days_late] <= 0 THEN 1 ELSE 0 END) / COUNT([goods_receipt_id])` |
| Paid Late % | `SUM(IF [last_payment_date] > [due_date] THEN 1 ELSE 0 END) / SUM(IF NOT ISNULL([last_payment_date]) THEN 1 ELSE 0 END)` |
