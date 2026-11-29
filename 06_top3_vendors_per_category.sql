/*
===============================================================================
 Query 06 : Top 3 Vendors in Each Category
 Business question : Within each spend category, which three vendors take the
                     biggest share of money?
 Why finance cares : Category managers use this to decide where to consolidate
                     vendors or renegotiate prices.
 SQL skills        : Two CTEs, RANK() OVER (PARTITION BY ...), share of
                     category using SUM() OVER (PARTITION BY ...)
===============================================================================
*/
USE ap_analytics;
GO

WITH vendor_spend AS (
    SELECT
        v.category,
        v.vendor_name,
        SUM(i.invoice_amount) AS total_spend
    FROM invoices AS i
    JOIN vendors  AS v ON v.vendor_id = i.vendor_id
    GROUP BY v.category, v.vendor_name
),
ranked AS (
    SELECT
        category,
        vendor_name,
        total_spend,
        RANK() OVER (PARTITION BY category ORDER BY total_spend DESC) AS spend_rank,
        CAST(100.0 * total_spend
             / SUM(total_spend) OVER (PARTITION BY category)
             AS DECIMAL(5,2))                                         AS pct_of_category_spend
    FROM vendor_spend
)
SELECT
    category,
    spend_rank,
    vendor_name,
    total_spend,
    pct_of_category_spend
FROM ranked
WHERE spend_rank <= 3
ORDER BY category, spend_rank;
