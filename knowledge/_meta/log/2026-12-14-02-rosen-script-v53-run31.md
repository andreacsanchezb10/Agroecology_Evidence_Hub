2026-12-14 — Rosen ERA v53 script run31 (Andrea's 09:48 version, AN0105/JO0114 replacement on md.era.short.clean, new JO0094 Gross Margin block) — no docs updated

- Errors: L3685 "object 'fomd10.clean' not found" (JO0094 dedup should use md.era.short.clean); L4241 "object 'md.era.clean' not found" (prefix line still before md.era.clean is created).
- Final file 164,665 rows x 300; no effect_size_id has the prefix; 89 duplicate effect_size_id, all JO0114.
- AN0105 14 fixed rows in place. JO0114 now 92 rows from ERA/data/JO0114.xlsx (was 358), classified by the ontology step (Product Yield, Productivity, Agronomic), but only 3 distinct ids (68798, 68799, 68858).
- JO0094: 11 rows recoded Gross Return to Gross Margin; the duplicate Gross Return removal did not run.
- Andrea asked to drop 110 NM0110 crop-yield effect sizes (80502 to 80630 with gaps); code given, all 110 ids checked in NM0110 only.
