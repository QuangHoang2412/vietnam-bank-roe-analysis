# Vietnam Listed Banks: How Did Banks Defend ROE While Margins Fell?

**SQL (PostgreSQL) · Power BI · Python · Bank financial analysis** · FY2021–FY2025 · 27 listed banks

Margins fell at **23 of 26 listed Vietnamese banks in 2025**, yet sector profit after tax still rose **17%** and the median ROE held at **~16%**. This project breaks each bank's change in return on equity (ROE) into its drivers – net interest income, fees, other income, operating cost, provisions, tax and leverage – to show **how** each bank defended its returns and how sustainable those levers are.

![Sector overview](images/page1_sector_overview.png)

---

## 1. Business problem

**Stakeholder (assumed):** the Strategy / FP&A team of a mid-sized Vietnamese joint-stock bank preparing the quarterly peer review for the Board.

> As margins compress, which listed banks have defended their ROE, and *how* – through sustainable levers (fee income, cost efficiency) or through levers that add risk or may not repeat (lower provisioning, one-off income, higher leverage)? Where does a given bank stand against banks of similar size?

| # | Question | Answered on |
|---|---|---|
| Q1 | How did sector margins, profit and ROE move from 2022 to 2025? | Page 1 – Sector overview |
| Q2 | For each bank, which drivers moved ROE between 2024 and 2025? | Page 2 – ROE bridge |
| Q3 | Which banks relied on sustainable vs risk-adding levers? | Pages 1–2 – classification |
| Q4 | Where does a bank rank within its peer group? | Page 3 – Peer positioning |

## 2. Dashboard

| Page | What it shows |
|---|---|
| **Sector overview** | Median NIM and ROE 2022–2025, how many banks used each lever, ROE 2025 by bank coloured by main driver |
| **ROE bridge** | Pick a bank → waterfall from 2024 ROE to 2025 ROE, key ratios 2022–2025 and auto-generated takeaways (biggest drag, biggest support) |
| **Peer positioning** | Pick a bank → value vs the median of its peers, NIM–ROE scatter with sector-median quadrants, ranking within the group |

![ROE bridge](images/page2_roe_bridge.png)
![Peer positioning](images/page3_peer_positioning.png)

## 3. Key insights

1. **The margin squeeze was almost universal.** Net interest income lowered ROE at 23 of 26 banks (median −2.7 pp). Median NIM fell from 3.45% to 2.75%.
2. **Cost efficiency was the most common and most powerful offset.** Lower operating cost relative to assets lifted ROE at 21 banks (median +1.4 pp); the median cost-to-income ratio fell from 39.8% (2022) to 34.7% (2025). Across banks, CIR shows the strongest link with ROE (correlation −0.79) – much stronger than NIM (+0.44). *A high margin does not guarantee a high ROE:* VPBank has the widest margin (NIM 5.5%) but ROE of 14.9%, while LPBank earns 25% on a 2.9% margin.
3. **Other (non-core) income filled the gap for many banks.** It lifted ROE at 17 banks and was the single biggest lift at 6 – e.g. ABBank (+10.3 pp), SHB (+5.5 pp), Nam A Bank (+5.2 pp). This line often includes recoveries of written-off loans and one-off gains, so it may not repeat.
4. **Lower provisioning flattered some results; others paid for clean-ups.** Provisions were the main lift for VietinBank (+7.4 pp), Vietbank (+4.8 pp), VPBank (+4.5 pp) and TPBank (+3.4 pp). Sacombank lost 12.3 pp of ROE to provisions (20.0% → 10.3%). The sector's median credit cost was stable (~1.1%), so the effect is bank-specific.
5. **Thinner capital, weaker fees.** Median leverage rose from 11.4x to 12.2x, and the median fee share of income fell from 9.6% to 8.2% – part of the ROE resilience comes from balance-sheet stretch rather than a better earnings mix.

*pp = percentage points of ROE.*

## 4. Recommendations (for the Strategy / FP&A team)

1. **Make cost efficiency the primary ROE lever** and benchmark CIR against the peer-group median every quarter.
2. **Report the quality of ROE, not just its level:** add an ROE bridge to the board pack and flag periods where more than half of the ROE change comes from non-core income or lower provisioning.
3. **Treat provision-driven ROE gains as borrowed time** until NPL ratio and coverage confirm better asset quality.
4. **Rebuild fee income** to reduce dependence on the interest margin.
5. **Watch leverage-driven ROE** and link ROE targets to capital planning.

## 5. Data

| Item | Detail |
|---|---|
| Source | Consolidated income statements and balance sheets on VietstockFinance (free account, annual view, FY2021–FY2025), copied page by page |
| Coverage | 27 listed / UPCoM banks; NCB excluded from comparisons (large 2024 loss distorts ROE) |
| Size | 54 pages → 11,205 rows (bank × line item × year) |
| Reconciliation | Profit before tax, provisions, ROE and NIM checked against published figures for VCB, TCB, CTG, HDB, STB – line items within 0.2%, ROE within 0.2 pp → [`docs/reconciliation.md`](docs/reconciliation.md) |
| Licence | Raw data is **not** redistributed in this repository; only code and derived ratios |

