/*
===============================================================================
 Query 02 : Invoice Aging Report
 Business question : How much money do we still owe, and how overdue is it?
 Why finance cares : Aging is the standard AP report. Old unpaid invoices mean
                     disputes, missing approvals, or vendor relationship risk,
                     and they hurt accrual accuracy at month end.
 SQL skills        : CTE, CASE bucketing, DATEDIFF, window % of total
 Note              : The report date is fixed with @as_of_date so results are
                     repeatable. In a live system you would use GETDATE().
===============================================================================
*/
USE ap_analytics;
GO

DECLARE @as_of_date DATE = '2026-11-30';

-- Part A: aging summary --------------------------------------------------------
WITH open_invoices AS (
    SELECT
        invoice_id,
        vendor_id,
        invoice_amount,
        DATEDIFF(DAY, due_date, @as_of_date) AS days_past_due   -- negative = not yet due
    FROM invoices
    WHERE status = 'Open'
),
bucketed AS (
    SELECT
        *,
        CASE
            WHEN days_past_due <= 0  THEN '0. Not yet due'
            WHEN days_past_due <= 30 THEN '1. 1-30 days overdue'
            WHEN days_past_due <= 60 THEN '2. 31-60 days overdue'
            WHEN days_past_due <= 90 THEN '3. 61-90 days overdue'
            ELSE                          '4. 90+ days overdue'
        END AS aging_bucket
    FROM open_invoices
)
SELECT
    aging_bucket,
    COUNT(*)                                           AS invoice_count,
    SUM(invoice_amount)                                AS outstanding_amount,
    CAST(100.0 * SUM(invoice_amount)
         / SUM(SUM(invoice_amount)) OVER ()
         AS DECIMAL(5,2))                              AS pct_of_outstanding
FROM bucketed
GROUP BY aging_bucket
ORDER BY aging_bucket;

-- Part B: which vendors hold the most 90+ day overdue money? -------------------
SELECT TOP 10
    v.vendor_name,
    v.category,
    COUNT(*)                AS invoices_over_90_days,
    SUM(i.invoice_amount)   AS amount_over_90_days,
    MAX(DATEDIFF(DAY, i.due_date, @as_of_date)) AS oldest_days_overdue
FROM invoices AS i
JOIN vendors  AS v ON v.vendor_id = i.vendor_id
WHERE i.status = 'Open'
  AND DATEDIFF(DAY, i.due_date, @as_of_date) > 90
GROUP BY v.vendor_name, v.category
ORDER BY amount_over_90_days DESC;
