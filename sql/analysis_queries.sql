-- Procure-to-Pay analytics: business and data-quality queries
-- Database: MariaDB (procure_to_pay). Run each query separately.
-- Overdue logic uses 2026-04-01 as the reference date (latest payment in the data).

-- Q1. What does the vendors table look like?
SELECT * FROM vendors LIMIT 5;

-- Q2. Which active vendors are rated High risk?
SELECT vendor_id, vendor_name, vendor_type, risk_rating, vendor_status
FROM vendors
WHERE risk_rating = 'High' AND vendor_status = 'Active'
ORDER BY vendor_name;

-- Q3. What are the 10 largest PO lines?
SELECT po_item_id, po_id, product_id, quantity_ordered, unit_price, line_total
FROM po_items
ORDER BY line_total DESC
LIMIT 10;

-- Q4. How many POs are in each status?
SELECT po_status, COUNT(*) AS total_pos
FROM purchase_orders
GROUP BY po_status
ORDER BY total_pos DESC;

-- Q5. Invoices: how many in each status, and what are they worth?
SELECT invoice_status,
       COUNT(*) AS invoices,
       ROUND(SUM(invoice_amount), 2) AS invoice_value
FROM invoices
GROUP BY invoice_status
ORDER BY invoice_value DESC;

-- Q6. How much did each department commit to spend?
SELECT d.department_name,
       COUNT(DISTINCT po.po_id) AS total_pos,
       ROUND(SUM(pi.line_total), 2) AS committed_spend
FROM purchase_orders po
JOIN po_items pi   ON pi.po_id = po.po_id
JOIN department d  ON d.department_id = po.department_id
WHERE po.po_status NOT IN ('Cancelled', 'Draft')
GROUP BY d.department_name
ORDER BY committed_spend DESC;

-- Q7. How much was spent in each product category?
SELECT c.category_name,
       ROUND(SUM(pi.line_total), 2) AS committed_spend,
       ROUND(100 * SUM(pi.line_total) / SUM(SUM(pi.line_total)) OVER (), 1) AS pct_of_total
FROM po_items pi
JOIN purchase_orders po ON po.po_id = pi.po_id
JOIN products p         ON p.product_id = pi.product_id
JOIN categories c       ON c.category_id = p.category_id
WHERE po.po_status NOT IN ('Cancelled', 'Draft')
GROUP BY c.category_name
ORDER BY committed_spend DESC;

-- Q8. Who are our top 10 vendors by spend?
SELECT v.vendor_name, v.vendor_type, v.risk_rating,
       COUNT(DISTINCT po.po_id) AS total_pos,
       ROUND(SUM(pi.line_total), 2) AS committed_spend
FROM purchase_orders po
JOIN po_items pi ON pi.po_id = po.po_id
JOIN vendors v   ON v.vendor_id = po.vendor_id
WHERE po.po_status NOT IN ('Cancelled', 'Draft')
GROUP BY v.vendor_id, v.vendor_name, v.vendor_type, v.risk_rating
ORDER BY committed_spend DESC
LIMIT 10;

-- Q9. How does spend change month by month?
SELECT DATE_FORMAT(po.po_date, '%Y-%m') AS po_month,
       COUNT(DISTINCT po.po_id) AS total_pos,
       ROUND(SUM(pi.line_total), 2) AS committed_spend
FROM purchase_orders po
JOIN po_items pi ON pi.po_id = po.po_id
WHERE po.po_status NOT IN ('Cancelled', 'Draft')
GROUP BY po_month
ORDER BY po_month;

-- Q10. How much do we spend with High-risk vendors?
SELECT v.risk_rating,
       COUNT(DISTINCT v.vendor_id) AS vendors,
       ROUND(SUM(pi.line_total), 2) AS committed_spend
FROM purchase_orders po
JOIN po_items pi ON pi.po_id = po.po_id
JOIN vendors v   ON v.vendor_id = po.vendor_id
WHERE po.po_status NOT IN ('Cancelled', 'Draft')
GROUP BY v.risk_rating
ORDER BY committed_spend DESC;

