-- =====================================================================
-- 04_bank_kpi.sql
-- Chi so theo ngan hang x nam. So du binh quan = (dau nam + cuoi nam) / 2,
-- dung LAG de lay so cuoi nam truoc. Nam dau tien (2021) khong co binh quan
-- -> chi so tu 2022. Ty le tinh bang %, tru leverage (lan).
--
-- Phan ra ROE (DuPont cho ngan hang) - dang thuc dung tuyet doi:
--   ROE = PreTaxROA x TaxRetention x Leverage
--   PreTaxROA = NII/TA + Fee/TA + OtherNonII/TA - Opex/TA - Provision/TA
--   TaxRetention = NPAT / PBT ; Leverage = TA binh quan / VCSH binh quan
-- =====================================================================
DROP VIEW IF EXISTS clean.bank_kpi CASCADE;
CREATE VIEW clean.bank_kpi AS
WITH avg_bal AS (
    SELECT
        y.*,
        (total_assets   + LAG(total_assets)   OVER w) / 2.0 AS avg_assets,
        (equity         + LAG(equity)         OVER w) / 2.0 AS avg_equity,
        (customer_loans + LAG(customer_loans) OVER w) / 2.0 AS avg_loans,
        (earning_assets + LAG(earning_assets) OVER w) / 2.0 AS avg_earning_assets,
        LAG(customer_loans)    OVER w AS loans_prev,
        LAG(customer_deposits) OVER w AS deposits_prev
    FROM clean.bank_year y
    WINDOW w AS (PARTITION BY symbol ORDER BY year)
)
SELECT
    a.symbol,
    b.bank_name,
    b.ownership,
    b.include_in_peer,
    a.year,
    -- quy mo (ty dong)
    a.total_assets, a.equity, a.customer_loans, a.customer_deposits,
    a.toi, a.nii, a.net_fee, a.other_non_ii, a.opex, a.provision, a.pbt, a.npat,
    -- loi nhuan
    ROUND(100 * a.npat / NULLIF(a.avg_equity, 0), 2)               AS roe_pct,
    ROUND(100 * a.npat / NULLIF(a.avg_assets, 0), 2)               AS roa_pct,
    -- bien lai va co cau thu nhap
    ROUND(100 * a.nii / NULLIF(a.avg_earning_assets, 0), 2)        AS nim_pct,
    ROUND(100 * a.net_fee / NULLIF(a.toi, 0), 2)                   AS fee_share_pct,
    ROUND(100 * (a.toi - a.nii) / NULLIF(a.toi, 0), 2)             AS non_ii_share_pct,
    -- hieu qua & rui ro
    ROUND(100 * a.opex / NULLIF(a.toi, 0), 2)                      AS cir_pct,
    ROUND(100 * a.provision / NULLIF(a.avg_loans, 0), 2)           AS credit_cost_pct,
    ROUND(100 * a.loan_loss_reserve / NULLIF(a.customer_loans, 0), 2) AS reserve_to_loans_pct,
    -- tang truong & thanh khoan
    ROUND(100 * (a.customer_loans / NULLIF(a.loans_prev, 0) - 1), 2)       AS loan_growth_pct,
    ROUND(100 * (a.customer_deposits / NULLIF(a.deposits_prev, 0) - 1), 2) AS deposit_growth_pct,
    ROUND(100 * a.customer_loans / NULLIF(a.customer_deposits, 0), 2)      AS loan_to_deposit_pct,
    -- cac thanh phan phan ra ROE (giu nhieu chu so de dang thuc khop)
    100 * a.nii          / NULLIF(a.avg_assets, 0) AS c_nii,
    100 * a.net_fee      / NULLIF(a.avg_assets, 0) AS c_fee,
    100 * a.other_non_ii / NULLIF(a.avg_assets, 0) AS c_other,
    -100 * a.opex        / NULLIF(a.avg_assets, 0) AS c_opex,
    -100 * a.provision   / NULLIF(a.avg_assets, 0) AS c_provision,
    a.npat / NULLIF(a.pbt, 0)                      AS tax_retention,
    a.avg_assets / NULLIF(a.avg_equity, 0)         AS leverage
FROM avg_bal a
JOIN clean.dim_bank b USING (symbol)
WHERE a.year >= 2022;

-- Kiem tra dang thuc DuPont: chenh lech phai ~ 0
SELECT symbol, year, roe_pct,
       ROUND((c_nii + c_fee + c_other + c_opex + c_provision) * tax_retention * leverage, 2) AS roe_rebuilt
FROM clean.bank_kpi
WHERE ABS(roe_pct - (c_nii + c_fee + c_other + c_opex + c_provision) * tax_retention * leverage) > 0.02;
