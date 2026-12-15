# 2026-12-10 — Rosen ERA script, rerun after obsolete-code cleanup (v53)

Who: Andrea (with Claude). Follows `2026-12-10-04-rosen-script-v53-run10.md`.

Script saved 2026-12-10 20:43. Final output 165,144 rows, 1,805 studies.

Fixed and verified: HK0342 lat-long type now 2 parts; NN0512 Zengeza admin `Village` (no study left with admin
Unspecified); JO0096 control `No Fertilizers Applied`; no site column has a part-count mismatch.

New error: the last line of the duplicate-removal chain calls `setdiff()` with one argument, so the whole statement
fails and its removals (DM0025 duplicates, AC0138, EM1100; 64 rows) do not happen. AC0065 now keeps 7 Nitrogen Use
Efficiency (ARE Product) rows with no control value, because the AC0065 ARE Product filter and the Figure fix block were
both removed.

Still open: 6 test-line errors; last 3 writes go to shared folders; 9,263 exact-duplicate rows from raw ERA.

Docs updated: none (audit only).