-- Q11. Are vendors delivering what we ordered?
WITH received AS (
    SELECT po_item_id, SUM(quantity_received) AS qty_received
    FROM goods_receipts
    GROUP BY po_item_id
)
SELECT v.vendor_name,
       SUM(pi.quantity_ordered) AS qty_ordered,
       COALESCE(SUM(r.qty_received), 0) AS qty_received,
       ROUND(100 * COALESCE(SUM(r.qty_received), 0) / SUM(pi.quantity_ordered), 1) AS fulfilment_pct
FROM po_items pi
JOIN purchase_orders po ON po.po_id = pi.po_id
JOIN vendors v          ON v.vendor_id = po.vendor_id
LEFT JOIN received r    ON r.po_item_id = pi.po_item_id
WHERE po.po_status IN ('Partially Received', 'Fully Received', 'Closed')
GROUP BY v.vendor_id, v.vendor_name
ORDER BY fulfilment_pct ASC
LIMIT 10;

-- Q12. Which vendors deliver late most often?
SELECT v.vendor_name,
       COUNT(*) AS receipts,
       SUM(gr.received_date <= po.required_delivery_date) AS on_time_receipts,
       ROUND(100 * AVG(gr.received_date <= po.required_delivery_date), 1) AS on_time_pct,
       ROUND(AVG(DATEDIFF(gr.received_date, po.required_delivery_date)), 1) AS avg_days_vs_due
FROM goods_receipts gr
JOIN po_items pi        ON pi.po_item_id = gr.po_item_id
JOIN purchase_orders po ON po.po_id = pi.po_id
JOIN vendors v          ON v.vendor_id = po.vendor_id
GROUP BY v.vendor_id, v.vendor_name
HAVING COUNT(*) >= 10
ORDER BY on_time_pct ASC
LIMIT 10;

-- Q13. Which invoices still have money outstanding?
WITH paid AS (
    SELECT invoice_id, SUM(payment_amount) AS paid_amount
    FROM payments
    GROUP BY invoice_id
)
SELECT i.invoice_id, v.vendor_name, i.invoice_status, i.due_date,
       i.invoice_amount,
       COALESCE(p.paid_amount, 0) AS paid_amount,
       i.invoice_amount - COALESCE(p.paid_amount, 0) AS outstanding
FROM invoices i
JOIN purchase_orders po ON po.po_id = i.po_id
JOIN vendors v          ON v.vendor_id = po.vendor_id
LEFT JOIN paid p        ON p.invoice_id = i.invoice_id
WHERE i.invoice_amount - COALESCE(p.paid_amount, 0) > 0
ORDER BY outstanding DESC
LIMIT 10;

-- Q14. How much is overdue?
WITH paid AS (
    SELECT invoice_id, SUM(payment_amount) AS paid_amount
    FROM payments
    GROUP BY invoice_id
)
SELECT i.invoice_status,
       COUNT(*) AS overdue_invoices,
       ROUND(SUM(i.invoice_amount - COALESCE(p.paid_amount, 0)), 2) AS overdue_amount
FROM invoices i
LEFT JOIN paid p ON p.invoice_id = i.invoice_id
WHERE i.due_date < '2026-04-01'
  AND i.invoice_amount - COALESCE(p.paid_amount, 0) > 0
GROUP BY i.invoice_status;

-- Q15. Do we pay on time?
SELECT v.payment_terms_days,
       COUNT(*) AS payments,
       ROUND(AVG(DATEDIFF(p.payment_date, i.invoice_date)), 1) AS avg_days_to_pay,
       ROUND(100 * AVG(p.payment_date > i.due_date), 1) AS late_payment_pct
FROM payments p
JOIN invoices i         ON i.invoice_id = p.invoice_id
JOIN purchase_orders po ON po.po_id = i.po_id
JOIN vendors v          ON v.vendor_id = po.vendor_id
GROUP BY v.payment_terms_days
ORDER BY v.payment_terms_days;

