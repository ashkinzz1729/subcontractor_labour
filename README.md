# Project 3: Subcontractor and Labour Management

## Business Problem
An EPC contractor managing multiple site subcontractors needs to track work order
utilisation, billing vs payment status, daily labour strength, TDS/retention deductions,
and subcontractor performance ratings across projects.

## Dataset Overview

| Table | Description | Rows |
|-------|-------------|------|
| `projects` | Active construction projects | 4 |
| `trades` | Labour trade categories with skill level | 10 |
| `subcontractors` | Registered subcontractors with scope and rating | 10 |
| `work_orders` | Work orders issued to subcontractors | 14 |
| `subcontractor_bills` | RA bills with TDS, retention, payment status | 21 |
| `labour_attendance` | Daily site headcount by trade | 20 |

## SQL Concepts Used
- `LAG()` — month-over-month billing change per project
- `RANK() OVER (PARTITION BY)` — peak labour day and performance ranking
- `SUM() OVER ()` — labour cost share percentage
- `CASE WHEN` — payment risk classification, ageing buckets
- `CTE` — subcontractors working across multiple projects
- `LEFT JOIN` — work orders with no billing yet
- Date arithmetic — days outstanding for pending payments
- `COALESCE` — handling null billing amounts

## Key Business Questions Answered
1. Subcontractor-wise billing summary — WO value vs billed vs pending
2. Pending payments older than 30 days — payment risk report
3. Month-over-month billing trend per project (LAG)
4. Daily labour strength by project, trade, and skill level
5. Skill-level wise labour cost share (%)
6. Subcontractor performance — rating vs billing vs pending
7. TDS and retention deductions summary per project
8. Active work orders nearing end date with utilisation %
9. CTE — subcontractors working on multiple projects
10. Peak labour strength day per project (RANK)

## Sample Query and Output

**Q2 — Pending payment risk report:**
```sql
SELECT sc.sc_name, sb.bill_number, sb.net_payable,
    CURRENT_DATE - sb.bill_date AS days_outstanding,
    CASE
        WHEN CURRENT_DATE - sb.bill_date > 90 THEN 'Critical (>90 days)'
        WHEN CURRENT_DATE - sb.bill_date > 60 THEN 'High (>60 days)'
        ELSE 'Medium (>30 days)'
    END AS payment_risk
FROM subcontractor_bills sb
JOIN work_orders wo ON sb.wo_id = wo.wo_id
JOIN subcontractors sc ON wo.sc_id = sc.sc_id
WHERE sb.payment_status = 'Pending'
ORDER BY days_outstanding DESC;
```

**Output:**
| sc_name | bill_number | net_payable | days_outstanding | payment_risk |
|---|---|---|---|---|
| M/s AK Electrical | BILL-011 | 74,40,000 | 237 | Critical (>90 days) |
| M/s Krishna Plumbing | BILL-013 | 46,50,000 | 146 | Critical (>90 days) |

## How to Run
1. Create database: `CREATE DATABASE subcontractor_db;`
2. Run `schema.sql` — creates all tables and inserts data
3. Run `queries.sql` — executes all 10 analysis queries

## Tools
- PostgreSQL 14+
- pgAdmin 4 / DBeaver

## Author
Giridhar Namballa | Civil Engineer (9+ yrs EPC) → Data Analyst
[LinkedIn](https://linkedin.com/in/giridharnamballa-a9333a7a) | [GitHub](https://github.com/ashkinzz1729)
