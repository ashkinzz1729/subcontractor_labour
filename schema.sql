-- ============================================================
-- PROJECT 3: Subcontractor and Labour Management
-- Schema + Sample Data
-- Tool: PostgreSQL 14+
-- Domain: EPC Construction — Labour & Subcontractor Billing
-- ============================================================

DROP TABLE IF EXISTS labour_attendance CASCADE;
DROP TABLE IF EXISTS subcontractor_bills CASCADE;
DROP TABLE IF EXISTS subcontractors CASCADE;
DROP TABLE IF EXISTS work_orders CASCADE;
DROP TABLE IF EXISTS projects CASCADE;
DROP TABLE IF EXISTS trades CASCADE;

-- ------------------------------------------------------------
-- TABLE 1: projects
-- ------------------------------------------------------------
CREATE TABLE projects (
    project_id      SERIAL PRIMARY KEY,
    project_name    VARCHAR(200),
    location        VARCHAR(100)
);

INSERT INTO projects (project_name, location) VALUES
('AIIMS Guwahati — Main Block',     'Guwahati, Assam'),
('NH-44 Four Laning Pkg 3',         'Nagpur–Gondia, MH'),
('AIIMS Bibinagar — OPD Block',     'Bibinagar, Telangana'),
('Adani Warehouse Complex',          'Mundra, Gujarat');

-- ------------------------------------------------------------
-- TABLE 2: trades
-- ------------------------------------------------------------
CREATE TABLE trades (
    trade_id        SERIAL PRIMARY KEY,
    trade_name      VARCHAR(100),
    skill_level     VARCHAR(20)     -- Unskilled, Semi-skilled, Skilled, Highly Skilled
);

INSERT INTO trades (trade_name, skill_level) VALUES
('Mason',               'Skilled'),
('Bar Bender',          'Semi-skilled'),
('Carpenter',           'Skilled'),
('Excavator Operator',  'Highly Skilled'),
('Plumber',             'Skilled'),
('Electrician',         'Skilled'),
('Painter',             'Semi-skilled'),
('Helper / Mazdoor',    'Unskilled'),
('Welder',              'Skilled'),
('PEB Erector',         'Highly Skilled');

-- ------------------------------------------------------------
-- TABLE 3: subcontractors
-- ------------------------------------------------------------
CREATE TABLE subcontractors (
    sc_id           SERIAL PRIMARY KEY,
    sc_name         VARCHAR(150),
    scope           VARCHAR(100),
    city            VARCHAR(50),
    pan_no          VARCHAR(20),
    gst_no          VARCHAR(20),
    rating          NUMERIC(3,1)
);

INSERT INTO subcontractors (sc_name, scope, city, pan_no, gst_no, rating) VALUES
('M/s Lakshmi Constructions',       'RCC Structure Works',          'Hyderabad', 'AABCL1234A', '36AABCL1234A1ZX', 4.2),
('M/s Ravi Bar Bending Works',      'Reinforcement Fabrication',    'Nagpur',    'AADCR5678B', '27AADCR5678B1ZY', 4.0),
('M/s Ganesh Formwork Contractors', 'Shuttering and Formwork',      'Pune',      'AABCG9012C', '27AABCG9012C1ZZ', 3.8),
('M/s AK Electrical Works',         'Electrical Works',             'Bangalore', 'AABCA3456D', '29AABCA3456D1ZA', 4.5),
('M/s Krishna Plumbing',            'Plumbing and Sanitary',        'Hyderabad', 'AABCK7890E', '36AABCK7890E1ZB', 4.1),
('M/s Sai Tiles and Finishing',     'Flooring and Finishing',       'Chennai',   'AABCS2345F', '33AABCS2345F1ZC', 4.3),
('M/s Om PEB Erectors',             'PEB Structure Erection',       'Ahmedabad', 'AABCO6789G', '24AABCO6789G1ZD', 4.6),
('M/s Shree Highway Works',         'Earthwork and Pavement',       'Nagpur',    'AABCSH123H', '27AABCSH123H1ZE', 3.9),
('M/s National Piling Co',          'Foundation and Piling',        'Mumbai',    'AABCN4567I', '27AABCN4567I1ZF', 4.4),
('M/s SR Painting Works',           'Painting and Waterproofing',   'Pune',      'AABCSR890J', '27AABCSR890J1ZG', 3.7);

