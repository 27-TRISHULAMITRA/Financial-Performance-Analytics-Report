-- =====================================================================
-- Project 2 - Financial Performance Analysis
-- SQL queries (MySQL 8.0)   |   run after the five tables are loaded
-- Definitions used throughout:
--   Revenue  = SUM(amount) where account_type = 'Revenue'      (positive)
--   Expense  = -SUM(amount) where account_type = 'Expense'     (amounts are stored negative)
--   Profit   = Revenue - Expense
-- Expected results (from the source data) are given in the comments.
-- =====================================================================
USE finance;

-- =====================================================================
-- PART A. POST-LOAD VALIDATION  (Step 4)
-- =====================================================================

-- A1. Row counts                      -- 400 / 120 / 200 / 72 / 10400
SELECT 'customers' AS tbl, COUNT(*) AS n FROM customers
UNION ALL SELECT 'vendors', COUNT(*) FROM vendors
UNION ALL SELECT 'headcount', COUNT(*) FROM headcount
UNION ALL SELECT 'budget', COUNT(*) FROM budget
UNION ALL SELECT 'financial_transactions', COUNT(*) FROM financial_transactions;

-- A2. Sample records
SELECT * FROM financial_transactions ORDER BY transaction_id LIMIT 5;
SELECT * FROM customers ORDER BY customer_id LIMIT 5;

-- A3. Primary keys: duplicates (every query should return 0 rows)
SELECT transaction_id, COUNT(*) FROM financial_transactions GROUP BY transaction_id HAVING COUNT(*) > 1;
SELECT customer_id,    COUNT(*) FROM customers              GROUP BY customer_id    HAVING COUNT(*) > 1;
SELECT vendor_id,      COUNT(*) FROM vendors                GROUP BY vendor_id      HAVING COUNT(*) > 1;
SELECT employee_id,    COUNT(*) FROM headcount              GROUP BY employee_id    HAVING COUNT(*) > 1;
SELECT year, month, business_unit, COUNT(*) FROM budget GROUP BY year, month, business_unit HAVING COUNT(*) > 1;

-- A4. Foreign keys: orphan rows (should return 0)
SELECT COUNT(*) AS orphan_customers
FROM financial_transactions t
LEFT JOIN customers c ON t.customer_id = c.customer_id
WHERE t.customer_id IS NOT NULL AND c.customer_id IS NULL;

SELECT COUNT(*) AS orphan_vendors
FROM financial_transactions t
LEFT JOIN vendors v ON t.vendor_id = v.vendor_id
WHERE t.vendor_id IS NOT NULL AND v.vendor_id IS NULL;

-- A5. Missing IDs                      -- customer NULL 4886, vendor NULL 6275
SELECT SUM(customer_id IS NULL) AS null_customer_id,
       SUM(vendor_id   IS NULL) AS null_vendor_id
FROM financial_transactions;

-- A6. Missing IDs by account type: revenue rows should have a customer,
--     expense rows should have a vendor (both counts below should be 0)
SELECT SUM(account_type = 'Revenue' AND customer_id IS NULL) AS revenue_without_customer,
       SUM(account_type = 'Expense' AND vendor_id   IS NULL) AS expense_without_vendor
FROM financial_transactions;

-- A7. Date range                       -- 2022-01-01 to 2023-12-30
SELECT MIN(transaction_date), MAX(transaction_date) FROM financial_transactions;

-- A8. Sign logic: expenses negative, revenue positive (should be 0)
SELECT COUNT(*) AS sign_errors
FROM financial_transactions
WHERE (account_type = 'Expense' AND amount > 0)
   OR (account_type = 'Revenue' AND amount < 0);

-- A9. Transactions dated before the customer joined (should be 0)
SELECT COUNT(*) AS before_join_date
FROM financial_transactions t
JOIN customers c ON t.customer_id = c.customer_id
WHERE t.transaction_date < c.join_date;

-- A10. Distinct category values
SELECT account_type, COUNT(*) FROM financial_transactions GROUP BY account_type;
SELECT business_unit, COUNT(*) FROM financial_transactions GROUP BY business_unit;
SELECT region, COUNT(*) FROM financial_transactions GROUP BY region;


