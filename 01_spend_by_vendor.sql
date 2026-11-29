/*
===============================================================================
 Query 01 : Spend by Vendor
 Business question : Which vendors do we spend the most with, and how
                     concentrated is our spend?
 Why finance cares : A few vendors usually carry most of the spend. These are
                     the ones to negotiate terms with, and to watch for risk.
 SQL skills        : JOIN, GROUP BY, aggregates, window function over an
                     aggregate (share of total and cumulative %)
 Note              : Totals include the duplicate invoices found in Query 03,
                     so real spend is slightly lower than shown here.
===============================================================================
*/
USE ap_analytics;
GO

SELECT TOP 15
    v.vendor_name,
    v.category,
    COUNT(*)                                          AS invoice_count,
    SUM(i.invoice_amount)                             AS total_invoiced,
    CAST(AVG(i.invoice_amount) AS DECIMAL(14,2))      AS avg_invoice_value,

    -- This vendor's share of ALL spend
    CAST(100.0 * SUM(i.invoice_amount)
         / SUM(SUM(i.invoice_amount)) OVER ()
         AS DECIMAL(5,2))                             AS pct_of_total_spend,

    -- Running share as we move down the ranking (Pareto view)
    CAST(100.0 * SUM(SUM(i.invoice_amount)) OVER (ORDER BY SUM(i.invoice_amount) DESC)
         / SUM(SUM(i.invoice_amount)) OVER ()
         AS DECIMAL(5,2))                             AS cumulative_pct
FROM invoices AS i
JOIN vendors  AS v ON v.vendor_id = i.vendor_id
GROUP BY v.vendor_name, v.category
ORDER BY total_invoiced DESC;
