# 2026-12-10 — Rosen ERA script, rerun after setdiff fix (v53)

Who: Andrea (with Claude). Follows `2026-12-10-05-rosen-script-v53-run11.md`.

Script saved 2026-12-10 21:13. Final output 165,073 rows, 1,803 studies. No new errors.

Verified: duplicate-removal chain runs again (DM0025 duplicates, AC0138, EM1100 removed); AC0065 keeps only its
20 Crop Yield rows; no row has an empty C_out_value; SA0007 blank fertiliser now `No Fertilizers Applied` (C 190 cells,
T 40 cells; the 12 rows with a manure control and residue-only treatment read correctly); no site part-count mismatch.

Still open: 6 test-line errors (~L3272–3406); last 3 writes go to shared folders; 9,263 exact-duplicate rows from raw ERA.

Docs updated: none (audit only).
