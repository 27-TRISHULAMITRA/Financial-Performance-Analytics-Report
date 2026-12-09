# 💰 **Financial Performance Analytics Report: Profitability, Budget Control & Productivity**

> **Role:** Data Analyst, Financial Analytics Consultant
> **Industry:** Finance
> **Tools:** Excel · SQL (MySQL) · Python · Statistics · Power BI

---

## 📌 Project Overview
An end-to-end financial analysis of **10,400 ledger transactions (Jan 2022 to Dec 2023)** across 3 business units and 4 regions. The workflow cleans and validates the data in Excel, loads it into MySQL, tests it statistically in Python, and presents a 4-page executive dashboard in Power BI. It answers four questions leadership asks of every finance report: **Are we profitable? Are we on budget? Where is the money going? Are our people productive?**

| Item | Value |
|---|---|
| Transactions | **10,400** (5,514 revenue, 4,125 expense, 761 asset / liability / equity) |
| Period | **1 Jan 2022 to 30 Dec 2023** (24 months) |
| Customers / Vendors / Employees | **400 / 120 / 200** |
| Budget rows | **72** (3 business units × 24 months) |
| Revenue / Expense / Profit | **864.6M / 167.7M / 696.9M** |
| Profit margin | **80.6%** |
| Revenue growth 2022 → 2023 | **+29.1%** (377.4M → 487.2M) |
| Expense growth 2022 → 2023 | **+0.02%** (83.86M → 83.88M) |
| Expense vs budget | **+60.9%** (167.7M vs 104.3M) |

### ⚠️ Data notes (read first)
- **The budget is on a different scale from the actuals.** Actual revenue is **6.4× the budgeted revenue** (864.6M vs 135.8M), and actual monthly expense does not follow the budget at all (correlation **-0.07**). Budget variances are reported as supplied, but the budget should be confirmed with its owner before any decision is based on it.
- **Headcount cost does not reconcile with the ledger.** Total cost to company is **222.8M** (taken as an annual figure, as CTC normally is). That is **2.7×** all ledger expenses (**83.9M a year**) and **17.6×** ledger Payroll (**12.7M a year**). Productivity ratios use the HR file as given.
- **The data looks synthetic or very uniform.** An 80.6% margin, near-equal splits across units, regions and categories, and no significant differences between groups are unusual for real company data. Findings are descriptive and should be re-run on production data.
- Asset, Liability and Equity rows (761) are balance-sheet entries and are **excluded** from revenue, expense and profit.

---

## 🛠️ Workflow
`Master_finance.xlsx → MySQL (finance database) → Python notebook → Power BI`

| Step | Tool | What was done | Output |
|---|---|---|---|
| **1. Clean and validate** | **Excel** | Added validation columns for primary keys, foreign keys, dates, sign logic (expenses negative, revenue positive), missing values and join dates; built a **Cleaning Log** and **DQ Summary**; flagged outliers with a Tukey 1.5 × IQR rule per account type | `Master_finance.xlsx` (8 sheets) |
| **2. Model and load** | **SQL (MySQL)** | Loaded 5 tables (`financial_transactions`, `customers`, `vendors`, `headcount`, `budget`) into a `finance` database; blank customer and vendor IDs kept as NULL, not invented | `finance` database |
| **3. Analyse and test** | **Python** | Connected with SQLAlchemy and PyMySQL, validated row counts, ran integrity checks, EDA and 9 charts, and 10 hypothesis tests | `Finance_performances_analysis.ipynb` |
| **4. Visualise** | **Power BI** | Built a star-schema model with 7 relationships and **46 DAX measures**, plus a 4-page executive dashboard | `Finance_performance_analytic_report.pbix` |

**Data model:** `financial_transaction_clean` (fact) linked to `Customers`, `Vendors`, `DimBusinessUnit` and `DimRegion`; `Budget` and `Headcount` link to `DimBusinessUnit` (and `Headcount` to `DimRegion`); a `Date` table supports time intelligence.

---

