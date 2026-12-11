# Procure-to-Pay Analytics

An end-to-end analysis of a company's purchasing process, from **purchase order to goods receipt, invoice and payment**, built with **Excel, SQL (MariaDB), Python and Tableau**.

> **Data note:** all data is **fictional** (fictional vendors, simulated payments). The project follows the general buy-to-pay workflow of a large payments company, in the style of Paytm. It is an independent portfolio case study. It is **not Paytm data**, and Paytm has not reviewed or endorsed it.

[![Open the notebook in Colab](https://colab.research.google.com/assets/colab-badge.svg)](https://colab.research.google.com/github/Biswajyoti2025/procure-to-pay-analytics/blob/main/notebooks/procure_to_pay_project.ipynb)

## Live dashboards (Tableau Public)

- [Dashboard 1: spend](https://public.tableau.com/app/profile/biswajyoti.chakraborty/viz/procure_to_pay_dashboard/Dashboard1)
- [Dashboard 2: delivery and payments](https://public.tableau.com/app/profile/biswajyoti.chakraborty/viz/procure_to_pay_dashboard/Dashboard2)

![Dashboard 1](screenshots/01_spend_overview.png)

![Dashboard 2](screenshots/02_delivery_payments.png)

## Business questions

1. How much do we commit to spend, and which departments, categories and vendors drive it?
2. Do vendors deliver on time, and in full?
3. How much do we owe vendors, and do we pay on time?
4. Which records look wrong and need a person to check them?

## Headline results

| Metric | Value |
|---|---|
| Committed spend (excl. Cancelled and Draft POs) | Rs 515.2 crore across 1,849 POs |
| On-time delivery | 39.4% of 3,500 goods receipts |
| Total invoiced | Rs 555.5 crore |
| Outstanding payables | Rs 204.0 crore (960 invoices past due at 1 April 2026) |
| Paid invoices settled after the due date | 67.3% |
| Invoices raised on Draft, Pending Approval or Cancelled POs | 254 invoices, Rs 67.9 crore |

Full findings and recommendations: [docs/insights_and_recommendations.md](docs/insights_and_recommendations.md)

## How it was built

![Pipeline](screenshots/pipeline.png)

| Stage | Tool | What was done |
|---|---|---|
| Profile | Excel | Row counts, missing cells, duplicates and control totals for all ten tables |
| Load and query | MariaDB in Google Colab | Ten tables with keys, six data-quality checks, three views, 17 queries |
| Analyse | Python (pandas) in Google Colab | KPIs, charts, vendor scorecard and seven control totals reconciled with SQL |
| Visualise | Tableau Public | 14 sheets on two dashboards, one extract per sheet |
| Document | BRD, FRD, report, deck | Requirements, definitions, findings and traceability |

## Repository structure

```
procure-to-pay-analytics/
├── README.md
├── data_raw/        10 source CSV files
├── data_exports/    4 analysis-ready CSVs used by Tableau
├── sql/             schema, views and analysis queries
├── notebooks/       procure_to_pay_project.ipynb (SQL and Python, runs in Colab)
├── tableau/         Tableau workbook (.twbx)
├── screenshots/     dashboard images and pipeline diagram
└── docs/            BRD, FRD, project report, Excel profiling, deck and notes
```

## How to reproduce

1. Click the **Open in Colab** badge above, or upload `notebooks/procure_to_pay_project.ipynb` to [Google Colab](https://colab.research.google.com).
2. Click **Connect**, then drag the ten CSVs from `data_raw/` into the Colab file panel (names must match exactly, including `Products.csv`).
3. Run **Runtime > Run all**. The notebook installs MariaDB, builds the database, runs the SQL and Python analysis and downloads `tableau_exports.zip`.
4. Open `tableau/procure_to_pay_dashboard.twbx` in Tableau Public, or connect Tableau to the four CSVs in `data_exports/`.

Colab deletes its files when the session ends, so re-upload the CSVs and re-run the notebook each new session.

## Documentation

| Document | What it covers |
|---|---|
| [Business Requirements Document](docs/Biswajyoti_BRD_Business_Requirements_Document.pdf) | Questions, scope, KPI dictionary, rules |
| [Functional Requirements Document](docs/Biswajyoti_FRD_Functional_Requirements_Document.pdf) | Data model, requirements FR-01 to FR-20, tests |
| [Project report](docs/Biswajyoti_Project_Report.pdf) | The full 27-page write-up |
| [Project deck](docs/Biswajyoti_Project_Deck.pptx) | 14-slide presentation |
| [Excel data profiling](docs/Biswajyoti_excel_Data_Profiling.xlsx) | One sheet per table, QA summary and control totals |
| [Data dictionary](docs/data_dictionary.md) | Every table, column and derived field |
| [Methodology](docs/methodology.md) | Definitions, design decisions and limitations |
| [Insights and recommendations](docs/insights_and_recommendations.md) | Findings with evidence |

## Limitations

- The data is fictional, so patterns reflect how it was generated and not real company behaviour.
- Purchase orders cover 2025 only, so seasonality and multi-year trends cannot be tested.
- Committed spend includes POs that are still Pending Approval or only Approved.

## Author

**Biswajyoti Chakraborty** | [LinkedIn](https://www.linkedin.com/in/biswajyoti-chakraborty-170430336/) | [GitHub](https://github.com/Biswajyoti2025)
