# Methodology

## 1. Objective

Analyse a simulated procure-to-pay process end to end and turn the results into dashboards a manager can use. The work follows the real workflow of an analyst: load data into a database, query it with SQL, analyse and clean it in Python, then present it in Tableau.

## 2. Pipeline

| Stage | Tool | What was done |
|---|---|---|
| 1. Load | MariaDB in Google Colab | Created 10 tables with primary and foreign keys and loaded the 10 CSVs |
| 2. Query | SQL | 17 business questions (filtering, grouping, joins, CTEs, window functions, a three-way match) and 6 data-quality checks |
| 3. Model | SQL views | Built 3 flat views (`vw_po_lines`, `vw_receipts`, `vw_invoices`) |
| 4. Analyse | Python (pandas) | Pulled the views, fixed data types, checked for missing values and duplicates, created new columns, calculated KPIs, drew 8 charts and a vendor scorecard |
| 5. Export | Python | Wrote 4 CSVs for Tableau |
| 6. Visualise | Tableau Public | Built 14 sheets and 2 dashboards |

## 3. Key definitions

| Term | Definition |
|---|---|
| Committed spend | Sum of `line_total` for PO lines whose PO status is **not** Cancelled and **not** Draft |
| On-time receipt | `received_date` is on or before the PO's `required_delivery_date` |
| Days late | `received_date` minus `required_delivery_date` |
| Paid late | Final payment date is after the invoice `due_date`. Calculated only on invoices that have at least one payment |
| Outstanding | `invoice_amount` minus total payments received |
| Overdue | Outstanding amount on an invoice whose `due_date` is before the reference date |
| Reference date ("today") | **2026-04-01**, the latest payment date in the data |
| Fulfilment % | Quantity received divided by quantity ordered, for POs with status Partially Received, Fully Received or Closed |
| Three-way match | Comparing ordered value, received value (quantity received x unit price) and invoiced amount |

## 4. Design decisions

- **Foreign keys on every table.** They stop orphan records and mirror a real system. The data was checked beforehand: every key matched.
- **Tables loaded in dependency order.** Parent tables (vendors, department, employees, categories, products) load before child tables.
- **Separate Tableau data sources.** The 4 CSVs have different levels of detail (PO line, receipt, invoice, vendor). Joining them would duplicate rows and inflate totals, so each sheet uses one source.
- **Totals verified across tools.** Key figures (committed spend, on-time %, outstanding, paid-late %) were compared between SQL, Python and Tableau to confirm they agree.
- **Currency.** All amounts are INR. Tableau shows spend in millions (M). Python and the README use crore (1 crore = 10 million).

## 5. Data-quality checks performed

| Check | Result |
|---|---|
| Duplicate invoice numbers | None |
| `line_total` equals quantity x unit price | No mismatches |
| POs approved by the same person who requested them | None |
| Payments exceeding invoice amount | None |
| Invoices on Draft, Pending Approval or Cancelled POs | 254 invoices, INR 67.9 crore |
| PO unit price vs price-list estimate | Large gaps (see insights document) |

## 6. Limitations

- **Synthetic data.** Fictional vendors and simulated payments. Findings describe this dataset only.
- **One year of POs.** 2025 only, so no multi-year trend or seasonality can be confirmed.
- **Committed spend is broad.** It includes POs in Pending Approval, Approved and Sent to Vendor status. A stricter definition (Approved or later) would reduce the total.
- **Reference date is a choice.** Moving it changes the overdue figures.
- **One invoice per PO.** The data holds exactly one invoice per PO, which is simpler than a real system.
- **Receipts only "Accepted".** The data has no rejected deliveries, so quality problems cannot be analysed.
- **Two late-payment measures.** SQL question 15 counts late *payments* by payment terms (56% to 63%). Python and Tableau count late *invoices* using the final payment date (67.3%). The definitions differ, so the numbers differ.

## 7. How to reproduce

See the "How to reproduce" section of the README.
