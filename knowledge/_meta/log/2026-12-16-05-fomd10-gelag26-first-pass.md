2026-12-16 — First review pass of MA_Gelag_26_Globa_Un (4 workbooks, Adame_25, Siles_06, Tigra_18, Yengw_18). Ran 01 to 04 in a scratchpad. Chain runs with only the known exploration errors, 02 unpaired tables empty, no self, mirror or repeated-id pairs. Three workbook issues found and reported to Andrea, nothing changed by Claude.
- Tigra_18 practice_id (column BE) is blank in rows 7 to 26 (Shannon-Wiener, SOM, total N, available P, soil moisture). These rows are dropped from pairing, so 15 comparisons are lost and only the Abundance block pairs.
- Adame_25 study_id (column B, rows 3 to 38) reads "JA_Adame_25_Effec_" while the screening sheet has "JA_Adame_25_Effec_Ap" (row 2293). Bibliography (authors, year, journal, doi) does not join.
- Siles_06 Crop Yield 1998 and 2004 (rows 81, 82, 105, 106) swap the meaning of C1 and C2 (C1 fertilised, C2 unfertilised, the reverse of every other year and outcome), so the C2 vs C1 comparison flips direction in those two years.
- Not flagged as errors. Siles_06 zero abundances become LRR near 11 through the zero replacement (Andrea's method). Tigra_18 uses one grouped SEM of 53 for all arms, as reported.
No docs updated.
