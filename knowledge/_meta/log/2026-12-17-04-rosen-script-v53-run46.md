# 2026-12-17 Rosen script run46 (ERA v53)

Ran Andrea's `added_to_10_MD_Rosen_24_Effec_Sc_new_2026.09.14.R` (saved 17 Dec 13:37). Change since run44: new AC0158
block (~L4059) converting the Crop Yield and Biomass Yield means from Mg/ha to kg/ha (x1000) and setting the unit to kg/ha,
to match the variances that were already in kg/ha. (run45 was stopped because the script changed mid-run; the 13:36
version had a parse error at L4062, fixed in 13:37.)

- No R errors. Final file 164,089 x 300, same IDs as run44, effect_size_id unique.
- Verified: AC0158 yield rows now 9800/9671 and 18105/17827 kg/ha with variances 853/645 and 1722/1205; Soil Total
  Nitrogen rows untouched. Nothing else changed.
- Still open: one-sided fertilizer 10,532 rows in 117 studies (JS0234 Alley_M N arms 6 rows); exact duplicates 8,981
  extra copies in 109 studies (excluding AN0121's accepted 18).
