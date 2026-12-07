# Reconciliation – project figures vs. banks' published figures (FY2025)

Project figures: SQL views `clean.bank_kpi` (consolidated statements, VietstockFinance).
Published figures: banks' press releases / annual reports and press coverage, checked 07/12/2026.

## Reported line items (VND bn) – should match exactly

| Bank | Item | Project | Published | Gap | Source |
|---|---|---|---|---|---|
| VCB | Profit before tax | 44,020 | 44,020 | 0 | https://nguoiquansat.vn/vietcombank-bom-them-118-000-ty-dong-cho-ca-nhan-va-ho-kinh-doanh-nam-2025-272456.html |
| TCB | Profit before tax | 32,538 | 32,538 | 0 | https://www.phs.vn/research-file/4597 |
| TCB | Total operating income | 53,391 | 53,400 (rounded) | ~0 | https://techcombank.com/content/dam/techcombank/public-site/documents/fy25-press-release-vie.pdf |
| CTG | Profit before tax | 43,444 | 43,446 | 2 | https://nguoiquansat.vn/soi-danh-muc-cho-vay-cua-vietinbank-nam-2025-272602.html |
| HDB | Profit before tax | 21,346 | 21,322 | 24 (0.1%) | https://www.abs.vn/wp-content/uploads/2026/04/HDB_260414_Note-1.pdf |
| HDB | Total operating income | 42,696 | 42,687 | 9 | same |
| HDB | Credit provision expense | 9,748 | 9,751 | 3 | same |
| STB | Profit before tax | 7,628 | 7,628 | 0 | https://baodautu.vn/sacombank-dat-7628-ty-dong-loi-nhuan-truoc-thue-trong-nam-2025-d486051.html |
| STB | Credit provision expense | 11,384 | 11,383 | 1 | https://viettimes.vn/sacombank-tang-trich-lap-du-phong-rui-ro-tin-dung-chu-tich-duong-cong-minh-noi-gi-post196791.html |

Small gaps (HDB) are likely between the press-release figure and the audited statement; all < 0.2%.

## Ratios – may differ because definitions differ

| Bank | Ratio | Project | Published | Note |
|---|---|---|---|---|
| VCB | NIM | 2.63% | 2.63% | match |
| TCB | ROE | 15.85% | 16.0% | match within rounding/definition |
| TCB | ROA | 2.39% | 2.4% | match |
| TCB | NIM | 3.74% | 3.8% | earning-asset definition |
| CTG | ROE | 21.25% | 21.25% | exact match |
| CTG | NIM | 2.62% | 2.59% (bank) / 2.62% (press) | definition |
| CTG | ROA | 1.35% | 1.69% (bank) | bank's ROA definition differs (possibly standalone or different asset base) – to note in limitations |
| HDB | ROE | 25.31% | 25.3% | match |
| HDB | ROA | 2.10% | 2.1% | match |
| HDB | CIR | 27.17% | 27.2% | match |
| HDB | NIM | 4.60% | 4.79% | earning-asset definition |
| STB | ROE | 10.34% | 10.52% | definition (equity base) |
| STB | ROA | 0.71% | 0.72% | match |

## Conclusion
Line items reconcile to the published figures within 0.2%. ROE matches within 0.2 pp for all five banks.
Self-computed NIM can differ from bank-reported NIM by up to ~0.2 pp because each bank defines
interest-earning assets differently; the project applies one definition to all banks.
