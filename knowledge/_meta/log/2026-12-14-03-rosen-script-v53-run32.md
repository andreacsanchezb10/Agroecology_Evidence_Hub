2026-12-14 — Rosen ERA v53 script run32 (Andrea's 10:20 version: JO0094 dedup on md.era.short.clean, NM0110 353 rows removed, prefix moved to the end) — no docs updated

- No R errors. Final file 164,301 rows x 300; all ids prefixed once.
- NM0110 now 43 rows (353 removed as listed). JO0094 now 88 rows (11 duplicate Gross Return removed, no exact duplicates left). AN0105 14 fixed rows; JO0114 92 rows from the xlsx.
- New bug: effect_size_id is numeric in md.era.short.clean, so paste0 writes 100000 as "MD_Rosen_24_Effec_Sc_1e+05" (JS0291, 1 row). Fix: format(effect_size_id, scientific = FALSE, trim = TRUE) inside the paste0.
- Still open: 89 duplicate effect_size_id, all JO0114 (ERA/data/JO0114.xlsx has 3 ids for 92 rows).
- Andrea asked to drop 122 AG0123 Pest & Pathogen (Losses) effect sizes; code given, all checked in AG0123 only (126 rows stay).