-- =====================================================================
-- PART B. CORE KPIs: Revenue, Expense, Profit, Margin
-- =====================================================================

-- B1. Overall KPIs                     -- revenue 864,608,592.20 | expense 167,741,299.80 | profit 696,867,292.40
SELECT ROUND(SUM(CASE WHEN account_type = 'Revenue' THEN amount END), 2)        AS revenue,
       ROUND(-SUM(CASE WHEN account_type = 'Expense' THEN amount END), 2)       AS expense,
       ROUND(SUM(CASE WHEN account_type IN ('Revenue','Expense') THEN amount END), 2) AS profit,
       ROUND(100 * SUM(CASE WHEN account_type IN ('Revenue','Expense') THEN amount END)
                 / SUM(CASE WHEN account_type = 'Revenue' THEN amount END), 1)  AS profit_margin_pct
FROM financial_transactions;

-- B2. By business unit                 -- Enterprise / Online / Retail
SELECT business_unit,
       ROUND(SUM(CASE WHEN account_type = 'Revenue' THEN amount END), 2)  AS revenue,
       ROUND(-SUM(CASE WHEN account_type = 'Expense' THEN amount END), 2) AS expense,
       ROUND(SUM(CASE WHEN account_type IN ('Revenue','Expense') THEN amount END), 2) AS profit
FROM financial_transactions
GROUP BY business_unit
ORDER BY profit DESC;

-- B3. By year                          -- revenue 2022: 377,426,130.13 | 2023: 487,182,462.07
SELECT YEAR(transaction_date) AS yr,
       ROUND(SUM(CASE WHEN account_type = 'Revenue' THEN amount END), 2)  AS revenue,
       ROUND(-SUM(CASE WHEN account_type = 'Expense' THEN amount END), 2) AS expense,
       ROUND(SUM(CASE WHEN account_type IN ('Revenue','Expense') THEN amount END), 2) AS profit
FROM financial_transactions
GROUP BY YEAR(transaction_date)
ORDER BY yr;

-- B4. Monthly trend
SELECT DATE_FORMAT(transaction_date, '%Y-%m') AS ym,
       ROUND(SUM(CASE WHEN account_type = 'Revenue' THEN amount END), 2)  AS revenue,
       ROUND(-SUM(CASE WHEN account_type = 'Expense' THEN amount END), 2) AS expense,
       ROUND(SUM(CASE WHEN account_type IN ('Revenue','Expense') THEN amount END), 2) AS profit
FROM financial_transactions
GROUP BY DATE_FORMAT(transaction_date, '%Y-%m')
ORDER BY ym;

-- B5. Quarterly trend
SELECT YEAR(transaction_date) AS yr, QUARTER(transaction_date) AS qtr,
       ROUND(SUM(CASE WHEN account_type = 'Revenue' THEN amount END), 2)  AS revenue,
       ROUND(-SUM(CASE WHEN account_type = 'Expense' THEN amount END), 2) AS expense,
       ROUND(SUM(CASE WHEN account_type IN ('Revenue','Expense') THEN amount END), 2) AS profit
FROM financial_transactions
GROUP BY YEAR(transaction_date), QUARTER(transaction_date)
ORDER BY yr, qtr;

-- B6. By region
SELECT region,
       ROUND(SUM(CASE WHEN account_type = 'Revenue' THEN amount END), 2)  AS revenue,
       ROUND(-SUM(CASE WHEN account_type = 'Expense' THEN amount END), 2) AS expense,
       ROUND(SUM(CASE WHEN account_type IN ('Revenue','Expense') THEN amount END), 2) AS profit
FROM financial_transactions
GROUP BY region
ORDER BY profit DESC;

-- B7. Expense by category              -- top: Other 29.96M, Marketing 28.96M, Utilities 28.38M
SELECT category,
       COUNT(*)                   AS transactions,
       ROUND(-SUM(amount), 2)     AS expense,
       ROUND(-AVG(amount), 2)     AS avg_expense
