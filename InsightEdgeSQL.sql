-- ============================================================
--  InsightEdge Consulting Group — Physical Data Model
-- ============================================================

CREATE DATABASE IF NOT EXISTS `Group5`;
USE `Group5`;

-- ============================================================
--  FIX 1: Disable foreign key checks so tables can be
--  dropped and re-created cleanly on every run.
-- ============================================================
SET FOREIGN_KEY_CHECKS = 0;

-- ============================================================
--  FIX 2: Drop tables in REVERSE foreign-key order before
--  re-creating them. Without this, re-running the script
--  throws "Table already exists" and aborts.
-- ============================================================
DROP TABLE IF EXISTS PAYMENT;
DROP TABLE IF EXISTS INVOICE_LINE_ITEM;
DROP TABLE IF EXISTS INVOICE;
DROP TABLE IF EXISTS TIME_ENTRY;
DROP TABLE IF EXISTS PROJECT_ASSIGNMENT;
DROP TABLE IF EXISTS PROJECT;
DROP TABLE IF EXISTS CONSULTANT_SPECIALIZATION;
DROP TABLE IF EXISTS SPECIALIZATION;
DROP TABLE IF EXISTS CONSULTANT;
DROP TABLE IF EXISTS CLIENTS;

-- ============================================================
--  TABLE DEFINITIONS
-- ============================================================

CREATE TABLE CLIENTS (
    client_id               INT             PRIMARY KEY,
    company_name            VARCHAR(50)     NOT NULL,
    industry                VARCHAR(30)     NOT NULL,
    company_size            INT,
    state                   VARCHAR(20),
    primary_contact_name    VARCHAR(50)     NOT NULL,
    primary_contact_email   VARCHAR(50)     NOT NULL,
    phone                   VARCHAR(20)
);

CREATE TABLE CONSULTANT (
    consultant_id   INT             PRIMARY KEY,
    first_name      VARCHAR(20)     NOT NULL,
    last_name       VARCHAR(20)     NOT NULL,
    email           VARCHAR(50)     NOT NULL,
    state           VARCHAR(20),
    cost_rate       DECIMAL(10,2)   NOT NULL,
    hire_date       DATE            NOT NULL
);

CREATE TABLE SPECIALIZATION (
    specialization_id   INT             PRIMARY KEY,
    specialty_name      VARCHAR(20)     NOT NULL,
    category            VARCHAR(20)
);

CREATE TABLE CONSULTANT_SPECIALIZATION (
    consultant_id       INT     NOT NULL,
    specialization_id   INT     NOT NULL,
    certified_date      DATE,
    FOREIGN KEY (consultant_id)     REFERENCES CONSULTANT(consultant_id),
    FOREIGN KEY (specialization_id) REFERENCES SPECIALIZATION(specialization_id)
);

CREATE TABLE PROJECT (
    project_id          INT             PRIMARY KEY,
    client_id           INT             NOT NULL,
    project_name        VARCHAR(50)     NOT NULL,
    contract_type       INT,
    status_type         INT,
    start_date          DATE,
    end_date            DATE,
    est_budget_hours    DECIMAL(10,2)   NOT NULL,
    est_budget_cost     DECIMAL(12,2)   NOT NULL,
    FOREIGN KEY (client_id) REFERENCES CLIENTS(client_id)
);

CREATE TABLE PROJECT_ASSIGNMENT (
    assignment_id   INT             PRIMARY KEY,
    project_id      INT             NOT NULL,
    consultant_id   INT             NOT NULL,
    role_name       VARCHAR(30),
    allocation_pct  DECIMAL(5,2)    NOT NULL,
    assigned_date   DATE,
    FOREIGN KEY (project_id)    REFERENCES PROJECT(project_id),
    FOREIGN KEY (consultant_id) REFERENCES CONSULTANT(consultant_id)
);

CREATE TABLE TIME_ENTRY (
    entry_id        INT             PRIMARY KEY,
    project_id      INT             NOT NULL,
    consultant_id   INT             NOT NULL,
    entry_date      DATE,
    hours_worked    DECIMAL(5,2)    NOT NULL,
    is_billable     INT(1)      	NOT NULL,  
    cost_rate       DECIMAL(10,2)   NOT NULL,
    notes           TEXT,
    FOREIGN KEY (project_id)    REFERENCES PROJECT(project_id),
    FOREIGN KEY (consultant_id) REFERENCES CONSULTANT(consultant_id)
);

