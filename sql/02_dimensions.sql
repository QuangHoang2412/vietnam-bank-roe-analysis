-- =====================================================================
-- 02_dimensions.sql
-- (1) dim_bank: danh sach ngan hang, so huu, co dua vao so sanh hay khong
-- (2) map_line_item: anh xa dong muc trong BCTC -> ma chi tieu tieng Anh
--     Mau bao cao Vietstock giong het nhau cho ca 27 ngan hang (da kiem tra),
--     nen anh xa theo (report, line_order).
-- =====================================================================
CREATE SCHEMA IF NOT EXISTS clean;

DROP TABLE IF EXISTS clean.dim_bank CASCADE;
CREATE TABLE clean.dim_bank (
    symbol           VARCHAR(3) PRIMARY KEY,
    bank_name        TEXT NOT NULL,
    ownership        TEXT NOT NULL,          -- State-owned / Private
    include_in_peer  BOOLEAN NOT NULL DEFAULT TRUE,
    note             TEXT
);

INSERT INTO clean.dim_bank (symbol, bank_name, ownership, include_in_peer, note) VALUES
('VCB','Vietcombank','State-owned',TRUE,NULL),
('BID','BIDV','State-owned',TRUE,NULL),
('CTG','VietinBank','State-owned',TRUE,NULL),
('TCB','Techcombank','Private',TRUE,NULL),
('MBB','MB Bank','Private',TRUE,NULL),
('VPB','VPBank','Private',TRUE,NULL),
('ACB','ACB','Private',TRUE,NULL),
('HDB','HDBank','Private',TRUE,NULL),
('STB','Sacombank','Private',TRUE,NULL),
('VIB','VIB','Private',TRUE,NULL),
('SHB','SHB','Private',TRUE,NULL),
('LPB','LPBank','Private',TRUE,NULL),
('TPB','TPBank','Private',TRUE,NULL),
('MSB','MSB','Private',TRUE,NULL),
('OCB','OCB','Private',TRUE,NULL),
('EIB','Eximbank','Private',TRUE,NULL),
('SSB','SeABank','Private',TRUE,NULL),
('NAB','Nam A Bank','Private',TRUE,NULL),
('VAB','VietABank','Private',TRUE,NULL),
('BAB','Bac A Bank','Private',TRUE,NULL),
('ABB','ABBank','Private',TRUE,NULL),
('BVB','BVBank','Private',TRUE,NULL),
('KLB','KienlongBank','Private',TRUE,NULL),
('PGB','PGBank','Private',TRUE,NULL),
('SGB','Saigonbank','Private',TRUE,NULL),
('VBB','Vietbank','Private',TRUE,NULL),
('NVB','NCB','Private',FALSE,'Large loss in 2024 distorts ROE; excluded from peer comparison');

DROP TABLE IF EXISTS clean.map_line_item CASCADE;
CREATE TABLE clean.map_line_item (
    report      VARCHAR(4),
    line_order  INT,
    item_code   TEXT,
    item_en     TEXT,
    PRIMARY KEY (report, line_order)
);

INSERT INTO clean.map_line_item VALUES
-- Income statement (KQKD)
('KQKD', 1,'interest_income','Interest and similar income'),
('KQKD', 2,'interest_expense','Interest and similar expenses'),
('KQKD', 3,'nii','Net interest income'),
('KQKD', 6,'net_fee','Net fee and commission income'),
('KQKD', 7,'net_fx_gold','Net gain from FX and gold'),
('KQKD', 8,'net_trading_sec','Net gain from trading securities'),
('KQKD', 9,'net_invest_sec','Net gain from investment securities'),
('KQKD',12,'net_other','Net other income'),
('KQKD',13,'dividend_income','Income from capital contributions'),
('KQKD',14,'opex','Operating expenses'),
('KQKD',15,'ppop','Pre-provision operating profit'),
('KQKD',16,'provision','Credit loss provision expense'),
('KQKD',17,'pbt','Profit before tax'),
('KQKD',20,'tax','Corporate income tax'),
('KQKD',21,'npat','Profit after tax'),
('KQKD',23,'npat_parent','Profit after tax attributable to parent'),
-- Balance sheet (CDKT)
('CDKT', 3,'sbv_deposits','Deposits at the State Bank'),
('CDKT', 4,'interbank_assets','Deposits at and loans to other credit institutions'),
('CDKT', 9,'trading_sec','Trading securities (gross)'),
('CDKT',13,'customer_loans','Loans to customers (gross)'),
('CDKT',14,'loan_loss_reserve','Provision for loans to customers'),
('CDKT',16,'debt_purchase','Debt purchase (gross)'),
('CDKT',19,'afs_sec','Available-for-sale securities'),
('CDKT',20,'htm_sec','Held-to-maturity securities'),
('CDKT',41,'total_assets','Total assets'),
('CDKT',44,'interbank_liab','Deposits and borrowings from other credit institutions'),
('CDKT',45,'customer_deposits','Customer deposits'),
('CDKT',48,'valuable_papers','Valuable papers issued'),
('CDKT',50,'total_liabilities','Total liabilities'),
('CDKT',51,'equity_reported','Capital and reserves (as reported)'),
('CDKT',59,'total_liab_equity','Total liabilities and equity');

-- Kiem tra: cac chi tieu chinh phai co du 27 ngan hang x 5 nam = 135 gia tri
-- (chi tieu it gap nhu mua no, CK kinh doanh co the trong o mot so ngan hang)
SELECT m.item_code, COUNT(r.value) AS n_values
FROM clean.map_line_item m
LEFT JOIN raw.vietstock_long r USING (report, line_order)
GROUP BY m.item_code
ORDER BY n_values, m.item_code;
