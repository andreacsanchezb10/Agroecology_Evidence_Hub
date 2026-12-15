2026-12-12 — Rosen ERA v53 script, audit run21 (script saved 13:12) — no docs updated

- Multi-year out_year split works: 12,532 rows in 118 studies moved to out_year_start/out_year_end (EO0131 now 2007/2008); no multi-year out_year left.
- DK0011 treatment variety, JS0278 FBP water harvesting, NJ0057 tillage, EO0131 tillage, AN0078 Dup rows removed (18 rows): all work. Final file 164,931 rows, no duplicate IDs.
- Open: NJ0057 "Ripping" line uses grepl("RP -") with a space, so RP rows keep T water harvesting blank.
- Open: JS0278 helper-column cleanup lines were deleted, so 7 helper columns stay in md.era.short.clean (final 10_ file unaffected).
- Accepted: select(study_id, ...) quick-check error (L3860). Still open: final writes to shared folders; exact duplicates.