-- Q16. Who are the top 3 vendors by spend within each vendor type?
WITH vendor_spend AS (
    SELECT v.vendor_id, v.vendor_name, v.vendor_type,
           SUM(pi.line_total) AS spend
    FROM purchase_orders po
    JOIN po_items pi ON pi.po_id = po.po_id
    JOIN vendors v   ON v.vendor_id = po.vendor_id
    WHERE po.po_status NOT IN ('Cancelled', 'Draft')
    GROUP BY v.vendor_id, v.vendor_name, v.vendor_type
)
SELECT vendor_type, vendor_name, ROUND(spend, 2) AS spend, rank_in_type
FROM (
    SELECT vendor_type, vendor_name, spend,
           RANK() OVER (PARTITION BY vendor_type ORDER BY spend DESC) AS rank_in_type
    FROM vendor_spend
) ranked
WHERE rank_in_type <= 3
ORDER BY vendor_type, rank_in_type;

-- Q17. Are we invoiced for more than we actually received?
WITH received_value AS (
    SELECT pi.po_id,
           SUM(gr.quantity_received * pi.unit_price) AS received_value
    FROM goods_receipts gr
    JOIN po_items pi ON pi.po_item_id = gr.po_item_id
    GROUP BY pi.po_id
),
po_value AS (
    SELECT po_id, SUM(line_total) AS ordered_value
    FROM po_items
    GROUP BY po_id
)
SELECT po.po_id, po.po_status, v.vendor_name,
       ROUND(pv.ordered_value, 2) AS ordered_value,
       ROUND(COALESCE(rv.received_value, 0), 2) AS received_value,
       i.invoice_amount,
       ROUND(i.invoice_amount - COALESCE(rv.received_value, 0), 2) AS invoiced_but_not_received
FROM purchase_orders po
JOIN po_value pv        ON pv.po_id = po.po_id
JOIN invoices i         ON i.po_id = po.po_id
JOIN vendors v          ON v.vendor_id = po.vendor_id
LEFT JOIN received_value rv ON rv.po_id = po.po_id
WHERE po.po_status IN ('Partially Received', 'Fully Received', 'Closed')
ORDER BY invoiced_but_not_received DESC
LIMIT 10;

-- Check 1: Duplicate invoice numbers
SELECT invoice_number, COUNT(*) AS times_used
FROM invoices
GROUP BY invoice_number
HAVING COUNT(*) > 1;

-- Check 2: PO lines where `line_total` does not equal quantity x unit price
SELECT COUNT(*) AS bad_line_totals
FROM po_items
WHERE ABS(quantity_ordered * unit_price - line_total) > 0.02;

-- Check 3: Same person requested AND approved the PO
SELECT COUNT(*) AS self_approved_pos
FROM purchase_orders
WHERE requested_by_employee_id = approved_by_employee_id;

-- Check 4: Invoices raised on POs that were never approved or were cancelled.
SELECT po.po_status,
       COUNT(*) AS invoices,
       ROUND(SUM(i.invoice_amount), 2) AS invoice_value
FROM invoices i
JOIN purchase_orders po ON po.po_id = i.po_id
WHERE po.po_status IN ('Draft', 'Pending Approval', 'Cancelled')
GROUP BY po.po_status;

-- Check 5: PO price vs the product's estimated price.
SELECT p.product_name,
       p.estimated_unit_price,
       ROUND(AVG(pi.unit_price), 2) AS avg_po_unit_price,
       ROUND(AVG(pi.unit_price) / p.estimated_unit_price, 2) AS price_ratio
FROM po_items pi
JOIN products p ON p.product_id = pi.product_id
GROUP BY p.product_id, p.product_name, p.estimated_unit_price
ORDER BY price_ratio DESC
LIMIT 10;

-- Check 6: Do payments ever exceed the invoice amount?
SELECT COUNT(*) AS overpaid_invoices
FROM (
    SELECT i.invoice_id
    FROM invoices i
    JOIN payments p ON p.invoice_id = i.invoice_id
    GROUP BY i.invoice_id, i.invoice_amount
    HAVING SUM(p.payment_amount) > i.invoice_amount + 0.02
) x;
