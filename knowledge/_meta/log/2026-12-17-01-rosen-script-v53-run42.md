# 2026-12-17 Rosen script run42 (ERA v53)

Ran Andrea's `added_to_10_MD_Rosen_24_Effec_Sc_new_2026.09.14.R` (saved 17 Dec 09:02). Only change since run41: the
CJ0039/CJ0014 negative-value flip (~L3896) now applies only to yield outcomes (`grepl("Yield", out_subindicator)`).

- Decision (Andrea): only yield outcomes are made positive; Nitrogen Agronomic Efficiency keeps its negative values.
- No R errors. Final file 164,089 rows x 300, same IDs as run41, effect_size_id unique.
- Verified: no negative yield values left in CJ0039/CJ0014; the 14 CJ0039 NAE rows are negative again, as in run40.
- Still open: one-sided fertilizer 10,532 rows in 117 studies (JS0234 Alley_M N arms 6 rows); exact duplicate rows
  8,981 extra copies in 109 studies (excluding AN0121's accepted 18).
