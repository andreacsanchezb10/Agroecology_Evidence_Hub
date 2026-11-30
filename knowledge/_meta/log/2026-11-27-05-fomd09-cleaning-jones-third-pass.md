2026-11-27 — **Third pass on MD_Jones_21 (values inside the pairs); zero means, Ogol_99 error-bar SEs, a zero IQR, a wrong unit, a stale check line; nothing changed by Claude** — no knowledge doc changed.
By Andrea, with Claude. Full report in Andrea's Downloads (`fomd09_cleaning_review_MD_Jones_third_pass_2026-11-27.md`).

- Fixed by Andrea since pass 2 and checked: Perry_16 self comparison, Arias_12 soil pairing, Ogol_99 site labels,
  23 of 29 Reda_05 SEs. All 732 listed comparisons now pair (1,316 pairs).
- 13 pairs with a mean of 0 or 0.01 (Glor_01, Armbr_07, Bruni_18, Siles_08, Khan_06_Manag) give lnRR of -6.7 to
  -11.4 through the 0.0001 constant; all other pairs lie within ±4.5. Zero handling is Andrea's call.
- Ogol_99 Crop Yield out_var_value (LQ rows 10–15) sits just above the mean in all rows, i.e. error bar tops; CV ≈ 6.
- Bruni_18 T2 IQR 1–1 and 0–0 gives SD 0, counted as a reported CV (4 pairs).
- Bossi_05 SOC unit "proportion" with values up to 26.75.
- 01.fomd09_cleaning.R line 352 checks the pre-rename names outc_var_value_l/u and prints NULL.
- Reda_05 still has 6 Treatment Biomass Yield rows without variance.