## 📐 KPI Definitions
| KPI | Definition | Value |
|---|---|---|
| Revenue | Sum of amounts where account type = Revenue | **864.6M** |
| Expense | Sum of Expense amounts, sign reversed | **167.7M** |
| Profit | Revenue − Expense | **696.9M** |
| Profit margin % | Profit / Revenue | **80.6%** |
| Revenue YoY % | (Revenue − same period last year) / same period last year | **+29.1%** (2023 vs 2022) |
| Expense variance % | (Actual expense − budget expense) / budget expense | **+60.9%** |
| Over-budget share | Unit-months with actual expense above budget / 72 | **69 of 72 (95.8%)** |
| Top 10 customer share | Revenue from top 10 customers / total revenue | **4.44%** |
| Top 10 vendor share | Expense to top 10 vendors / total expense | **15.23%** |
| Cost per active employee | Active cost to company / active headcount | **1.11M** |
| Revenue per active employee | Revenue / active headcount (186) | **4.65M** |

---

## ❓ 10 Business Questions & Reports

### Q1. Are we profitable?
- **Finding:** Yes. Revenue of **864.6M** against expense of **167.7M** gives a profit of **696.9M**, a margin of **80.6%**. Average revenue per transaction is **156.8K** against **40.7K** per expense transaction.
- **Report:** The business is strongly profitable on the data supplied. The margin is high enough that it should be verified against the full chart of accounts before it is quoted externally.

### Q2. How did performance change from 2022 to 2023?
- **Finding:** Revenue rose **+29.1%** (377.4M to 487.2M) while expense stayed flat (**+0.02%**). Profit grew **+37.4%** (293.6M to 403.3M) and the margin improved from **77.8% to 82.8%**. Monthly revenue climbs by about **0.93M a month** (r = 0.84, p < 0.001); monthly expense shows no trend (p = 0.75).
- **Report:** All of the profit growth comes from revenue. Costs were held flat, which is the main strength of the period.

### Q3. When is the business strongest and weakest?
- **Finding:** **Q4 2023** is the best quarter (revenue **145.0M**, profit **124.3M**) and **Q1 2022** the weakest (**74.2M**, profit 53.8M). Second-half 2023 revenue is **+30.9%** above the first half. The best month for profit is **Dec 2023 (46.5M)** and the worst is **Feb 2022 (16.7M)**.
- **Report:** Growth is steady and builds toward year-end. Plan cash and capacity for the Q3 and Q4 peak.

### Q4. Which business units and regions drive profit?
- **Finding:** Profit by unit: **Online 242.2M, Retail 230.3M, Enterprise 224.4M**. By region: **East 179.2M, West 174.8M, North 171.4M, South 171.4M**. Margins sit in a narrow 79.7% to 81.6% band.
- **Report:** No unit or region lags. Differences are not statistically significant (monthly profit by unit ANOVA p = 0.68).

### Q5. Are we overspending against budget?
- **Finding:** Yes. Actual expense of **167.7M is 60.9% above** the 104.3M budget. **69 of 72** unit-months exceeded budget. By unit: **Enterprise +69.8%, Retail +65.2%, Online +48.9%**. The overrun peaks in **April (+122.2%)** and is smallest in **September (+35.8%)** and **June (+39.9%)**.
- **Report:** The overspend is widespread, not isolated. Only three unit-months were under budget: Retail Jun 2022 (-5.6%), Online Sep 2022 (-23.9%) and Retail Feb 2023 (-10.7%).

### Q6. Can the budget be trusted?
- **Finding:** Not as it stands. Actual revenue is **6.4× budget** (5.5× in 2022 and 7.2× in 2023). Actual expense is flat near 7.0M a month, while budgeted expense moves independently of it (**r = -0.07**). Both gaps are statistically significant (paired t-tests, p < 0.001).
- **Report:** A budget this far from actuals cannot guide spending. Rebuild it from actual run-rates and have its owner sign off.

### Q7. Where does the money go?
- **Finding:** Expense is spread almost evenly: **Other 30.0M (17.9%), Marketing 29.0M (17.3%), Utilities 28.4M (16.9%), Supplies 27.7M (16.5%), Rent 27.4M (16.3%), Payroll 25.3M (15.1%)**. Category mix does not differ by business unit (chi-square p = 0.97).
- **Report:** No single category drives cost, so savings need to come from many small levers. The large "Other" bucket (17.9%) should be broken down into named categories.

