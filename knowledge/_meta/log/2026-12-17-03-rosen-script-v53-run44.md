# 2026-12-17 Rosen script run44 (ERA v53)

Ran Andrea's `added_to_10_MD_Rosen_24_Effec_Sc_new_2026.09.14.R` (saved 17 Dec 09:59). Change since run43: the LM0279
`ler_comparison_id` block now uses `NA_character_` as the fallback (fixes the run43 "object not found" error).

- No R errors. Final file 164,089 x 300, same IDs as run43, effect_size_id unique.
- Verified: all 9 LM0279 LER rows now have ler_comparison_id = out_comparison_id; no other study has a value. Nothing
  else changed.
- Still open: one-sided fertilizer 10,532 rows in 117 studies (JS0234 Alley_M N arms 6 rows); exact duplicates 8,981
  extra copies in 109 studies (excluding AN0121's accepted 18).