FROM financial_transactions
WHERE account_type = 'Expense'
GROUP BY category
ORDER BY expense DESC;


-- =====================================================================
-- PART C. BUDGET vs ACTUAL
-- =====================================================================

-- C1. Monthly variance by business unit (actual - budget)
--     Positive revenue variance = over-achieved; positive expense variance = overrun.
WITH actual AS (
    SELECT YEAR(transaction_date)  AS yr,
           MONTH(transaction_date) AS mth,
           business_unit,
           SUM(CASE WHEN account_type = 'Revenue' THEN amount ELSE 0 END)  AS revenue,
           -SUM(CASE WHEN account_type = 'Expense' THEN amount ELSE 0 END) AS expense
    FROM financial_transactions
    GROUP BY YEAR(transaction_date), MONTH(transaction_date), business_unit
)
SELECT b.year, b.month, b.business_unit,
       b.budgeted_revenue,
       ROUND(a.revenue, 2)                                          AS actual_revenue,
       ROUND(a.revenue - b.budgeted_revenue, 2)                     AS revenue_variance,
       ROUND(100 * (a.revenue - b.budgeted_revenue) / b.budgeted_revenue, 1) AS revenue_var_pct,
       b.budgeted_expense,
       ROUND(a.expense, 2)                                          AS actual_expense,
       ROUND(a.expense - b.budgeted_expense, 2)                     AS expense_variance,
       ROUND(100 * (a.expense - b.budgeted_expense) / b.budgeted_expense, 1) AS expense_var_pct,
       CASE WHEN a.expense > b.budgeted_expense THEN 'Over budget' ELSE 'Within budget' END AS expense_status
FROM budget b
LEFT JOIN actual a
       ON a.yr = b.year AND a.mth = b.month AND a.business_unit = b.business_unit
ORDER BY b.year, b.month, b.business_unit;

-- C2. Variance by business unit (all months)
--     Budget totals: revenue 135,813,984 | expense 104,265,269
WITH actual AS (
    SELECT business_unit,
           SUM(CASE WHEN account_type = 'Revenue' THEN amount ELSE 0 END)  AS revenue,
           -SUM(CASE WHEN account_type = 'Expense' THEN amount ELSE 0 END) AS expense
    FROM financial_transactions
    GROUP BY business_unit
),
bud AS (
    SELECT business_unit,
           SUM(budgeted_revenue) AS budgeted_revenue,
           SUM(budgeted_expense) AS budgeted_expense
    FROM budget
    GROUP BY business_unit
)
SELECT b.business_unit,
       b.budgeted_revenue, ROUND(a.revenue, 2) AS actual_revenue,
       ROUND(a.revenue - b.budgeted_revenue, 2) AS revenue_variance,
       b.budgeted_expense, ROUND(a.expense, 2) AS actual_expense,
       ROUND(a.expense - b.budgeted_expense, 2) AS expense_variance,
       ROUND(100 * a.expense / b.budgeted_expense, 1) AS budget_utilisation_pct
FROM bud b
JOIN actual a ON a.business_unit = b.business_unit;

-- C3. Months where actual expense exceeded budget, by business unit
WITH actual AS (
    SELECT YEAR(transaction_date) AS yr, MONTH(transaction_date) AS mth, business_unit,
           -SUM(CASE WHEN account_type = 'Expense' THEN amount ELSE 0 END) AS expense
    FROM financial_transactions
    GROUP BY YEAR(transaction_date), MONTH(transaction_date), business_unit
)
SELECT b.business_unit,
       SUM(a.expense > b.budgeted_expense) AS months_over_budget,
       COUNT(*)                            AS months_total
FROM budget b
JOIN actual a ON a.yr = b.year AND a.mth = b.month AND a.business_unit = b.business_unit
GROUP BY b.business_unit;


-- =====================================================================
-- PART D. CUSTOMERS AND VENDORS
-- =====================================================================

-- D1. Top 10 customers by revenue      -- #1 CUST10043 (about 4.24M), #2 CUST10307, #3 CUST10237
SELECT c.customer_id, c.customer_name, c.segment, c.region,
       COUNT(*)                  AS transactions,
       ROUND(SUM(t.amount), 2)   AS revenue
