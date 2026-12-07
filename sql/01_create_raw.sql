-- =====================================================================
-- 01_create_raw.sql
-- Nap file da chuan hoa tu Python (data/clean/vietstock_long.csv) vao bang raw.
-- Moi dong = 1 ngan hang x 1 bao cao x 1 dong muc x 1 nam.
-- Nguon: VietstockFinance (BCTC hop nhat, ky Nam 2021-2025), copy thu cong.
-- =====================================================================
CREATE SCHEMA IF NOT EXISTS raw;

DROP TABLE IF EXISTS raw.vietstock_long CASCADE;
CREATE TABLE raw.vietstock_long (
    symbol      VARCHAR(3)  NOT NULL,   -- ma ngan hang, vd VCB
    report      VARCHAR(4)  NOT NULL,   -- KQKD = ket qua kinh doanh, CDKT = can doi ke toan
    line_order  INT         NOT NULL,   -- thu tu dong trong mau bao cao (giong nhau o moi ngan hang)
    indent      INT,
    item        TEXT        NOT NULL,   -- ten dong muc tieng Viet
    period      INT         NOT NULL,   -- nam
    value       NUMERIC(18,2),          -- ty dong; NULL = o trong
    unit        TEXT,
    PRIMARY KEY (symbol, report, line_order, period)
);

-- Doi duong dan neu thu muc du an cua ban khac.
-- Neu bao loi "Permission denied": dung DBeaver > chuot phai bang > Import Data > CSV.
COPY raw.vietstock_long
FROM 'D:/project/vn_bank_roe/data/clean/vietstock_long.csv'
WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');

-- Kiem tra nhanh: 27 ngan hang x (24 + 59 dong) x 5 nam = 11,205 dong
SELECT COUNT(*) AS n_rows, COUNT(DISTINCT symbol) AS n_banks,
       MIN(period) AS first_year, MAX(period) AS last_year
FROM raw.vietstock_long;
