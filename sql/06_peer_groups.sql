-- =====================================================================
-- 06_peer_groups.sql
-- Nhom so sanh theo so huu + quy mo tong tai san cuoi 2025, va thu hang
-- (percentile) cua tung ngan hang trong nhom cho moi nam.
--   State-owned : VCB, BID, CTG
--   Large private  : tong tai san >= 800,000 ty
--   Mid private    : 300,000 - 800,000 ty
--   Small private  : < 300,000 ty
-- =====================================================================
DROP VIEW IF EXISTS clean.bank_peer CASCADE;
CREATE VIEW clean.bank_peer AS
WITH grp AS (
    SELECT symbol,
           CASE
               WHEN ownership = 'State-owned'  THEN '1. State-owned'
               WHEN total_assets >= 800000     THEN '2. Large private'
               WHEN total_assets >= 300000     THEN '3. Mid private'
               ELSE                                 '4. Small private'
           END AS peer_group
    FROM clean.bank_kpi
    WHERE year = 2025
)
SELECT
    k.symbol, k.bank_name, g.peer_group, k.year,
    k.roe_pct, k.nim_pct, k.cir_pct, k.credit_cost_pct, k.fee_share_pct, k.loan_growth_pct,
    -- PERCENT_RANK: 1 = tot nhat trong nhom. CIR va credit cost: thap la tot -> dao chieu.
    ROUND(PERCENT_RANK() OVER (PARTITION BY g.peer_group, k.year ORDER BY k.roe_pct)::numeric, 2)          AS roe_pctile,
    ROUND(PERCENT_RANK() OVER (PARTITION BY g.peer_group, k.year ORDER BY k.nim_pct)::numeric, 2)          AS nim_pctile,
    ROUND(PERCENT_RANK() OVER (PARTITION BY g.peer_group, k.year ORDER BY k.cir_pct DESC)::numeric, 2)     AS cir_pctile,
    ROUND(PERCENT_RANK() OVER (PARTITION BY g.peer_group, k.year ORDER BY k.credit_cost_pct DESC)::numeric, 2) AS credit_cost_pctile
FROM clean.bank_kpi k
JOIN grp g USING (symbol)
WHERE k.include_in_peer;

-- Trung vi cua tung nhom moi nam (dong tham chieu tren dashboard)
DROP VIEW IF EXISTS clean.peer_median CASCADE;
CREATE VIEW clean.peer_median AS
SELECT peer_group, year,
       COUNT(*) AS n_banks,
       ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY roe_pct)::numeric, 2)         AS median_roe_pct,
       ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY nim_pct)::numeric, 2)         AS median_nim_pct,
       ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY cir_pct)::numeric, 2)         AS median_cir_pct,
       ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY credit_cost_pct)::numeric, 2) AS median_credit_cost_pct
FROM clean.bank_peer
GROUP BY peer_group, year;

SELECT * FROM clean.peer_median WHERE year = 2025 ORDER BY peer_group;