### Q8. How concentrated is customer revenue?
- **Finding:** Low risk. The **top 10 customers bring 4.44%** of revenue (3.6M to 4.2M each). **372 of 400** customers generated revenue. The **28 inactive customers have no revenue**. By segment: Retail 37.0%, Online 32.5%, Enterprise 30.5%, with similar revenue per customer (**2.26M to 2.39M**).
- **Report:** Revenue is well diversified, and there is no dependency on a few accounts.

### Q9. Is there vendor risk?
- **Finding:** Yes. **12 inactive vendors received 16.89M, 10.1% of all expense** (the largest, Boyd, Lozano and Gomez, 2.68M). The **top 10 vendors take 15.23%** of expense (the largest, Crawford, Solis and Jackson, received 2.83M).
- **Report:** Payments to inactive vendors are the clearest control gap in the data. Audit them first, then review contracts with the largest vendors.

### Q10. Are our people productive, and is any region different?
- **Finding:** Cost per active employee is similar everywhere (**1.07M to 1.15M**; 1.11M overall; ANOVA p = 0.70 by unit and 0.79 by region). Revenue per active employee: **Enterprise 4.9M, Retail 4.7M, Online 4.4M**. **North is the outlier:** **3.7M** revenue per employee against about **5.1M** in East, South and West, because it has **58 active employees (31% of 186)** against 42 to 44 elsewhere, for similar revenue.
- **Report:** Staffing, not pay, explains the gap. Review North's workload before adding headcount.

---

## 📊 Dashboards

### Page 1: Executive Summary — *"Are we profitable and on track?"*

> <img width="1341" height="738" alt="Screenshot 2026-12-05 134431" src="https://github.com/user-attachments/assets/36bcb878-f3ba-465a-80f0-63ed8a6ddf45" />

----

| Revenue | Expense | Profit | Margin | Expense vs budget | Cost / active employee |
|---|---|---|---|---|---|
| 864.6M | 167.7M | 696.9M | 80.6% | +60.9% | 1.11M |

| | |
|---|---|
| 💼 **Business insight** | Revenue grew **29.1%** year on year while expense stayed flat, lifting profit **37.4%** to 403.3M in 2023. Profit is even across units (**Online 242M, Retail 230M, Enterprise 224M**) and regions (**East 179M, West 175M, North 171M, South 171M**). The one watch item is expense running 60.9% above the supplied budget. |
| 📈 **Statistical insight** | Monthly revenue trends up by **0.93M per month** (r = 0.84, p < 0.001); expense has no trend (p = 0.75). Revenue varies more from month to month (CV **21.7%**) than expense (**8.0%**). Differences in monthly profit between units are not significant (ANOVA p = 0.68). |

---

### Page 2: Budget vs Actual — *"Where are we overspending?"*

> <img width="1360" height="751" alt="Screenshot 2026-12-05 170145" src="https://github.com/user-attachments/assets/91870cab-471c-4f69-a0cb-510c0db8bbab" />

---

| Expense variance | Revenue vs budget | Unit-months over budget | Budget utilisation |
|---|---|---|---|
| +60.9% | 6.4× | 69 of 72 | 160.9% |

| | |
|---|---|
| 💼 **Business insight** | Every business unit is over budget: **Enterprise +69.8%, Retail +65.2%, Online +48.9%**. The gap peaks in **April (+122.2%)** and is lowest in **September (+35.8%)**. Spend by category is even (Payroll 25.3M to Other 30.0M), so no single category explains the overrun. Budgets are not set by category, so category overspend cannot be measured. |
| 📈 **Statistical insight** | Paired t-tests show actual differs from budget for revenue (**t = 30.95, p < 0.001, d = 3.65**) and expense (**t = 16.54, p < 0.001, d = 1.95**). Actual expense is uncorrelated with budgeted expense (**r = -0.07**), while revenue correlates moderately (**r = 0.51**), which points to a budget-setting problem, not a spending problem alone. |

---

### Page 3: Customers & Vendors — *"Who are our most valuable customers and costliest vendors?"*

