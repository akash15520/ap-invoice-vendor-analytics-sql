# AP Invoice & Vendor Analytics (SQL Server)

SQL analysis of an accounts payable (AP) ledger: where the money goes, what is overdue, which invoices were entered twice, who gets paid late, and how much early-payment discount was missed.

## Business problem

An AP team processes thousands of vendor invoices a month. Finance leaders keep asking the same questions:

- Which vendors take most of our spend?
- How much do we owe, and how overdue is it?
- Did we pay any invoice twice?
- Which vendors do we pay late, and are we losing early-payment discounts?
- Is monthly spend moving in line with the year so far?

This project answers each one with a SQL query written the way an analyst would hand it to a finance manager.

## Dataset

**Synthetic data.** I generated it to behave like a real AP ledger (late payments, aged open invoices, duplicate entries, early-payment discount terms). No real company data is used.

| Table | Rows | What it holds |
|---|---|---|
| `vendors` | 48 | Vendor master: category, payment terms, early-payment discount terms |
| `invoices` | 5,000 | Invoices received (Jan 2025 - Nov 2026), amounts in INR, status Paid/Open |
| `payments` | 4,748 | Payments made against invoices, including discount captured |

Relationships: `payments.invoice_id → invoices.invoice_id` and `invoices.vendor_id → vendors.vendor_id`.

## Queries and SQL skills

| # | Query | Business question | Key SQL |
|---|---|---|---|
| 01 | `01_spend_by_vendor.sql` | Who takes most of our spend? | JOIN, GROUP BY, window % and cumulative % |
| 02 | `02_invoice_aging.sql` | How much is overdue and for how long? | CTE, CASE buckets, DATEDIFF |
| 03 | `03_duplicate_invoices.sql` | Which invoices were entered twice? | ROW_NUMBER, COUNT OVER, temp table |
| 04 | `04_late_payments.sql` | Which vendors do we pay late? | Conditional aggregation, HAVING |
| 05 | `05_monthly_spend_variance.sql` | Which months swing sharply? | LAG, NULLIF |
| 06 | `06_top3_vendors_per_category.sql` | Top 3 vendors per category | RANK, PARTITION BY |
| 07 | `07_missed_early_payment_discounts.sql` | How much discount did we miss? | CASE classification, temp table |
| 08 | `08_running_total_spend.sql` | YTD and rolling spend trend | Window SUM, ROWS frames |

The findings and screenshots for each query are in [`insights.md`](insights.md).

## How to run

Tools: Microsoft SQL Server and SQL Server Management Studio (SSMS).

1. Download or clone this repo.
2. Copy the `data` folder to `C:\sql_data\` (or another folder SQL Server can read).
3. Open `schema.sql` in SSMS and run it. It creates the database `ap_analytics` and 3 tables.
4. Open `load_data.sql`, set `@path` to your data folder, and run it. Check the counts: 48 / 5000 / 4748.
5. Open each file in `queries/` and run it.

## Project structure

```
ap-invoice-vendor-analytics-sql/
├── README.md
├── insights.md
├── schema.sql
├── load_data.sql
├── data/
│   ├── vendors.csv
│   ├── invoices.csv
│   └── payments.csv
└── queries/
    ├── 01_spend_by_vendor.sql
    ├── ...
    └── 08_running_total_spend.sql
```

## Author

Akash Yadav. Finance professional with hands-on AP experience, building analytics projects in SQL, Power BI and Python.
