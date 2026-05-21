-- ============================================================
-- PROJECT 3: Subcontractor and Labour Management
-- Queries File — 10 Business Questions
-- Tool: PostgreSQL 14+
-- ============================================================


-- Q1: Subcontractor-wise billing summary — WO value vs total billed vs pending
SELECT
    sc.sc_name,
    sc.scope,
    SUM(wo.wo_value)                        AS total_wo_value,
    SUM(sb.gross_amount)                    AS total_billed,
    SUM(CASE WHEN sb.payment_status = 'Pending' THEN sb.net_payable ELSE 0 END) AS pending_payment,
    ROUND(
        100.0 * SUM(sb.gross_amount) / NULLIF(SUM(wo.wo_value), 0)
    , 2)                                    AS billing_pct
FROM subcontractors sc
JOIN work_orders wo     ON sc.sc_id     = wo.sc_id
JOIN subcontractor_bills sb ON wo.wo_id = sb.wo_id
GROUP BY sc.sc_name, sc.scope
ORDER BY total_billed DESC;


-- Q2: Pending payments older than 30 days — cash flow risk report
SELECT
    sc.sc_name,
    p.project_name,
    sb.bill_number,
    sb.bill_date,
    sb.net_payable,
    CURRENT_DATE - sb.bill_date             AS days_outstanding,
    CASE
        WHEN CURRENT_DATE - sb.bill_date > 90 THEN 'Critical (>90 days)'
        WHEN CURRENT_DATE - sb.bill_date > 60 THEN 'High (>60 days)'
        WHEN CURRENT_DATE - sb.bill_date > 30 THEN 'Medium (>30 days)'
        ELSE 'Within terms'
    END                                     AS payment_risk
FROM subcontractor_bills sb
JOIN work_orders wo     ON sb.wo_id     = wo.wo_id
JOIN subcontractors sc  ON wo.sc_id     = sc.sc_id
JOIN projects p         ON wo.project_id = p.project_id
WHERE sb.payment_status = 'Pending'
ORDER BY days_outstanding DESC;


-- Q3: Month-over-month billing trend per project using LAG
WITH monthly_billing AS (
    SELECT
        p.project_id,
        p.project_name,
        TO_CHAR(sb.bill_date, 'YYYY-MM')    AS bill_month,
        SUM(sb.gross_amount)                AS monthly_amount
    FROM subcontractor_bills sb
    JOIN work_orders wo     ON sb.wo_id     = wo.wo_id
    JOIN projects p         ON wo.project_id = p.project_id
    GROUP BY p.project_id, p.project_name, TO_CHAR(sb.bill_date, 'YYYY-MM')
)
SELECT
    project_name,
    bill_month,
    monthly_amount,
    LAG(monthly_amount) OVER (
        PARTITION BY project_id ORDER BY bill_month
    )                                       AS prev_month_amount,
    ROUND(
        monthly_amount - LAG(monthly_amount) OVER (
            PARTITION BY project_id ORDER BY bill_month
        ), 0
    )                                       AS mom_change
FROM monthly_billing
ORDER BY project_name, bill_month;


-- Q4: Daily labour strength per project and trade category
SELECT
    p.project_name,
    t.trade_name,
    t.skill_level,
    la.attendance_date,
    SUM(la.headcount)                       AS total_headcount,
    SUM(la.mandays)                         AS total_mandays,
    SUM(la.headcount * la.daily_wage)       AS daily_labour_cost
FROM labour_attendance la
JOIN projects p     ON la.project_id = p.project_id
JOIN trades t       ON la.trade_id   = t.trade_id
GROUP BY p.project_name, t.trade_name, t.skill_level, la.attendance_date
ORDER BY p.project_name, la.attendance_date, total_headcount DESC;


-- Q5: Skill-level wise labour cost share across all projects
SELECT
    t.skill_level,
    COUNT(DISTINCT t.trade_id)              AS trade_count,
    SUM(la.headcount)                       AS total_headcount,
    SUM(la.headcount * la.daily_wage)       AS total_labour_cost,
    ROUND(
        100.0 * SUM(la.headcount * la.daily_wage)
        / SUM(SUM(la.headcount * la.daily_wage)) OVER ()
    , 2)                                    AS cost_share_pct