<img width="1385" height="755" alt="Screenshot 2026-12-07 202139" src="https://github.com/user-attachments/assets/931873a6-f262-4bb0-a75c-9be0bee5ff81" />

---

| Top 10 customer share | Top 10 vendor share | Spend with inactive vendors | Inactive customers with revenue |
|---|---|---|---|
| 4.44% | 15.23% | 16.89M | 0 of 28 |

| | |
|---|---|
| 💼 **Business insight** | Customer revenue is diversified: the largest customer brings **4.24M (0.5%)** and the top 10 only **4.44%**. Vendor spend is more concentrated (**15.23%** in the top 10). **16.89M (10.1% of expense)** went to **12 inactive vendors**, the main risk on this page. |
| 📈 **Statistical insight** | Revenue per customer is almost identical across segments (**Enterprise 2.31M, Online 2.26M, Retail 2.39M**), and segment is unrelated to customer status (chi-square p = 0.46). Revenue per transaction does not differ between Enterprise and Retail customers (Welch p = 0.19) or between North and South (p = 0.98). |

---

### Page 4: People & Productivity — *"How do headcount cost and productivity compare?"*


<img width="1341" height="745" alt="Screenshot 2026-12-08 123924" src="https://github.com/user-attachments/assets/e740c396-31ac-45c3-8dbf-d831240c4117" />

---

| Active headcount | Total CTC | Cost / active employee | Revenue / active employee | Profit / active employee |
|---|---|---|---|---|
| 186 of 200 | 222.8M | 1.11M | 4.65M | 3.75M |

| | |
|---|---|
| 💼 **Business insight** | Pay is consistent (**1.07M to 1.15M** per head in every unit and region). Productivity differs: **North generates 3.7M revenue and 3.0M profit per employee against about 5.1M and 4.1M elsewhere**, because it carries **58 active staff against 42 to 44**. At 44 staff, North's revenue per employee would be about **4.9M**. |
| 📈 **Statistical insight** | Cost to company shows no significant difference by unit (ANOVA **p = 0.70**, eta² 0.004) or region (**p = 0.79**). 14 inactive employees (7%) still carry **15.7M** of cost. Headcount cost (222.8M, taken as annual) does not reconcile with ledger Payroll (12.7M a year), so productivity ratios are indicative only. |

---

## 🧪 Statistical Tests Summary
| Test | Question | Result | Conclusion |
|---|---|---|---|
| One-way ANOVA | Monthly expense across business units | F = 0.37, p = 0.69 | No difference |
| One-way ANOVA | Monthly profit across business units | F = 0.39, p = 0.68 | No difference |
| One-way ANOVA | Cost to company by business unit / region | p = 0.70 / p = 0.79 | No difference |
| Welch t-test | Revenue per transaction, Enterprise vs Retail customers | t = -1.31, p = 0.19 | No difference |
| Welch t-test | Revenue per transaction, North vs South | p = 0.98 | No difference |
| Paired t-test | Actual vs budget revenue (72 unit-months) | t = 30.95, p < 0.001, d = 3.65 | Actual far above budget |
| Paired t-test | Actual vs budget expense (72 unit-months) | t = 16.54, p < 0.001, d = 1.95 | Actual above budget |
| Chi-square | Customer segment vs customer status | p = 0.46 | Independent |
| Chi-square | Expense category vs business unit | p = 0.97 | Independent |
| Linear regression | Monthly revenue over time | slope +0.93M/month, r = 0.84, p < 0.001 | Clear upward trend |
| Linear regression | Monthly expense over time | slope -5.4K/month, p = 0.75 | Flat |
| Shapiro-Wilk | Normality of monthly expense and profit | Enterprise p ≈ 0.03; Online and Retail p > 0.29 | Enterprise not normal, so ANOVA results are read with care |

---

## 🔑 Key Takeaways
1. **Profit growth comes from revenue, not cost cutting.** Revenue +29.1%, expense flat, profit +37.4%.
2. **The budget needs rebuilding.** Revenue is 6.4× budget and expense does not follow it (r = -0.07), so variance figures are not a reliable control tool yet.
3. **A control gap exists in vendor payments.** 16.89M (10.1% of expense) went to 12 inactive vendors.
4. **Customer risk is low.** The top 10 customers are only 4.44% of revenue, and no inactive customer has revenue.
5. **People cost is uniform; staffing is not.** North has 31% of active staff but produces about 27% less revenue per head.
6. **Performance is even across units and regions.** None of the group comparisons is statistically significant.

