2026-12-12 — Rosen ERA v53 script, audit run20 (script saved 11:20) — no docs updated

- NJ0057 "Structure Structure" fixed. DK0067, NJ0010 (48 rows removed), NJ0123 and AN0078 blocks work. Final file 164,949 rows, no duplicate IDs.
- JS0278 SE block: SE values reach the data (50 rows), but bind_rows sits before the helper-column cleanup, so setcolorder fails (L3719) and 7 helper columns stay in md.era.short.clean. Fix given (move bind below setorder).
- JS0278 water-harvesting lines still say study_id=="NJ0123" and "Flat tillage"; they change nothing. FBP vs FBP row has both arms blank.
- NJ0057: T tillage branch for flat rows tests C_subpractice_description_raw, so it never matches (T stays blank). Control coded Zero Tillage on RP rows but Conventional on the others; asked Andrea.
- AN0078 "**Dup bunds+trench" rows now get T No Water Harvesting Structure; asked Andrea.
- Remaining accepted error: select(study_id, ...) quick check (L3868). Still open: final writes to shared folders; exact duplicates.