FROM labour_attendance la
JOIN trades t ON la.trade_id = t.trade_id
GROUP BY t.skill_level
ORDER BY total_labour_cost DESC;


-- Q6: Subcontractor performance — rating vs billing value vs pending
SELECT
    sc.sc_name,
    sc.rating,
    COUNT(wo.wo_id)                         AS total_work_orders,
    SUM(wo.wo_value)                        AS total_wo_value,
    SUM(sb.gross_amount)                    AS total_billed,
    SUM(CASE WHEN sb.payment_status = 'Pending' THEN sb.net_payable ELSE 0 END) AS pending_amt,
    RANK() OVER (ORDER BY sc.rating DESC)   AS performance_rank
FROM subcontractors sc
JOIN work_orders wo         ON sc.sc_id = wo.sc_id
JOIN subcontractor_bills sb ON wo.wo_id = sb.wo_id
GROUP BY sc.sc_name, sc.rating
ORDER BY performance_rank;


-- Q7: TDS and retention deductions summary per project
SELECT
    p.project_name,
    COUNT(sb.bill_id)                       AS total_bills,
    SUM(sb.gross_amount)                    AS total_gross,
    SUM(sb.tds_deduction)                   AS total_tds,
    SUM(sb.retention_deduction)             AS total_retention,
    SUM(sb.net_payable)                     AS total_net_payable,
    ROUND(
        100.0 * SUM(sb.tds_deduction) / NULLIF(SUM(sb.gross_amount), 0)
    , 2)                                    AS tds_pct,
    ROUND(
        100.0 * SUM(sb.retention_deduction) / NULLIF(SUM(sb.gross_amount), 0)
    , 2)                                    AS retention_pct
FROM subcontractor_bills sb
JOIN work_orders wo     ON sb.wo_id     = wo.wo_id
JOIN projects p         ON wo.project_id = p.project_id
GROUP BY p.project_name
ORDER BY total_gross DESC;


-- Q8: Work orders nearing end date with billing utilisation
SELECT
    p.project_name,
    sc.sc_name,
    wo.wo_number,
    wo.scope_of_work,
    wo.wo_value,
    wo.end_date,
    wo.end_date - CURRENT_DATE              AS days_to_expiry,
    COALESCE(SUM(sb.gross_amount), 0)       AS total_billed,
    ROUND(
        100.0 * COALESCE(SUM(sb.gross_amount), 0) / NULLIF(wo.wo_value, 0)
    , 2)                                    AS wo_utilisation_pct
FROM work_orders wo
JOIN projects p         ON wo.project_id = p.project_id
JOIN subcontractors sc  ON wo.sc_id      = sc.sc_id
LEFT JOIN subcontractor_bills sb ON wo.wo_id = sb.wo_id
WHERE wo.status = 'Active'
GROUP BY p.project_name, sc.sc_name, wo.wo_number, wo.scope_of_work,
         wo.wo_value, wo.end_date
ORDER BY days_to_expiry ASC;


-- Q9: CTE — Identify subcontractors with work orders on multiple projects
WITH sc_project_count AS (
    SELECT
        sc_id,
        COUNT(DISTINCT project_id)          AS project_count,
        COUNT(wo_id)                        AS total_wos,
        SUM(wo_value)                       AS total_value
    FROM work_orders
    GROUP BY sc_id
)
SELECT
    sc.sc_name,
    sc.scope,
    sc.rating,
    spc.project_count,
    spc.total_wos,
    spc.total_value
FROM sc_project_count spc
JOIN subcontractors sc ON spc.sc_id = sc.sc_id
WHERE spc.project_count > 1
ORDER BY total_value DESC;


-- Q10: Project-wise peak labour strength day using RANK
SELECT
    p.project_name,
    la.attendance_date,
    SUM(la.headcount)                       AS total_headcount,
    RANK() OVER (
        PARTITION BY p.project_id
        ORDER BY SUM(la.headcount) DESC
    )                                       AS strength_rank
FROM labour_attendance la
JOIN projects p ON la.project_id = p.project_id
GROUP BY p.project_id, p.project_name, la.attendance_date
ORDER BY p.project_name, strength_rank;