## ✅ Recommendations
| Finding | Recommended action | Expected impact |
|---|---|---|
| Revenue 6.4× budget; expense unrelated to budget | Rebuild the budget from 2022 to 2023 run-rates, with a rolling forecast and owner sign-off | Variance reporting becomes meaningful and the 69 of 72 over-budget count stops being noise |
| 16.89M paid to 12 inactive vendors | Audit each payment, block payments to inactive vendors in the system, recover any wrong payments | Up to **16.89M (10.1% of expense)** reviewed |
| North has 58 active staff against 42 to 44 elsewhere | Review North's workload and staffing before any new hiring | At 44 staff North's revenue per employee would be about **4.9M** against 3.7M today (illustrative) |
| Headcount cost 222.8M a year vs Payroll 12.7M a year in the ledger | Reconcile HR cost to the ledger and document what each includes | Reliable cost-per-employee figures |
| Top 10 vendors take 15.23% of expense | Review contracts and negotiate with the largest vendors | Lower concentration and better terms |
| "Other" is the largest expense category (17.9%) | Break "Other" into named categories | Spending becomes traceable by category |
| Revenue builds to a Q4 peak | Plan cash and capacity ahead of Q3 and Q4 | Smoother operations in peak months |

---

## 🧹 Data Quality & Cleaning Log
| Table | Issue found | Records | Action |
|---|---|---|---|
| Financial transactions | Customer ID blank | 4,886 | Kept; flagged as "MISSING" and left NULL in SQL (expense and balance-sheet rows have no customer) |
| Financial transactions | Vendor ID blank | 6,275 | Kept; same treatment (revenue and balance-sheet rows have no vendor) |
| Financial transactions | Amount outliers (Tukey 1.5 × IQR per account type) | 65 (14 expense, 51 revenue) | Flagged as "Review", not removed; removing them changes mean revenue per transaction by only **0.5%** (156.8K to 156.0K) |
| Financial transactions | Duplicate IDs, orphan customers or vendors, sign errors, bad dates, dates before join date, missing amounts, dates, account types or units | 0 | None needed |
| Customers / Vendors / Headcount / Budget | Duplicate keys, invalid values, non-positive cost, invalid month or amounts | 0 | None needed (400 / 120 / 200 / 72 records clean) |
| All tables | Leading or trailing spaces; date format | 0 unparsed | Standardised dates to yyyy-mm-dd for the SQL import |

## ⚠️ Limitations
- The data looks synthetic or very uniform, so group differences are small and results are **descriptive**, not proof of cause.
- The **budget scale** and the **headcount cost** do not reconcile with the ledger (see Data notes), so budget variances and productivity ratios should be treated as indicative.
- Revenue per employee divides company revenue by headcount and does not reflect individual contribution.
- Results show **association, not causation**. Currency is not stated in the data and no currency symbol is used in this report.
- Two years of data (24 months) is a short window for seasonality, so the Q4 peak is observed once in this sample.

## 🛠️ Tech Stack
**Excel** (data cleaning, validation flags, Cleaning Log, DQ Summary) · **MySQL** (relational storage) · **Python** (pandas, NumPy, SciPy, Matplotlib, Seaborn, SQLAlchemy, PyMySQL) · **Statistics** (ANOVA, Welch and paired t-tests, chi-square, regression, Shapiro-Wilk, Tukey outliers) · **Power BI** (data model, 46 DAX measures, 4-page dashboard)

## 📁 Repository Structure
```
financial-performance-analytics-powerbi/
├── data/
│   └── Master_finance.xlsx
├── sql/                         (add your .sql scripts here)
├── notebooks/
│   └── Finance_performances_analysis.ipynb
├── powerbi/
│   └── Finance_performance_analytic_report.pbix
├── images/                      (dashboard screenshots)
└── README.md
```

---
*Author: Trishula Mitra · Data Analyst* .Financial Analytics Consultant*
