2026-12-14 — **First pass of the fomd09/fomd10 chain on MA_Corbe_20_Limit_Na; 27 listed comparisons do not pair; nothing changed by Claude** — no knowledge doc changed.
By Andrea, with Claude. Full report in Andrea's Downloads (`fomd09_cleaning_review_MA_Corbe_20_first_pass_2026-12-14.md`).

- 6 workbooks, 326 rows; 323 effects. Fixes tested on a scratch copy give 360 effects and 234/234 listed comparisons paired.
- McHug_07: exp_design (pairing key) has per-plot text in the Kremt 2004 split-plot rows → 24 comparisons lost; C7/C8 rows lack season.
- Thier_13_Conse Fig 3 carbon: bio_func_group holds the comparison list (blocks pairing); Mg/ha 0–30 cm coded as Soil Organic Carbon, should be Soil Carbon Stocks; 2005 rows predate time_year_start 2006.
- Mesfi_05: "…" (U+2026) instead of ".." in the C1 list; conventional-tillage 6 Mg rows labelled T3 (duplicate id).
- New pattern: 72 comparison lists typed on T rows (5 of 6 Corbe studies; none in Paut/Jones/Sanch) are ignored by fun_pairing_CT.R (^[CN] only). Decision for Andrea.
- Self-pair guard in split_ct() (proposed 2026-11-27-03) still not applied; Gill_92 C5 and Mesfi C1 list themselves.
- Only Thier_13_Integ reports variance (SED, converted correctly); Maize CVs are imputed from it alone (C 0.55, T 0.76).
