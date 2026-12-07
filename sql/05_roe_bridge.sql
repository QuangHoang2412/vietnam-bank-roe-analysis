-- =====================================================================
-- 05_roe_bridge.sql
-- Cau noi ROE (ROE bridge): ROE thay doi bao nhieu diem % giua 2 nam lien tiep,
-- va moi yeu to dong gop bao nhieu.
--
-- Cach chia (khong de lai phan du): voi ROE = P x t x L
--   (P = PreTaxROA = tong 5 thanh phan, t = tax retention, L = leverage)
--   dong gop thanh phan i = delta(c_i) x avg(t) x avg(L)  ... dung trung binh 2 nam
--   dong gop thue        = avg(P) x delta(t) x avg(L)
--   dong gop don bay     = avg(P) x avg(t) x delta(L)
-- Tong cac dong gop = delta ROE (sai so lam tron rat nho).
-- =====================================================================
DROP VIEW IF EXISTS clean.roe_bridge CASCADE;
CREATE VIEW clean.roe_bridge AS
WITH pairs AS (
    SELECT
        cur.symbol, cur.bank_name, cur.ownership, cur.include_in_peer,
        prev.year AS year_from, cur.year AS year_to,
        prev.roe_pct AS roe_from, cur.roe_pct AS roe_to,
        cur.c_nii - prev.c_nii             AS d_nii,
        cur.c_fee - prev.c_fee             AS d_fee,
        cur.c_other - prev.c_other         AS d_other,
        cur.c_opex - prev.c_opex           AS d_opex,
        cur.c_provision - prev.c_provision AS d_provision,
        (cur.c_nii + cur.c_fee + cur.c_other + cur.c_opex + cur.c_provision
         + prev.c_nii + prev.c_fee + prev.c_other + prev.c_opex + prev.c_provision) / 2 AS p_avg,
        (cur.tax_retention + prev.tax_retention) / 2 AS t_avg,
        (cur.leverage + prev.leverage) / 2           AS l_avg,
        cur.tax_retention - prev.tax_retention       AS d_t,
        cur.leverage - prev.leverage                 AS d_l
    FROM clean.bank_kpi cur
    JOIN clean.bank_kpi prev
      ON prev.symbol = cur.symbol AND prev.year = cur.year - 1
)
SELECT
    symbol, bank_name, ownership, include_in_peer, year_from, year_to,
    roe_from, roe_to,
    ROUND(roe_to - roe_from, 2)                       AS roe_change_pp,
    ROUND(d_nii       * t_avg * l_avg, 2)             AS from_net_interest,
    ROUND(d_fee       * t_avg * l_avg, 2)             AS from_fees,
    ROUND(d_other     * t_avg * l_avg, 2)             AS from_other_income,
    ROUND(d_opex      * t_avg * l_avg, 2)             AS from_operating_cost,
    ROUND(d_provision * t_avg * l_avg, 2)             AS from_provisions,
    ROUND(p_avg * d_t * l_avg, 2)                     AS from_tax,
    ROUND(p_avg * t_avg * d_l, 2)                     AS from_leverage
FROM pairs;

-- Ban dai (long) cho bieu do thac nuoc (waterfall) trong Power BI
-- Dong sort_order = 0 la ROE nam truoc (cot xuat phat), cot Total cua bieu do = ROE nam sau.
DROP VIEW IF EXISTS clean.roe_bridge_long CASCADE;
CREATE VIEW clean.roe_bridge_long AS
SELECT b.symbol, b.bank_name, b.year_from, b.year_to, d.sort_order, d.driver, d.contribution_pp
FROM clean.roe_bridge b
CROSS JOIN LATERAL (VALUES
    (0, 'Previous-year ROE',   b.roe_from),
    (1, 'Net interest income', b.from_net_interest),
    (2, 'Fees',                b.from_fees),
    (3, 'Other income',        b.from_other_income),
    (4, 'Operating cost',      b.from_operating_cost),
    (5, 'Provisions',          b.from_provisions),
    (6, 'Tax',                 b.from_tax),
    (7, 'Leverage',            b.from_leverage)
) AS d(sort_order, driver, contribution_pp);

-- Phan loai: ngan hang "giu" ROE bang cach nao?
--   ROE giam > 1 diem %                         -> 'ROE fell'
--   con lai: nhom cua yeu to dong gop duong lon nhat
--     lai thuan / phi / chi phi hoat dong        -> 'Core operations'
--     thu nhap khac                              -> 'Non-core income'
--     du phong giam                              -> 'Lower provisioning'
--     thue / don bay                             -> 'Leverage or tax'
--   neu yeu to lon thu 2 thuoc NHOM KHAC va chi kem < 0,5 diem -> 'Mixed'
DROP VIEW IF EXISTS clean.roe_strategy CASCADE;
CREATE VIEW clean.roe_strategy AS
WITH ranked AS (
    SELECT l.symbol, l.year_to, l.driver, l.contribution_pp,
           CASE
               WHEN l.driver IN ('Net interest income','Fees','Operating cost') THEN 'Core operations'
               WHEN l.driver = 'Other income' THEN 'Non-core income'
               WHEN l.driver = 'Provisions'   THEN 'Lower provisioning'
               ELSE 'Leverage or tax'
           END AS driver_group,
           ROW_NUMBER() OVER (PARTITION BY l.symbol, l.year_to ORDER BY l.contribution_pp DESC) AS rn
    FROM clean.roe_bridge_long l
    WHERE l.sort_order > 0            -- bo dong ROE nam truoc, chi xet 7 yeu to
),
top2 AS (
    SELECT symbol, year_to,
           MAX(CASE WHEN rn = 1 THEN driver END)          AS top_positive_driver,
           MAX(CASE WHEN rn = 1 THEN contribution_pp END) AS top_contribution_pp,
           MAX(CASE WHEN rn = 1 THEN driver_group END)    AS top_group,
           MAX(CASE WHEN rn = 2 THEN driver END)          AS second_driver,
           MAX(CASE WHEN rn = 2 THEN contribution_pp END) AS second_contribution_pp,
           MAX(CASE WHEN rn = 2 THEN driver_group END)    AS second_group
    FROM ranked
    WHERE rn <= 2
    GROUP BY symbol, year_to
)
SELECT
    b.symbol, b.bank_name, b.ownership, b.include_in_peer, b.year_from, b.year_to,
    b.roe_from, b.roe_to, b.roe_change_pp,
    t.top_positive_driver, t.top_contribution_pp,
    t.second_driver, t.second_contribution_pp,
    CASE
        WHEN b.roe_change_pp < -1 THEN 'ROE fell'
        WHEN t.second_group <> t.top_group
             AND t.second_contribution_pp > 0
             AND t.top_contribution_pp - t.second_contribution_pp < 0.5 THEN 'Mixed'
        ELSE t.top_group
    END AS roe_strategy
FROM clean.roe_bridge b
JOIN top2 t ON t.symbol = b.symbol AND t.year_to = b.year_to;

-- Kiem tra: tong dong gop = thay doi ROE
SELECT symbol, year_to, roe_change_pp,
       from_net_interest + from_fees + from_other_income + from_operating_cost
       + from_provisions + from_tax + from_leverage AS sum_of_drivers
FROM clean.roe_bridge
WHERE ABS(roe_change_pp - (from_net_interest + from_fees + from_other_income + from_operating_cost
       + from_provisions + from_tax + from_leverage)) > 0.1;
