-- =====================================================================
-- 03_bank_year.sql
-- Xoay bang dai -> bang rong: 1 dong = 1 ngan hang x 1 nam,
-- moi cot = 1 chi tieu (ty dong). O trong (NULL) coi la 0.
-- =====================================================================
DROP VIEW IF EXISTS clean.bank_year CASCADE;
CREATE VIEW clean.bank_year AS
WITH mapped AS (
    SELECT r.symbol, r.period AS year, m.item_code, COALESCE(r.value, 0) AS value
    FROM raw.vietstock_long r
    JOIN clean.map_line_item m USING (report, line_order)
)
SELECT
    symbol,
    year,
    -- Income statement
    SUM(CASE WHEN item_code = 'interest_income'  THEN value END) AS interest_income,
    SUM(CASE WHEN item_code = 'interest_expense' THEN value END) AS interest_expense,
    SUM(CASE WHEN item_code = 'nii'              THEN value END) AS nii,
    SUM(CASE WHEN item_code = 'net_fee'          THEN value END) AS net_fee,
    SUM(CASE WHEN item_code = 'opex'             THEN value END) AS opex,
    SUM(CASE WHEN item_code = 'ppop'             THEN value END) AS ppop,
    SUM(CASE WHEN item_code = 'provision'        THEN value END) AS provision,
    SUM(CASE WHEN item_code = 'pbt'              THEN value END) AS pbt,
    SUM(CASE WHEN item_code = 'tax'              THEN value END) AS tax,
    SUM(CASE WHEN item_code = 'npat'             THEN value END) AS npat,
    SUM(CASE WHEN item_code = 'npat_parent'      THEN value END) AS npat_parent,
    -- TOI = PPOP + opex; "thu nhap ngoai lai khac" = phan du, de dang thuc luon khop
    SUM(CASE WHEN item_code IN ('ppop','opex')   THEN value END) AS toi,
    SUM(CASE WHEN item_code IN ('ppop','opex')   THEN value END)
      - SUM(CASE WHEN item_code IN ('nii','net_fee') THEN value END) AS other_non_ii,
    -- Balance sheet
    SUM(CASE WHEN item_code = 'total_assets'     THEN value END) AS total_assets,
    -- VCSH = Tong nguon von - Tong no phai tra (gom ca loi ich co dong khong kiem soat).
    -- Khong dung dong "VIII. Von va cac quy" vi mot so nam (vd BID, CTG 2022) dong nay
    -- khong gom loi ich co dong khong kiem soat, trong khi LNST thi gom.
    SUM(CASE WHEN item_code = 'total_liab_equity' THEN value END)
      - SUM(CASE WHEN item_code = 'total_liabilities' THEN value END) AS equity,
    SUM(CASE WHEN item_code = 'customer_loans'   THEN value END) AS customer_loans,
    SUM(CASE WHEN item_code = 'loan_loss_reserve' THEN value END) AS loan_loss_reserve,
    SUM(CASE WHEN item_code = 'customer_deposits' THEN value END) AS customer_deposits,
    SUM(CASE WHEN item_code = 'total_liabilities' THEN value END) AS total_liabilities,
    -- Tai san sinh lai (interest-earning assets)
    SUM(CASE WHEN item_code IN ('sbv_deposits','interbank_assets','trading_sec',
                                'customer_loans','debt_purchase','afs_sec','htm_sec')
             THEN value END) AS earning_assets
FROM mapped
GROUP BY symbol, year;

-- Kiem tra dang thuc: PBT = PPOP - provision ; total assets = liabilities + equity (+ NCI)
SELECT symbol, year,
       pbt - (ppop - provision)              AS pbt_gap,
       total_assets - total_liabilities - equity AS bs_gap  -- phai = 0
FROM clean.bank_year
WHERE ABS(pbt - (ppop - provision)) > 3
   OR ABS(total_assets - total_liabilities - equity) > 3   -- ket qua rong = dat
ORDER BY symbol, year;
