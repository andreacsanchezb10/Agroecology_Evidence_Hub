2026-12-14 — **First pass of the fomd09/fomd10 chain on MA_Sanch_22_Finan_Ec; 3 data items in Swink_97; nothing changed by Claude** — no knowledge doc changed.
By Andrea, with Claude. Full report in Andrea's Downloads (`fomd09_cleaning_review_MA_Sanch_22_first_pass_2026-12-14.md`).

- 4 workbooks (Husso_22, Mideg_10, Swink_97, TerAv_19), 135 rows; 105 pairs and effects; all 84 listed comparisons pair.
- Husso_22, Mideg_10 and TerAv_19 use the old column names (outc_var_value_l, ler_value_product01, ler_var_total); the legacy rename map in `fun_fomd09_verified_combined.R` handles them.
- Swink_97: Net Return years 3–5 repeat year 2 (projected for NPV; 4 identical SMD effects); out_npv_discount_rate holds discount factors 0.833–0.402 instead of 20 (%); out_year_start holds "year 1"–"year 5".
- Gross Margin, Net Return, NPV and Return to Labour are SMD in the ontology, so negative Mideg_10 margins are handled; 25 SMD rows and 54 lnRR variances are empty because the papers report no variance.
- Runner note: the live ontology was locked (open in Excel); the run read a copy by redirecting readxl inside its namespace.
