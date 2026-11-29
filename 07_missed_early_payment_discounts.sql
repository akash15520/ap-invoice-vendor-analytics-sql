/*
===============================================================================
 Query 07 : Missed Early-Payment Discounts
 Business question : How much discount money did we leave on the table when
                     vendors offered a discount for paying early?
 Why finance cares : A term like "2/10 net 30" means 2% off if paid within 10
                     days. That is a very high annualised return, so missing it
                     is a hidden cost.
 SQL skills        : CTEs, 3-table JOIN, CASE classification, temp table,
                     DATEDIFF, aggregation
 Classification    :
   Captured                 - paid inside the discount window AND discount taken
   Missed (process gap)     - paid inside the window but discount NOT taken
   Opportunity (paid late)  - paid after the window; a discount was possible
                              only if we had paid sooner
===============================================================================
*/
USE ap_analytics;
GO

DROP TABLE IF EXISTS #discount_review;

WITH eligible AS (
    SELECT
        v.vendor_name,
        v.category,
        v.early_discount_pct,
        v.early_discount_days,
        i.invoice_id,
        i.invoice_amount,
        p.discount_taken,
        DATEDIFF(DAY, i.invoice_date, p.payment_date)       AS days_to_pay,
        ROUND(i.invoice_amount * v.early_discount_pct / 100.0, 2) AS potential_discount
    FROM payments AS p
    JOIN invoices AS i ON i.invoice_id = p.invoice_id
    JOIN vendors  AS v ON v.vendor_id  = i.vendor_id
    WHERE v.early_discount_pct > 0            -- only vendors that offer a discount
)
SELECT
    *,
    CASE
        WHEN days_to_pay <= early_discount_days AND discount_taken >  0 THEN '1. Captured'
        WHEN days_to_pay <= early_discount_days AND discount_taken =  0 THEN '2. Missed (paid in window, no discount taken)'
        ELSE                                                                 '3. Opportunity (paid after window)'
    END AS discount_status
INTO #discount_review
FROM eligible;

-- Part A: summary by status -----------------------------------------------------
SELECT
    discount_status,
    COUNT(*)                   AS invoices,
    SUM(invoice_amount)        AS invoice_value,
    SUM(potential_discount)    AS potential_discount_value,
    SUM(discount_taken)        AS discount_actually_taken
FROM #discount_review
GROUP BY discount_status
ORDER BY discount_status;

-- Part B: vendors where we missed the most money (status 2 = pure process gap) --
SELECT TOP 10
    vendor_name,
    category,
    early_discount_pct,
    COUNT(*)                AS missed_invoices,
    SUM(potential_discount) AS discount_money_missed
FROM #discount_review
WHERE discount_status LIKE '2.%'
GROUP BY vendor_name, category, early_discount_pct
ORDER BY discount_money_missed DESC;
