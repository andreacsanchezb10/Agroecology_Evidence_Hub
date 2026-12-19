# 2026-12-18 Rosen script run48 (ERA v53)

Ran Andrea's `added_to_10_MD_Rosen_24_Effec_Sc_new_2026.09.14.R` (saved 18 Dec 12:38). Changes since run47: HK0240 IDs
get `_HK0240` suffix (prefix stripped first) and HK0240 is dropped before `bind_rows(fix)`. HK0240.xlsx was closed and opens.

- One R error: L2137 `View(mismatch_report)` (object commented out above; no effect on the data).
- Final file 164,131 x 300 (= run46 164,089 - 7 old HK0240 rows + 49 new). effect_size_id unique, no double prefix.
- HK0240: 49 rows (35 Labour Person Hours, 7 BCR, 7 NPV), IDs like MD_Rosen_24_Effec_Sc_9999_HK0240, no exact dups.
  NJ0110 untouched. AN0105/JO0114 replaced correctly again. No other column changed vs run46.
- Still open: one-sided fertilizer 10,532 rows in 117 studies (JS0234 6 rows); exact duplicates 8,981 extra copies in
  109 studies (excluding AN0121's accepted 18).