CREATE TABLE INVOICE (
    invoice_id      INT             PRIMARY KEY,
    client_id       INT             NOT NULL,
    project_id      INT             NOT NULL,
    invoice_date    DATE,
    due_date        DATE,
    status_type     INT,
    total_amount    DECIMAL(12,2)   NOT NULL,
    payment_terms   VARCHAR(20)     NOT NULL,
    FOREIGN KEY (project_id) REFERENCES PROJECT(project_id),
    FOREIGN KEY (client_id)  REFERENCES CLIENTS(client_id)
);

CREATE TABLE INVOICE_LINE_ITEM (
    line_item_id        INT             PRIMARY KEY,
    invoice_id          INT             NOT NULL,
    time_entry_id       INT             NOT NULL,
    description_type    VARCHAR(100),
    quantity            DECIMAL(5,2),
    unit_rate           DECIMAL(10,2)   NOT NULL,
    line_total          DECIMAL(12,2)   NOT NULL,
    FOREIGN KEY (invoice_id)    REFERENCES INVOICE(invoice_id),
    FOREIGN KEY (time_entry_id) REFERENCES TIME_ENTRY(entry_id)
);

CREATE TABLE PAYMENT (
    payment_id          INT             PRIMARY KEY,
    invoice_id          INT             NOT NULL,
    payment_date        DATE            NOT NULL,
    payment_method      VARCHAR(20)     NOT NULL,
    amount_paid         DECIMAL(12,2)   NOT NULL,
    reference_number    VARCHAR(20)     NOT NULL,
    FOREIGN KEY (invoice_id) REFERENCES INVOICE(invoice_id)
);


-- ============================================================
--  INSERT STATEMENTS
-- ============================================================

INSERT INTO CLIENTS (client_id, company_name, industry, company_size, state, primary_contact_name, primary_contact_email, phone) VALUES
(1, 'Nimbus Capital 201',   'Financial Services', 2, 'PA', 'Jordan Lee',   'jordan.lee@nimbus.com',   NULL),
(2, 'Stratus Health 202',   'Healthcare',         3, 'NY', 'Taylor Kim',   'taylor.kim@stratus.com',  NULL),
(3, 'Vertex Insurance 203', 'Insurance',          2, 'NJ', 'Morgan Singh', 'morgan.singh@vertex.com', NULL),
(4, 'Harbor Retail 204',    'Retail',             1, 'CA', 'Riley Garcia', 'riley.garcia@harbor.com', NULL),
(5, 'Cobalt Pharma 205',    'Pharmaceutical',     3, 'TX', 'Sydney Brown', 'sydney.brown@cobalt.com', NULL);

INSERT INTO CONSULTANT (consultant_id, first_name, last_name, email, state, cost_rate, hire_date) VALUES
(1, 'Avery', 'Johnson', 'avery.johnson@insightedge.com', 'PA', 65.00, '2022-01-10'),
(2, 'Blake', 'Carter',  'blake.carter@insightedge.com',  'NJ', 72.00, '2021-05-03'),
(3, 'Casey', 'Nguyen',  'casey.nguyen@insightedge.com',  'NY', 55.00, '2020-09-15'),
(4, 'Drew',  'Patel',   'drew.patel@insightedge.com',    'TX', 95.00, '2019-03-22'),
(5, 'Emery', 'Ruiz',    'emery.ruiz@insightedge.com',    'CA', 45.00, '2023-02-01');

INSERT INTO SPECIALIZATION (specialization_id, specialty_name, category) VALUES
(1, 'Accounting',   NULL),
(2, 'Bookkeeping',  NULL),
(3, 'Taxes',        NULL),
(4, 'Marketing',    NULL),
(5, 'Sales',        NULL),
(6, 'Analytics',    NULL);

INSERT INTO CONSULTANT_SPECIALIZATION (consultant_id, specialization_id, certified_date) VALUES
(1, 1, '2022-01-10'),
(2, 3, '2021-05-03'),
(3, 4, '2020-09-15'),
(4, 6, '2019-03-22'),
(5, 2, '2023-02-01');

INSERT INTO PROJECT (project_id, client_id, project_name, contract_type, status_type, start_date, end_date, est_budget_hours, est_budget_cost) VALUES
(1, 1, 'Accounting Process Improvement', 1, 3, '2024-01-10', '2024-04-30',  300.00,  48000.00),
(2, 2, 'Marketing Analytics Pilot',      2, 2, '2024-03-15', NULL,          500.00,  90000.00),
(3, 3, 'Retainer: Tax Advisory',         3, 3, '2024-06-01', '2024-10-31',  200.00,  36000.00),
(4, 4, 'POS Migration Support',          1, 3, '2024-02-10', '2024-06-30',  180.00,  27000.00),
(5, 5, 'Pharma Data Platform',           2, 2, '2024-07-20', NULL,          900.00, 220000.00),
(6, 1, 'Quarterly Tax Prep',             1, 3, '2024-09-01', '2024-10-15',  120.00,  24000.00);

