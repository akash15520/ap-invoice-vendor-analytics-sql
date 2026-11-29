/*
===============================================================================
 Query 05 : Month-over-Month Spend Variance
 Business question : How does monthly spend change from the previous month,
                     and which months need an explanation?
 Why finance cares : Variance analysis is a core finance task. Big swings need
                     a reason (one-off project, missing accrual, data error)
                     before the books are closed.
 SQL skills        : CTE, DATEFROMPARTS, LAG(), NULLIF to avoid divide-by-zero
 Note              : Nov 2026 is a partial month (data ends 17 Nov), so its
                     drop is expected and not a real signal.
===============================================================================
*/
USE ap_analytics;
GO

WITH monthly AS (
    SELECT
        DATEFROMPARTS(YEAR(invoice_date), MONTH(invoice_date), 1) AS month_start,
        COUNT(*)                                                  AS invoice_count,
        SUM(invoice_amount)                                       AS spend
    FROM invoices
    GROUP BY DATEFROMPARTS(YEAR(invoice_date), MONTH(invoice_date), 1)
),
with_prev AS (
    SELECT
        month_start,
        invoice_count,
        spend,
        LAG(spend) OVER (ORDER BY month_start) AS prev_month_spend
    FROM monthly
)
SELECT
    month_start,
    invoice_count,
    spend,
    prev_month_spend,
    spend - prev_month_spend                                              AS variance_amount,
    CAST(100.0 * (spend - prev_month_spend)
         / NULLIF(prev_month_spend, 0) AS DECIMAL(7,2))                   AS variance_pct,
    CASE
        WHEN prev_month_spend IS NULL THEN 'First month'
        WHEN ABS(100.0 * (spend - prev_month_spend) / NULLIF(prev_month_spend, 0)) > 25
             THEN 'Investigate (>25% swing)'
        ELSE 'Normal'
    END                                                                   AS review_flag
FROM with_prev
ORDER BY month_start;
