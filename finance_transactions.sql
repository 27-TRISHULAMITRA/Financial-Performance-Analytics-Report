
USE finance;

-- ---------------------------------------------------------------------
-- STEP 1. The parent tables MUST be loaded first.
--         Expected: customers 400, vendors 120.
--         If either is 0, import it (wizard, "Use existing table") BEFORE going on.
-- ---------------------------------------------------------------------
SELECT 'customers' AS tbl, COUNT(*) AS n FROM customers
UNION ALL
SELECT 'vendors', COUNT(*) FROM vendors;

-- ---------------------------------------------------------------------
-- STEP 2. Create an all-text staging table (no keys, so nothing can be rejected)
-- ---------------------------------------------------------------------
CREATE TABLE ft_stage (
    transaction_id   VARCHAR(255),
    transaction_date VARCHAR(255),
    amount           VARCHAR(255),
    account_type     VARCHAR(255),
    category         VARCHAR(255),
    business_unit    VARCHAR(255),
    region           VARCHAR(255),
    customer_id      VARCHAR(255),
    vendor_id        VARCHAR(255),
    description      VARCHAR(255)
);
-- ---------------------------------------------------------------------
-- STEP 4. Check the finance_clean data. 
-- Expected: 10400 rows, 4886 blank customers,
-- 6275 blank vendors, and ZERO unmatched IDs in the last two queries.
-- ---------------------------------------------------------------------
SELECT COUNT(*)                                    AS staged_rows,
       SUM(TRIM(customer_id) = '' OR customer_id IS NULL) AS blank_customers,
       SUM(TRIM(vendor_id)   = '' OR vendor_id   IS NULL) AS blank_vendors
FROM finance.financial_transaction_clean;

-- customer IDs in the file that do not exist in customers (should be empty)
SELECT DISTINCT s.customer_id
FROM finance.financial_transaction_clean s
LEFT JOIN finance.customers c ON c.customer_id = TRIM(s.customer_id)
WHERE TRIM(s.customer_id) <> '' AND s.customer_id IS NOT NULL AND c.customer_id IS NULL;

-- vendor IDs in the file that do not exist in vendors (should be empty)
SELECT DISTINCT s.vendor_id
FROM finance.financial_transaction_clean s
LEFT JOIN finance.vendors v ON v.vendor_id = TRIM(s.vendor_id)
WHERE TRIM(s.vendor_id) <> '' AND s.vendor_id IS NOT NULL AND v.vendor_id IS NULL;

-- ---------------------------------------------------------------------
-- STEP 5. Empty the target and move the data across.
--         Blank IDs become real NULLs; spaces and the Windows line-end
--         character are removed.
-- ---------------------------------------------------------------------
TRUNCATE TABLE financial_transactions;

INSERT INTO financial_transactions
    (transaction_id, transaction_date, amount, account_type, category,
     business_unit, region, customer_id, vendor_id, description)
SELECT TRIM(transaction_id),
       STR_TO_DATE(TRIM(transaction_date), '%Y-%m-%d'),
       CAST(TRIM(amount) AS DECIMAL(14,2)),
       TRIM(account_type),
       TRIM(category),
       TRIM(business_unit),
       TRIM(region),
       NULLIF(TRIM(customer_id), ''),
       NULLIF(TRIM(vendor_id), ''),
       TRIM(TRAILING CHAR(13) FROM description)
FROM finance.financial_transaction_clean;

-- ---------------------------------------------------------------------
-- STEP 6. Verify, then remove the staging table
-- ---------------------------------------------------------------------

SELECT 'customers' AS tbl, COUNT(*) AS n FROM finance.customers
UNION ALL SELECT 'vendors', COUNT(*) FROM finance.vendors
UNION ALL SELECT 'headcount', COUNT(*) FROM finance.headcount
UNION ALL SELECT 'budget', COUNT(*) FROM finance.budget;

DROP TABLE finance.financial_transaction_clean;
DROP TABLE ft_stage;