FROM financial_transactions t
JOIN customers c ON c.customer_id = t.customer_id
WHERE t.account_type = 'Revenue'
GROUP BY c.customer_id, c.customer_name, c.segment, c.region
ORDER BY revenue DESC
LIMIT 10;

-- D2. Customer concentration: share of revenue from the top 10 customers
WITH rev AS (
    SELECT customer_id, SUM(amount) AS revenue
    FROM financial_transactions
    WHERE account_type = 'Revenue' AND customer_id IS NOT NULL
    GROUP BY customer_id
),
top10 AS (SELECT revenue FROM rev ORDER BY revenue DESC LIMIT 10)
SELECT ROUND(100 * (SELECT SUM(revenue) FROM top10) / (SELECT SUM(revenue) FROM rev), 2) AS top10_share_pct;

-- D3. Revenue per customer by segment
SELECT c.segment,
       COUNT(DISTINCT c.customer_id)                         AS customers,
       ROUND(SUM(t.amount), 2)                               AS revenue,
       ROUND(SUM(t.amount) / COUNT(DISTINCT c.customer_id), 2) AS revenue_per_customer
FROM customers c
JOIN financial_transactions t ON t.customer_id = c.customer_id AND t.account_type = 'Revenue'
GROUP BY c.segment
ORDER BY revenue_per_customer DESC;

-- D4. Inactive customers that still generate revenue
SELECT c.customer_id, c.customer_name, c.status, ROUND(SUM(t.amount), 2) AS revenue
FROM customers c
JOIN financial_transactions t ON t.customer_id = c.customer_id AND t.account_type = 'Revenue'
WHERE c.status = 'Inactive'
GROUP BY c.customer_id, c.customer_name, c.status
ORDER BY revenue DESC;

-- D5. Top 10 costliest vendors
SELECT v.vendor_id, v.vendor_name, v.category, v.region, v.active,
       COUNT(*)                   AS transactions,
       ROUND(-SUM(t.amount), 2)   AS spend
FROM financial_transactions t
JOIN vendors v ON v.vendor_id = t.vendor_id
WHERE t.account_type = 'Expense'
GROUP BY v.vendor_id, v.vendor_name, v.category, v.region, v.active
ORDER BY spend DESC
LIMIT 10;

-- D6. Spend by vendor category
SELECT v.category, COUNT(DISTINCT v.vendor_id) AS vendors,
       ROUND(-SUM(t.amount), 2) AS spend
FROM financial_transactions t
JOIN vendors v ON v.vendor_id = t.vendor_id
WHERE t.account_type = 'Expense'
GROUP BY v.category
ORDER BY spend DESC;

-- D7. Spend with inactive vendors (active = 'N')
SELECT v.vendor_id, v.vendor_name, ROUND(-SUM(t.amount), 2) AS spend
FROM vendors v
JOIN financial_transactions t ON t.vendor_id = v.vendor_id AND t.account_type = 'Expense'
WHERE v.active = 'N'
GROUP BY v.vendor_id, v.vendor_name
ORDER BY spend DESC;


-- =====================================================================
-- PART E. HEADCOUNT COST AND PRODUCTIVITY
-- =====================================================================

-- E1. Headcount and cost by business unit
--     Enterprise 59 | Online 75 | Retail 66 ; active 186, inactive 14
SELECT business_unit,
       COUNT(*)                                  AS employees,
       SUM(status = 'Active')                    AS active_employees,
       SUM(cost_to_company)                      AS total_ctc,
       ROUND(AVG(cost_to_company), 0)            AS avg_ctc,
       ROUND(SUM(CASE WHEN status = 'Active' THEN cost_to_company END)
             / NULLIF(SUM(status = 'Active'), 0), 0) AS cost_per_active_employee
FROM headcount
GROUP BY business_unit
ORDER BY total_ctc DESC;