-- ------------------------------------------------------------
-- TABLE 4: work_orders
-- ------------------------------------------------------------
CREATE TABLE work_orders (
    wo_id           SERIAL PRIMARY KEY,
    project_id      INT             REFERENCES projects(project_id),
    sc_id           INT             REFERENCES subcontractors(sc_id),
    wo_number       VARCHAR(30),
    scope_of_work   VARCHAR(200),
    wo_value        NUMERIC(14,2),
    start_date      DATE,
    end_date        DATE,
    status          VARCHAR(20)     -- Active, Completed, Terminated
);

INSERT INTO work_orders (project_id, sc_id, wo_number, scope_of_work, wo_value, start_date, end_date, status) VALUES
(1, 1, 'WO-AIIMSG-001', 'RCC Structure — All floors',           45000000, '2021-10-01', '2023-06-30', 'Completed'),
(1, 2, 'WO-AIIMSG-002', 'Reinforcement Fabrication and Fixing', 28000000, '2021-10-01', '2023-06-30', 'Completed'),
(1, 3, 'WO-AIIMSG-003', 'Shuttering and Deshuttering',          18000000, '2021-10-01', '2023-06-30', 'Completed'),
(1, 4, 'WO-AIIMSG-004', 'Electrical Works — All floors',        22000000, '2022-06-01', '2024-03-31', 'Active'),
(1, 5, 'WO-AIIMSG-005', 'Plumbing and Sanitary Works',          14000000, '2022-06-01', '2024-03-31', 'Active'),
(1, 6, 'WO-AIIMSG-006', 'Flooring and Internal Finishing',      16500000, '2023-01-01', '2024-03-31', 'Active'),
(2, 8, 'WO-NH44-001',   'Earthwork and Embankment',             85000000, '2021-07-01', '2023-03-31', 'Completed'),
(2, 9, 'WO-NH44-002',   'Bridge Foundation and Piling',         38000000, '2021-09-01', '2022-12-31', 'Completed'),
(2, 1, 'WO-NH44-003',   'Bridge RCC Structure',                 52000000, '2022-01-01', '2023-09-30', 'Completed'),
(3, 9, 'WO-AIIMB-001',  'Piling and Foundation Works',          12000000, '2022-02-01', '2022-09-30', 'Completed'),
(3, 1, 'WO-AIIMB-002',  'RCC Structure Works',                  32000000, '2022-06-01', '2024-06-30', 'Active'),
(3, 4, 'WO-AIIMB-003',  'Electrical and ELV Works',             18000000, '2023-01-01', '2024-12-31', 'Active'),
(4, 7, 'WO-ADANI-001',  'PEB Structure Supply and Erection',    62000000, '2022-07-01', '2023-09-30', 'Completed'),
(4, 6, 'WO-ADANI-002',  'Internal Finishing Works',              8500000, '2023-07-01', '2024-06-30', 'Active');

-- ------------------------------------------------------------
-- TABLE 5: subcontractor_bills
-- ------------------------------------------------------------
CREATE TABLE subcontractor_bills (
    bill_id         SERIAL PRIMARY KEY,
    wo_id           INT             REFERENCES work_orders(wo_id),
    bill_number     VARCHAR(30),
    bill_date       DATE,
    gross_amount    NUMERIC(14,2),
    tds_deduction   NUMERIC(14,2),
    retention_deduction NUMERIC(14,2),
    net_payable     NUMERIC(14,2),
    payment_status  VARCHAR(20),    -- Paid, Pending, Partial
    payment_date    DATE
);

