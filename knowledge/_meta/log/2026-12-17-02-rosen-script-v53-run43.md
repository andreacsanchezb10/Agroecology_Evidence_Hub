# 2026-12-17 Rosen script run43 (ERA v53)

Ran Andrea's `added_to_10_MD_Rosen_24_Effec_Sc_new_2026.09.14.R` (saved 17 Dec 09:39). Only change since run42: new block
(~L4163) setting `ler_comparison_id` from `out_comparison_id` for LM0279 Land Equivalent Ratio rows.

- One R error: L4163 "object 'ler_comparison_id' not found". The column does not exist yet at that point in the script
  (it is only added later with the missing fomd10 columns), so the block did nothing. Suggested fix: create it in the block
  with `if_else(..., out_comparison_id, NA_character_)`.
- Rest of the output is identical to run42 (164,089 x 300, same IDs).
- Noted for Andrea: LM0279 has 9 LER rows; several ler_value_total values are implausibly small for an LER
  (8.2e-5, 0.016, 0.045, 0.10).
- Still open: one-sided fertilizer 10,532 rows in 117 studies; exact duplicates 8,981 extra copies in 109 studies
  (excluding AN0121's accepted 18).

- Andrea checked LM0279 in the paper: the small values are real LERs. Not a problem.