-- E2. Headcount and cost by region
SELECT region, COUNT(*) AS employees, SUM(cost_to_company) AS total_ctc,
       ROUND(AVG(cost_to_company), 0) AS avg_ctc
FROM headcount
GROUP BY region
ORDER BY total_ctc DESC;

-- E3. Productivity: revenue and profit per active employee, by business unit
WITH fin AS (
    SELECT business_unit,
           SUM(CASE WHEN account_type = 'Revenue' THEN amount ELSE 0 END) AS revenue,
           SUM(CASE WHEN account_type IN ('Revenue','Expense') THEN amount ELSE 0 END) AS profit
    FROM financial_transactions
    GROUP BY business_unit
),
hc AS (
    SELECT business_unit, SUM(status = 'Active') AS active_employees
    FROM headcount
    GROUP BY business_unit
)
SELECT f.business_unit, h.active_employees,
       ROUND(f.revenue / h.active_employees, 0) AS revenue_per_employee,
       ROUND(f.profit  / h.active_employees, 0) AS profit_per_employee
FROM fin f
JOIN hc h ON h.business_unit = f.business_unit;


-- =====================================================================
-- PART F. DATA INTEGRITY AND OUTLIERS
-- =====================================================================

-- F1. Amount outliers by account type, Tukey 1.5 x IQR
--     Same method as the Excel parameters sheet (QUARTILE.INC).
--     Expected: 65 rows (14 Expense, 51 Revenue)
WITH ranked AS (
    SELECT transaction_id, account_type, amount,
           ROW_NUMBER() OVER (PARTITION BY account_type ORDER BY amount) AS rn,
           COUNT(*)     OVER (PARTITION BY account_type)                  AS n
    FROM financial_transactions
    WHERE account_type IN ('Expense','Revenue')
),
pos AS (
    SELECT account_type,
           1 + (MAX(n) - 1) * 0.25 AS pos1,
           1 + (MAX(n) - 1) * 0.75 AS pos3
    FROM ranked
    GROUP BY account_type
),
q AS (
    SELECT p.account_type,
           MAX(CASE WHEN r.rn = FLOOR(p.pos1)     THEN r.amount END)
         + (p.pos1 - FLOOR(p.pos1))
           * (MAX(CASE WHEN r.rn = FLOOR(p.pos1) + 1 THEN r.amount END)
            - MAX(CASE WHEN r.rn = FLOOR(p.pos1)     THEN r.amount END)) AS q1,
           MAX(CASE WHEN r.rn = FLOOR(p.pos3)     THEN r.amount END)
         + (p.pos3 - FLOOR(p.pos3))
           * (MAX(CASE WHEN r.rn = FLOOR(p.pos3) + 1 THEN r.amount END)
            - MAX(CASE WHEN r.rn = FLOOR(p.pos3)     THEN r.amount END)) AS q3
    FROM pos p
    JOIN ranked r ON r.account_type = p.account_type
    GROUP BY p.account_type, p.pos1, p.pos3
)
SELECT r.account_type, COUNT(*) AS outliers
FROM ranked r
JOIN q ON q.account_type = r.account_type
WHERE r.amount < q.q1 - 1.5 * (q.q3 - q.q1)
   OR r.amount > q.q3 + 1.5 * (q.q3 - q.q1)
GROUP BY r.account_type;

-- F2. Integrity summary in one table (every line should be 0, except the two 'not provided' lines)
SELECT 'sign errors' AS check_name,
       SUM((account_type = 'Expense' AND amount > 0) OR (account_type = 'Revenue' AND amount < 0)) AS n
FROM financial_transactions
UNION ALL
SELECT 'revenue without customer', SUM(account_type = 'Revenue' AND customer_id IS NULL) FROM financial_transactions
UNION ALL
SELECT 'expense without vendor',   SUM(account_type = 'Expense' AND vendor_id IS NULL)   FROM financial_transactions
UNION ALL
SELECT 'transactions without customer (information only)', SUM(customer_id IS NULL) FROM financial_transactions
UNION ALL
SELECT 'transactions without vendor (information only)',   SUM(vendor_id   IS NULL) FROM financial_transactions;
