2026-12-11 — Rosen ERA v53 script, audit run16 (script saved 16:14) — no docs updated

- No new errors. The only remaining error is the select(study_id, ...) quick-check block (accepted, left on purpose).
- Year block now works: out_year, out_year_start and out_year_end are filled from out_comparison_id where all three were blank; rows with no year stay empty; no 99999; no start after end.
- out_year_start/out_year_end are now carried into the final 10_ file (taken from C_out_year_start/end).
- effect_size_id now prefixed "MD_Rosen_24_Effec_Sc_" at the end, after the AN0105 swap; no duplicates, no NA.
- CJ0095 C_varietal_crop_type now blank; JO0178 set to Hybrid on both arms.
- Final file same rows and columns as run15; only year columns, effect_size_id and C_varietal_crop_type changed.
- Still open: final writes go to shared folders; exact duplicate rows.
