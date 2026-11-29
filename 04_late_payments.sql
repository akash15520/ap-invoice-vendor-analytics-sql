/*
===============================================================================
 Query 04 : Late Payment Analysis
 Business question : Which vendors and categories do we pay late most often,
                     and by how many days?
 Why finance cares : Late payment damages vendor relationships, can trigger
                     late fees, and may mean the approval process is slow for
                     certain categories.
 SQL skills        : 3-table JOIN, conditional aggregation (CASE inside SUM/AVG),
                     HAVING, DATEDIFF
 Definition        : An invoice is late when payment_date is after due_date.
===============================================================================
*/
USE ap_analytics;
GO

-- Part A: vendors with the highest late-payment rate (min. 20 paid invoices) ---
SELECT TOP 15
    v.vendor_name,
    v.category,
    COUNT(*)                                                      AS invoices_paid,
    SUM(CASE WHEN p.payment_date > i.due_date THEN 1 ELSE 0 END)  AS late_invoices,
    CAST(100.0 * SUM(CASE WHEN p.payment_date > i.due_date THEN 1 ELSE 0 END)
         / COUNT(*) AS DECIMAL(5,2))                              AS late_pct,
    CAST(AVG(CASE WHEN p.payment_date > i.due_date
                  THEN CAST(DATEDIFF(DAY, i.due_date, p.payment_date) AS DECIMAL(6,1))
             END) AS DECIMAL(6,1))                                AS avg_days_late_when_late,
    MAX(DATEDIFF(DAY, i.due_date, p.payment_date))                AS worst_days_late
FROM payments AS p
JOIN invoices AS i ON i.invoice_id = p.invoice_id
JOIN vendors  AS v ON v.vendor_id  = i.vendor_id
GROUP BY v.vendor_name, v.category
HAVING COUNT(*) >= 20
ORDER BY late_pct DESC;

-- Part B: the same view by category (is it a process problem or a vendor problem?)
SELECT
    v.category,
    COUNT(*)                                                      AS invoices_paid,
    CAST(100.0 * SUM(CASE WHEN p.payment_date > i.due_date THEN 1 ELSE 0 END)
         / COUNT(*) AS DECIMAL(5,2))                              AS late_pct,
    SUM(CASE WHEN p.payment_date > i.due_date THEN i.invoice_amount ELSE 0 END) AS value_paid_late
FROM payments AS p
JOIN invoices AS i ON i.invoice_id = p.invoice_id
JOIN vendors  AS v ON v.vendor_id  = i.vendor_id
GROUP BY v.category
ORDER BY late_pct DESC;