INSERT INTO PROJECT_ASSIGNMENT (assignment_id, project_id, consultant_id, role_name, allocation_pct, assigned_date) VALUES
(1,  1, 1, 'Lead',        60.00, '2024-01-10'),
(2,  1, 5, 'Analyst',     40.00, '2024-01-10'),
(3,  2, 4, 'Lead',        70.00, '2024-03-15'),
(4,  2, 3, 'SME',         30.00, '2024-03-15'),
(5,  3, 2, 'Lead',        50.00, '2024-06-01'),
(6,  4, 5, 'Contributor', 50.00, '2024-02-10'),
(7,  4, 1, 'SME',         50.00, '2024-02-10'),
(8,  5, 4, 'Lead',        80.00, '2024-07-20'),
(9,  5, 1, 'SME',         20.00, '2024-07-20'),
(10, 6, 2, 'Lead',        60.00, '2024-09-01');

-- FIX 3: TRUE replaced with 1 for TINYINT(1) compatibility
INSERT INTO TIME_ENTRY (entry_id, project_id, consultant_id, entry_date, hours_worked, is_billable, cost_rate, notes) VALUES
(1,  1, 1, '2024-01-15', 8.0, 1, 65.00, 'Month close mapping'),
(2,  1, 5, '2024-02-05', 6.5, 1, 45.00, 'Data cleanup'),
(3,  2, 4, '2024-03-20', 7.0, 1, 95.00, 'ETL design'),
(4,  2, 3, '2024-03-21', 4.0, 1, 55.00, 'Dashboard sketches'),
(5,  3, 2, '2024-06-10', 3.0, 1, 72.00, 'Quarterly advisory'),
(6,  4, 5, '2024-03-01', 5.0, 1, 45.00, 'POS config'),
(7,  4, 1, '2024-03-02', 4.0, 1, 65.00, 'Control review'),
(8,  5, 4, '2024-07-25', 8.0, 1, 95.00, 'Data ingestion'),
(9,  5, 1, '2024-07-26', 3.5, 1, 65.00, 'Controls mapping'),
(10, 6, 2, '2024-09-05', 6.0, 1, 72.00, 'Tax prep');

INSERT INTO INVOICE (invoice_id, client_id, project_id, invoice_date, due_date, status_type, total_amount, payment_terms) VALUES
(1, 1, 1, '2024-02-01', '2024-03-02', 3, 2380.00, 'Net 30'),
(2, 2, 2, '2024-03-31', '2024-04-30', 2, 2320.00, 'Net 30'),
(3, 3, 3, '2024-06-30', '2024-07-30', 3,  660.00, 'Net 30'),
(4, 4, 4, '2024-03-15', '2024-04-14', 4, 1370.00, 'Net 30'),
(5, 5, 5, '2024-07-31', '2024-08-30', 2, 2700.00, 'Net 30'),
(6, 1, 6, '2024-10-15', '2024-10-30', 2, 1320.00, 'Net 15');

INSERT INTO INVOICE_LINE_ITEM (line_item_id, invoice_id, time_entry_id, description_type, quantity, unit_rate, line_total) VALUES
(1,  1,  1,  'Avery on Proc. Improvement', 8.0, 200.00, 1600.00),
(2,  1,  2,  'Emery on data cleanup',       6.5, 120.00,  780.00),
(3,  2,  3,  'Drew ETL design',             7.0, 240.00, 1680.00),
(4,  2,  4,  'Casey dashboard sketches',    4.0, 160.00,  640.00),
(5,  3,  5,  'Blake retainer advisory',     3.0, 220.00,  660.00),
(6,  4,  6,  'Emery POS config',            5.0, 130.00,  650.00),
(7,  4,  7,  'Avery control review',        4.0, 180.00,  720.00),
(8,  5,  8,  'Drew ingestion',              8.0, 250.00, 2000.00),
(9,  5,  9,  'Avery controls mapping',      3.5, 200.00,  700.00),
(10, 6,  10, 'Blake quarterly tax prep',    6.0, 220.00, 1320.00);

INSERT INTO PAYMENT (payment_id, invoice_id, payment_date, payment_method, amount_paid, reference_number) VALUES
(1, 1, '2024-02-20', 'ACH',   2380.00, 'ACH-7781'),
(2, 3, '2024-07-10', 'Check',  660.00, 'CHK-2210'),
(3, 5, '2024-08-20', 'Wire',  2700.00, 'WIRE-9901');

-- ============================================================
--  Re-enable foreign key checks
-- ============================================================
SET FOREIGN_KEY_CHECKS = 1;
