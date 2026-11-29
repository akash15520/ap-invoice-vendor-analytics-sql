/*
===============================================================================
 Query 08 : Running Total, Year-to-Date and Rolling Average of Spend
 Business question : How is spend building up through the year, and what is
                     the smoothed trend once month-to-month noise is removed?
 Why finance cares : YTD spend is compared with budget every month. A 3-month
                     rolling average shows the trend without one-off spikes.
 SQL skills        : Window SUM with PARTITION BY year, ROWS frame clauses,
                     rolling AVG
===============================================================================
*/
USE ap_analytics;
GO

WITH monthly AS (
    SELECT
        DATEFROMPARTS(YEAR(invoice_date), MONTH(invoice_date), 1) AS month_start,
        SUM(invoice_amount)                                       AS spend
    FROM invoices
    GROUP BY DATEFROMPARTS(YEAR(invoice_date), MONTH(invoice_date), 1)
)
SELECT
    month_start,
    spend,

    -- Year-to-date: restarts every January because of PARTITION BY year
    SUM(spend) OVER (
        PARTITION BY YEAR(month_start)
        ORDER BY month_start
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS ytd_spend,

    -- Cumulative since the first month in the data
    SUM(spend) OVER (
        ORDER BY month_start
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS cumulative_spend,

    -- Average of this month and the 2 months before it
    CAST(AVG(spend) OVER (
        ORDER BY month_start
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ) AS DECIMAL(14,2)) AS rolling_3m_avg
FROM monthly
ORDER BY month_start;
