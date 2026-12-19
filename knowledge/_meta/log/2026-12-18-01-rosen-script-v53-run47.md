# 2026-12-18 Rosen script run47 (ERA v53)

Ran Andrea's `added_to_10_MD_Rosen_24_Effec_Sc_new_2026.09.14.R` (saved 18 Dec 12:08). Changes since run46: mismatch_report
creation commented out (L2135); new `ERA/data/HK0240.xlsx` (49 rows, 300 cols) read and added to the AN0105/JO0114 `fix` block.

Errors:
- L2137 `View(mismatch_report)`: object not found (creation line commented out, View line still active).
- L4394 HK0240.xlsx "zip file cannot be opened" (file locked, Excel was running with it open; a plain copy reads fine).
  Knock-on: L4400 HK0240 not found, so `fix` was not rebuilt; L4407 bind_rows(fix) then hit base R's `fix()` function.
  Result: AN0105 and JO0114 were NOT replaced (164,363 rows, +274 vs run46; 92 JO0114 suffix IDs gone; exact dups 9,067).
Problems in the HK0240 block itself, seen in the xlsx (for when the file opens):
- filter still drops only AN0105/JO0114, so the 7 old HK0240 rows would stay next to the 49 new ones.
- 42 of the 49 xlsx IDs (9999..) are NJ0110 IDs in the data; 7 match HK0240's own. Duplicate IDs would result.
- xlsx IDs already carry the MD_Rosen_24_Effec_Sc_ prefix (needs the same sub() as JO0114).
Still open: one-sided fertilizer 10,532 rows in 117 studies; exact duplicates (8,981 in run46).
