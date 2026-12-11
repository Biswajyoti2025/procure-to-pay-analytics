-- Procure-to-Pay analytics: analysis views (MariaDB)
-- Run after the tables are loaded: mysql procure_to_pay < views.sql

CREATE OR REPLACE VIEW vw_po_lines AS
SELECT pi.po_item_id, po.po_id, po.po_date, po.required_delivery_date, po.po_status,
       po.vendor_id, v.vendor_name, v.vendor_type, v.risk_rating, v.payment_terms_days,
       po.department_id, d.department_name, po.delivery_city, po.delivery_state,
       pi.product_id, p.product_name, c.category_name, c.category_group, p.unit_of_measure,
       pi.quantity_ordered, pi.unit_price, pi.line_total,
       COALESCE(r.qty_received, 0) AS quantity_received,
       r.last_received_date
FROM po_items pi
JOIN purchase_orders po ON po.po_id = pi.po_id
JOIN vendors v          ON v.vendor_id = po.vendor_id
JOIN department d       ON d.department_id = po.department_id
JOIN products p         ON p.product_id = pi.product_id
JOIN categories c       ON c.category_id = p.category_id
LEFT JOIN (
    SELECT po_item_id, SUM(quantity_received) AS qty_received, MAX(received_date) AS last_received_date
    FROM goods_receipts GROUP BY po_item_id
) r ON r.po_item_id = pi.po_item_id;

CREATE OR REPLACE VIEW vw_receipts AS
SELECT gr.goods_receipt_id, gr.po_item_id, po.po_id, po.vendor_id, v.vendor_name, v.vendor_type,
       po.department_id, d.department_name, p.product_name, c.category_name,
       po.required_delivery_date, gr.received_date, gr.quantity_received, gr.receipt_status,
       gr.received_by_employee_id
FROM goods_receipts gr
JOIN po_items pi        ON pi.po_item_id = gr.po_item_id
JOIN purchase_orders po ON po.po_id = pi.po_id
JOIN vendors v          ON v.vendor_id = po.vendor_id
JOIN department d       ON d.department_id = po.department_id
JOIN products p         ON p.product_id = pi.product_id
JOIN categories c       ON c.category_id = p.category_id;

CREATE OR REPLACE VIEW vw_invoices AS
SELECT i.invoice_id, i.invoice_number, i.po_id, po.po_status,
       po.vendor_id, v.vendor_name, v.vendor_type, v.risk_rating, v.payment_terms_days,
       po.department_id, d.department_name,
       i.invoice_date, i.due_date, i.invoice_status, i.invoice_amount,
       COALESCE(pay.paid_amount, 0) AS paid_amount,
       i.invoice_amount - COALESCE(pay.paid_amount, 0) AS outstanding_amount,
       pay.first_payment_date, pay.last_payment_date, COALESCE(pay.payment_count, 0) AS payment_count
FROM invoices i
JOIN purchase_orders po ON po.po_id = i.po_id
JOIN vendors v          ON v.vendor_id = po.vendor_id
JOIN department d       ON d.department_id = po.department_id
LEFT JOIN (
    SELECT invoice_id, SUM(payment_amount) AS paid_amount,
           MIN(payment_date) AS first_payment_date, MAX(payment_date) AS last_payment_date,
           COUNT(*) AS payment_count
    FROM payments GROUP BY invoice_id
) pay ON pay.invoice_id = i.invoice_id;