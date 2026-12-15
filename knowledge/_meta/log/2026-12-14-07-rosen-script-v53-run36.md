2026-12-14 — Rosen ERA v53 script run36 (Andrea's 13:00 version: postharvest date columns created early, effect_size_id kept as text, plain paste0 prefix) — no docs updated

- No R errors. Final file 164,085 rows x 300. No duplicate effect_size_id, no "1e+05", no "_NA", no spaces. JO0114 ids now e.g. MD_Rosen_24_Effec_Sc_68858_1; JS0291 id 100000.
- AG0123 now 32 rows: Table 1 22, Figure 5a 4, Figure 5b 6. The 74-ID block still runs before the same-date block and removes 8 Figure 5a and 6 Figure 5b same-date rows (122073, 122079, 122084, 122090, 122095, 122101, 122106, 122112; 122123, 122134, 122145, 122151, 122156, 122162).
- Figure 5a dates filled on the 4 kept rows (2014-05-29, 2014-12-03, 2015-02-12); Figure 5b dates not given yet.
- Fix: delete the 74-ID block; then 5a and 5b keep 12 rows each.
