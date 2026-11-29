/*
===============================================================================
 Project   : AP Invoice & Vendor Analytics
 File      : schema.sql
 Database  : Microsoft SQL Server (SSMS)
 Purpose   : Creates the database and the three tables used in this project.
 Run order : 1) schema.sql   2) load_data.sql   3) queries/01 ... 08
===============================================================================
*/

IF DB_ID('ap_analytics') IS NULL
    CREATE DATABASE ap_analytics;
GO

USE ap_analytics;
GO

-- Drop in reverse order of dependency so the script can be re-run safely
DROP TABLE IF EXISTS payments;
DROP TABLE IF EXISTS invoices;
DROP TABLE IF EXISTS vendors;
GO

-- Vendor master: who we buy from, and the terms we agreed with them
CREATE TABLE vendors (
    vendor_id            INT           NOT NULL PRIMARY KEY,
    vendor_name          VARCHAR(100)  NOT NULL,
    category             VARCHAR(50)   NOT NULL,   -- e.g. IT Services, Logistics
    country              VARCHAR(30)   NOT NULL,
    payment_terms_days   INT           NOT NULL,   -- invoice is due this many days after invoice_date
    early_discount_pct   DECIMAL(4,2)  NOT NULL,   -- e.g. 2.00 = 2% discount for paying early (0 = none)
    early_discount_days  INT           NOT NULL    -- discount applies if paid within this many days of invoice_date
);

-- Invoices received from vendors
CREATE TABLE invoices (
    invoice_id      INT            NOT NULL PRIMARY KEY,
    invoice_number  VARCHAR(30)    NOT NULL,       -- number printed on the vendor's invoice
    vendor_id       INT            NOT NULL REFERENCES vendors(vendor_id),
    invoice_date    DATE           NOT NULL,
    due_date        DATE           NOT NULL,
    invoice_amount  DECIMAL(14,2)  NOT NULL,       -- in INR
    status          VARCHAR(10)    NOT NULL        -- 'Paid' or 'Open'
);

-- Payments made against invoices
CREATE TABLE payments (
    payment_id      INT            NOT NULL PRIMARY KEY,
    invoice_id      INT            NOT NULL REFERENCES invoices(invoice_id),
    payment_date    DATE           NOT NULL,
    amount_paid     DECIMAL(14,2)  NOT NULL,       -- cash actually paid (after any discount)
    discount_taken  DECIMAL(14,2)  NOT NULL        -- early-payment discount captured on this invoice
);
GO

/*
 NOTE: invoice_number is deliberately NOT unique. In real AP data the same
 vendor invoice can be keyed in twice, and finding those is Query 03.
*/