INSERT INTO subcontractor_bills (wo_id, bill_number, bill_date, gross_amount, tds_deduction, retention_deduction, net_payable, payment_status, payment_date) VALUES
(1, 'BILL-001', '2022-01-31', 12000000, 240000, 600000, 11160000, 'Paid',    '2022-02-28'),
(1, 'BILL-002', '2022-06-30', 15000000, 300000, 750000, 13950000, 'Paid',    '2022-07-31'),
(1, 'BILL-003', '2022-12-31', 18000000, 360000, 900000, 16740000, 'Paid',    '2023-01-31'),
(2, 'BILL-004', '2022-03-31',  8000000, 160000, 400000,  7440000, 'Paid',    '2022-04-30'),
(2, 'BILL-005', '2022-09-30', 12000000, 240000, 600000, 11160000, 'Paid',    '2022-10-31'),
(2, 'BILL-006', '2023-03-31',  8000000, 160000, 400000,  7440000, 'Paid',    '2023-04-30'),
(3, 'BILL-007', '2022-06-30',  6000000, 120000, 300000,  5580000, 'Paid',    '2022-07-31'),
(3, 'BILL-008', '2022-12-31',  7000000, 140000, 350000,  6510000, 'Paid',    '2023-01-31'),
(3, 'BILL-009', '2023-06-30',  5000000, 100000, 250000,  4650000, 'Paid',    '2023-07-31'),
(4, 'BILL-010', '2023-03-31',  6000000, 120000, 300000,  5580000, 'Paid',    '2023-04-30'),
(4, 'BILL-011', '2023-09-30',  8000000, 160000, 400000,  7440000, 'Pending', NULL),
(5, 'BILL-012', '2023-06-30',  4000000,  80000, 200000,  3720000, 'Paid',    '2023-07-31'),
(5, 'BILL-013', '2023-12-31',  5000000, 100000, 250000,  4650000, 'Pending', NULL),
(6, 'BILL-014', '2023-09-30',  5500000, 110000, 275000,  5115000, 'Paid',    '2023-10-31'),
(7, 'BILL-015', '2022-03-31', 25000000, 500000,1250000, 23250000, 'Paid',    '2022-04-30'),
(7, 'BILL-016', '2022-09-30', 35000000, 700000,1750000, 32550000, 'Paid',    '2022-10-31'),
(7, 'BILL-017', '2023-03-31', 25000000, 500000,1250000, 23250000, 'Paid',    '2023-04-30'),
(8, 'BILL-018', '2022-06-30', 18000000, 360000, 900000, 16740000, 'Paid',    '2022-07-31'),
(8, 'BILL-019', '2022-12-31', 20000000, 400000,1000000, 18600000, 'Paid',    '2023-01-31'),
(13,'BILL-020', '2023-03-31', 32000000, 640000,1600000, 29760000, 'Paid',    '2023-04-30'),
(13,'BILL-021', '2023-09-30', 30000000, 600000,1500000, 27900000, 'Paid',    '2023-10-31');

-- ------------------------------------------------------------
-- TABLE 6: labour_attendance
-- ------------------------------------------------------------
CREATE TABLE labour_attendance (
    att_id          SERIAL PRIMARY KEY,
    project_id      INT             REFERENCES projects(project_id),
    sc_id           INT             REFERENCES subcontractors(sc_id),
    trade_id        INT             REFERENCES trades(trade_id),
    attendance_date DATE,
    headcount       INT,
    mandays         NUMERIC(8,2),
    daily_wage      NUMERIC(8,2)
);

INSERT INTO labour_attendance (project_id, sc_id, trade_id, attendance_date, headcount, mandays, daily_wage) VALUES
(1, 1, 1, '2023-01-02', 45, 45.0, 750),
(1, 1, 1, '2023-01-03', 42, 42.0, 750),
(1, 2, 2, '2023-01-02', 60, 60.0, 620),
(1, 2, 2, '2023-01-03', 58, 58.0, 620),
(1, 3, 3, '2023-01-02', 30, 30.0, 700),
(1, 3, 3, '2023-01-03', 28, 28.0, 700),
(1, 1, 8, '2023-01-02', 80, 80.0, 450),
(1, 1, 8, '2023-01-03', 75, 75.0, 450),
(2, 8, 4, '2023-01-02', 12,  96.0,1800),
(2, 8, 8, '2023-01-02', 120,120.0, 430),
(2, 8, 8, '2023-01-03', 115,115.0, 430),
(3, 9, 1, '2023-01-02', 25, 25.0, 750),
(3, 9, 2, '2023-01-02', 35, 35.0, 620),
(3, 4, 6, '2023-01-02', 15, 15.0, 850),
(4, 7, 10,'2023-01-02', 20, 20.0,1200),
(4, 7, 9, '2023-01-02', 10, 10.0, 900),
(1, 1, 1, '2023-02-01', 50, 50.0, 750),
(1, 2, 2, '2023-02-01', 65, 65.0, 620),
(2, 8, 8, '2023-02-01', 130,130.0, 430),
(3, 1, 1, '2023-02-01', 28, 28.0, 750);
