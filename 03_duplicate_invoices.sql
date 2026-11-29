/*
===============================================================================
 Query 03 : Duplicate Invoice Detection
 Business question : Were any vendor invoices entered more than once, and how
                     much money is at risk of being paid twice?
 Why finance cares : Duplicate payments are direct cash loss. Catching a
                     duplicate while it is still Open lets us block it before
                     payment. Duplicates already Paid need to be recovered
                     from the vendor.
 SQL skills        : COUNT() OVER, ROW_NUMBER() OVER (PARTITION BY), temp table,
                     CASE inside SUM
 Logic             : Two invoices are treated as duplicates when vendor, invoice
                     number AND amount are all the same. The first copy is
                     kept as genuine, and every later copy is flagged.
===============================================================================
*/
USE ap_analytics;
GO

DROP TABLE IF EXISTS #duplicate_copies;

WITH numbered AS (
    SELECT
        invoice_id,
        invoice_number,
        vendor_id,
        invoice_date,
        invoice_amount,
        status,
        COUNT(*) OVER (PARTITION BY vendor_id, invoice_number, invoice_amount) AS copies_in_group,
        ROW_NUMBER() OVER (
            PARTITION BY vendor_id, invoice_number, invoice_amount
            ORDER BY invoice_date, invoice_id
        ) AS copy_no
    FROM invoices
)
SELECT *
INTO #duplicate_copies          -- keep only the 2nd, 3rd... copies
FROM numbered
WHERE copy_no > 1;

-- Part A: headline numbers -----------------------------------------------------
SELECT
    COUNT(*)                                                        AS duplicate_invoices,
    SUM(invoice_amount)                                             AS total_duplicate_value,
    SUM(CASE WHEN status = 'Open' THEN invoice_amount ELSE 0 END)   AS still_open_can_block,
    SUM(CASE WHEN status = 'Paid' THEN invoice_amount ELSE 0 END)   AS already_paid_to_recover,
    SUM(CASE WHEN status = 'Paid' THEN 1 ELSE 0 END)                AS duplicates_already_paid
FROM #duplicate_copies;

-- Part B: the 15 largest duplicates, for the AP team to action -----------------
SELECT TOP 15
    d.invoice_id          AS duplicate_invoice_id,
    d.invoice_number,
    v.vendor_name,
    d.invoice_date,
    d.invoice_amount,
    d.status,
    CASE WHEN d.status = 'Paid' THEN 'Recover from vendor'
         ELSE 'Block payment' END AS recommended_action
FROM #duplicate_copies AS d
JOIN vendors           AS v ON v.vendor_id = d.vendor_id
ORDER BY d.invoice_amount DESC;

-- Part C: which vendors have the most duplicates? ------------------------------
SELECT TOP 10
    v.vendor_name,
    COUNT(*)              AS duplicate_count,
    SUM(d.invoice_amount) AS duplicate_value
FROM #duplicate_copies AS d
JOIN vendors           AS v ON v.vendor_id = d.vendor_id
GROUP BY v.vendor_name
ORDER BY duplicate_count DESC, duplicate_value DESC;
