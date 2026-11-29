/*
===============================================================================
 File    : load_data.sql
 Purpose : Loads the three CSV files into the tables created by schema.sql.

 BEFORE YOU RUN: change @path below to the folder where you saved the CSVs.
 Use the full Windows path and end it with a backslash, for example:
     C:\Users\Akash\Documents\ap-invoice-vendor-analytics-sql\data\

 If BULK INSERT gives "Cannot bulk load ... operating system error 5 (Access denied)":
   SQL Server runs as its own Windows service and cannot read some folders
   (like Desktop or Downloads). Move the data folder to C:\sql_data\ and use that path.

 Still failing? Use the no-code alternative at the bottom of this file.
===============================================================================
*/

USE ap_analytics;
GO

DECLARE @path NVARCHAR(300) = N'C:\sql_data\';      -- <-- CHANGE THIS
DECLARE @sql  NVARCHAR(MAX);

-- Clear tables first (child tables before parent) so the script can be re-run
DELETE FROM payments;
DELETE FROM invoices;
DELETE FROM vendors;

SET @sql = N'BULK INSERT vendors  FROM ''' + @path + N'vendors.csv''
             WITH (FIRSTROW = 2, FIELDTERMINATOR = '','', ROWTERMINATOR = ''0x0a'', TABLOCK);';
EXEC sp_executesql @sql;

SET @sql = N'BULK INSERT invoices FROM ''' + @path + N'invoices.csv''
             WITH (FIRSTROW = 2, FIELDTERMINATOR = '','', ROWTERMINATOR = ''0x0a'', TABLOCK);';
EXEC sp_executesql @sql;

SET @sql = N'BULK INSERT payments FROM ''' + @path + N'payments.csv''
             WITH (FIRSTROW = 2, FIELDTERMINATOR = '','', ROWTERMINATOR = ''0x0a'', TABLOCK);';
EXEC sp_executesql @sql;
GO

-- Sanity check: you should see 48 vendors, 5000 invoices, 4748 payments
SELECT 'vendors'  AS table_name, COUNT(*) AS row_count FROM vendors
UNION ALL
SELECT 'invoices', COUNT(*) FROM invoices
UNION ALL
SELECT 'payments', COUNT(*) FROM payments;
GO

/*
-------------------------------------------------------------------------------
 NO-CODE ALTERNATIVE (works on every machine)
 In SSMS: right-click the database  ap_analytics  >  Tasks  >  Import Flat File...
   1. Pick vendors.csv, name the new table  vendors_import, click Next through the steps.
   2. Repeat for invoices.csv and payments.csv.
 This wizard creates its own tables, so skip schema.sql's CREATE TABLE statements
 and change the table names in the queries, OR load into the tables from
 schema.sql with:  INSERT INTO vendors SELECT * FROM vendors_import;
-------------------------------------------------------------------------------
*/
