-- =====================================================================
-- Project 2 - Financial Performance Analysis
-- Step 3: database + table definitions (MySQL 8.0)
-- In MySQL, "schema" and "database" mean the same thing.
-- =====================================================================

DROP DATABASE IF EXISTS finance;
CREATE DATABASE finance
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;
USE finance;

-- ---------------------------------------------------------------------
-- 1. customers  (parent table)
-- ---------------------------------------------------------------------
CREATE TABLE customers (
    customer_id    VARCHAR(10)  NOT NULL,
    customer_name  VARCHAR(100) NOT NULL,
    segment        VARCHAR(20)  NOT NULL,
    join_date      DATE         NOT NULL,
    region         VARCHAR(10)  NOT NULL,
    status         VARCHAR(10)  NOT NULL,
    PRIMARY KEY (customer_id),
    CONSTRAINT chk_cust_segment CHECK (segment IN ('Retail','Enterprise','Online')),
    CONSTRAINT chk_cust_region  CHECK (region  IN ('North','South','East','West')),
    CONSTRAINT chk_cust_status  CHECK (status  IN ('Active','Inactive'))
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 2. vendors  (parent table)
-- ---------------------------------------------------------------------
CREATE TABLE vendors (
    vendor_id    VARCHAR(10)  NOT NULL,
    vendor_name  VARCHAR(100) NOT NULL,
    category     VARCHAR(20)  NOT NULL,
    region       VARCHAR(10)  NOT NULL,
    active       CHAR(1)      NOT NULL,
    PRIMARY KEY (vendor_id),
    CONSTRAINT chk_vend_category CHECK (category IN ('Consulting','Rent','Services','Supplies','Utilities')),
    CONSTRAINT chk_vend_region   CHECK (region   IN ('North','South','East','West')),
    CONSTRAINT chk_vend_active   CHECK (active   IN ('Y','N'))
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 3. headcount
-- ---------------------------------------------------------------------
CREATE TABLE headcount (
    employee_id      VARCHAR(10)  NOT NULL,
    employee_name    VARCHAR(100) NOT NULL,
    business_unit    VARCHAR(20)  NOT NULL,
    join_date        DATE         NOT NULL,
    status           VARCHAR(10)  NOT NULL,
    region           VARCHAR(10)  NOT NULL,
    cost_to_company  INT          NOT NULL,
    PRIMARY KEY (employee_id),
    CONSTRAINT chk_hc_bu     CHECK (business_unit IN ('Enterprise','Retail','Online')),
    CONSTRAINT chk_hc_status CHECK (status        IN ('Active','Inactive')),
    CONSTRAINT chk_hc_region CHECK (region        IN ('North','South','East','West')),
    CONSTRAINT chk_hc_ctc    CHECK (cost_to_company > 0)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 4. budget  (one row per year + month + business unit)
-- ---------------------------------------------------------------------
CREATE TABLE budget (
    year              SMALLINT       NOT NULL,
    month             TINYINT        NOT NULL,
    business_unit     VARCHAR(20)    NOT NULL,
    budgeted_revenue  DECIMAL(14,2)  NOT NULL,
    budgeted_expense  DECIMAL(14,2)  NOT NULL,
    PRIMARY KEY (year, month, business_unit),
    CONSTRAINT chk_bud_month   CHECK (month BETWEEN 1 AND 12),
    CONSTRAINT chk_bud_bu      CHECK (business_unit IN ('Enterprise','Retail','Online')),
    CONSTRAINT chk_bud_revenue CHECK (budgeted_revenue >= 0),
    CONSTRAINT chk_bud_expense CHECK (budgeted_expense >= 0)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 5. financial_transactions  (child table)
--    customer_id and vendor_id are NULLable: many transactions have none.
-- ---------------------------------------------------------------------
CREATE TABLE financial_transactions (
    transaction_id    VARCHAR(12)    NOT NULL,
    transaction_date  DATE           NOT NULL,
    amount            DECIMAL(14,2)  NOT NULL,
    account_type      VARCHAR(15)    NOT NULL,
    category          VARCHAR(20)    NOT NULL,
    business_unit     VARCHAR(20)    NOT NULL,
    region            VARCHAR(10)    NOT NULL,
    customer_id       VARCHAR(10)    NULL,
    vendor_id         VARCHAR(10)    NULL,
    description       VARCHAR(255)   NULL,
    PRIMARY KEY (transaction_id),
    KEY idx_ft_date     (transaction_date),
    KEY idx_ft_customer (customer_id),
    KEY idx_ft_vendor   (vendor_id),
    CONSTRAINT fk_ft_customer FOREIGN KEY (customer_id) REFERENCES customers (customer_id),
    CONSTRAINT fk_ft_vendor   FOREIGN KEY (vendor_id)   REFERENCES vendors (vendor_id),
    CONSTRAINT chk_ft_account CHECK (account_type  IN ('Revenue','Expense','Asset','Liability','Equity')),
    CONSTRAINT chk_ft_bu      CHECK (business_unit IN ('Enterprise','Retail','Online')),
    CONSTRAINT chk_ft_region  CHECK (region        IN ('North','South','East','West'))
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- Check that everything was created
-- ---------------------------------------------------------------------
SHOW TABLES;
DESCRIBE customers;
DESCRIBE vendors;
DESCRIBE headcount;
DESCRIBE budget;
DESCRIBE financial_transactions;
SELECT COUNT(*) FROM finance.customers;
SELECT COUNT(*) FROM finance.vendors;
SELECT COUNT(*) FROM finance.headcount;
SELECT COUNT(*) FROM finance.budget;
SELECT COUNT(*) FROM finance.financial_transactions;