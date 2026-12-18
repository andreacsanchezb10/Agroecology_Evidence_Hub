# 2026-12-16 Rosen script run41 (ERA v53)

Ran Andrea's `added_to_10_MD_Rosen_24_Effec_Sc_new_2026.09.14.R` (saved 16 Dec 18:34). The only change since run40 is the new
block (~L3895) that makes negative C/T outcome values positive for CJ0039 and CJ0014.

- No R errors. Final file 164,089 rows x 300 columns, same IDs as run40, effect_size_id unique.
- Changed vs run40: only C_out_value (33 rows) and T_out_value (9 rows) in CJ0039/CJ0014.
- Flagged to Andrea: CJ0039 Nitrogen Agronomic Efficiency rows were also flipped. NAE can be truly negative
  (yield below the unfertilized control), so flipping changes the result. The crop yield negatives (-0.04, -0.06) are
  near-zero values, likely digitizing noise, and may be better set to 0 than flipped. Her decision.
- Still open: one-sided fertilizer 10,532 rows in 117 studies (JS0234 Alley_M N arms 6 rows); exact duplicate rows
  8,981 extra copies in 109 studies (excluding AN0121's accepted 18).
