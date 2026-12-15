# 2026-12-11 — Rosen ERA script, rerun with the year-fill block (v53)

Who: Andrea (with Claude). Follows `2026-12-11-03-rosen-script-v53-run14.md`.

Script saved 2026-12-11 15:47. 165,073 rows before the AN0105 swap; final csv 165,065 rows, no duplicate ids.

Fixed and verified: AC0168 MC Cp F1 fertiliser block now runs (moved after the rename); AN0105 Milk Yield ids
115370–115373; `added_to_10` is written again.

New problem: the year-fill block (~L3691–3727) uses `out_year_start` / `out_year_end`, which do not exist in
md.era.short.clean (only `C_`/`T_out_year_start/end`, identical in all rows), treats blanks as NA although
`out_year` is "" (108,680 rows), and its check lines use `df$`. It fails, so no year is filled. Found while testing:
the 10_ schema keeps `out_year_start`/`out_year_end`, not the `C_`/`T_` versions, so the 12,225 start/end years
ERA gives are dropped in the final file (only AN0105 has them). A corrected block that copies C_out_year_start/end
into out_year_start/end and fills from `out_comparison_id` was tested: rows with no year fall from 96,970 to 18,199
(mostly ERA `99999` / "Unspecified Time").

Still open: CJ0095 `C_varietal_crop_type` still `Hybrid` (L986 runs after the new blank at L980); final writes to
shared folders; 9,263 exact duplicates.

Docs updated: none (audit only).