## 6. Approach

```
Vietstock pages (copied to .txt)
   → python/parse_vietstock_paste.py      parse 54 files to one long table, flag wrong period / file name
   → sql/01_create_raw.sql                load into PostgreSQL (raw schema)
   → sql/02_dimensions.sql                bank list + line-item mapping (same template for all banks)
   → sql/03_bank_year.sql                 pivot to one row per bank-year, balance-sheet checks
   → sql/04_bank_kpi.sql                  ratios on average balances + DuPont components
   → sql/05_roe_bridge.sql                ROE bridge 2024→2025, waterfall table, classification
   → sql/06_peer_groups.sql               peer groups, percentiles, group medians
   → Power BI (3 pages, DAX measures)
```

### KPI definitions (average balance = mean of opening and closing balance)

| KPI | Definition |
|---|---|
| ROE | Profit after tax ÷ average equity (equity = total liabilities & equity − total liabilities) |
| NIM | Net interest income ÷ average interest-earning assets (deposits at SBV and other banks, trading & investment securities, gross customer loans, debt purchased) |
| CIR | Operating expenses ÷ total operating income |
| Credit cost | Credit-loss provision expense ÷ average gross customer loans |
| Fee share | Net fee income ÷ total operating income |
| Leverage | Average total assets ÷ average equity |

### ROE decomposition (DuPont for banks)

```
ROE = (NII + Fees + Other income − Opex − Provisions) / Avg. assets   ×   NPAT / PBT   ×   Avg. assets / Avg. equity
       └──────────────── pre-tax ROA ────────────────┘                 └ tax retention ┘   └──── leverage ────┘
```

The year-on-year change in ROE is split into seven contributions using two-year averages of the other factors, so the contributions add up to the ROE change (checked in SQL).

### Classification of each bank (2025 vs 2024)

| Group | Rule |
|---|---|
| ROE fell | ROE down by more than 1 pp |
| Core operations | Largest positive contribution from net interest, fees or operating cost |
| Non-core income | Largest positive contribution from other income |
| Lower provisioning | Largest positive contribution from lower provisions |
| Leverage or tax | Largest positive contribution from leverage or tax |
| Mixed | Second-largest driver belongs to a different group and is within 0.5 pp of the largest |

**Peer groups** (total assets, end-2025): State-owned (VCB, BID, CTG) · Large private ≥ VND 800tn · Mid private VND 300–800tn · Small private < VND 300tn. Page 3 compares each bank with the **median of the other banks** in its group.

### Data quality checks
- Balance sheet: total assets = total liabilities + equity for every bank-year.
- Income statement: PBT = pre-provision profit − provisions; NPAT = PBT − tax.
- DuPont identity: rebuilt ROE = reported-basis ROE (difference < 0.02 pp).
- Bridge: sum of drivers = ROE change.
- A parsing bug (values shifting columns when a cell was empty) was found through the NCB checks and fixed.

## 7. Repository structure

```
vietnam-bank-roe-analysis/
├── README.md
├── python/parse_vietstock_paste.py
├── sql/01_create_raw.sql … 06_peer_groups.sql
├── powerbi/vn_bank_roe.pbip (+ .Report / .SemanticModel folders)
├── docs/reconciliation.md
└── images/   dashboard screenshots + PDF
```

## 8. How to reproduce

1. Copy each bank's *Kết quả kinh doanh* and *Báo cáo tình hình tài chính* pages from VietstockFinance (period = **Năm**) into `data/paste/<TICKER>_KQKD.txt` and `<TICKER>_CDKT.txt`.
2. `python python/parse_vietstock_paste.py` → `data/clean/vietstock_long.csv`.
3. Create a PostgreSQL database `vn_bank` and run `sql/01` → `sql/06` in order.
4. Open `powerbi/vn_bank_roe.pbip` and refresh.

## 9. Limitations

- Descriptive analysis of annual data; correlations (26 banks) are associations, not causes. Not investment advice.
- Consolidated statements include subsidiaries (consumer finance, securities) that raise NIM and credit cost for some banks.
- Self-computed NIM can differ from bank-reported NIM by up to ~0.2 pp because banks define earning assets differently; one definition is applied to all banks.
- NPL ratio, coverage and CASA (in the notes to the statements) are not yet included – credit cost is used as the risk proxy.
- The State-owned group has only three banks, so its peer median is the average of two banks.

## Author

**Quang Hoang Cong Minh** – Junior Business & Data Analyst · MSc Information Management, KU Leuven
Portfolio: https://quanghoang2412.notion.site/42d16e247c9d818ca8bfeee273e96a4e · GitHub: [QuangHoang2412](https://github.com/QuangHoang2412)
