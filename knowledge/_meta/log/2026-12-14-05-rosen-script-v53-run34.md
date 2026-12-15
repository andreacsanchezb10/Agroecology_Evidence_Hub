2026-12-14 — Rosen ERA v53 script run34 (Andrea's 11:22 version: AG0123 Abundance recode, 74 more rows removed, same-date keep and postharvest dates) — no docs updated

- Error at L3763: object 'C_postharvest_date_start' not found. The column does not exist in md.era.short.clean at that point (it is only added as an empty schema column at the end), so the whole same-date keep and date statement did not run.
- Result: AG0123 52 rows; Figures 5a (12) and 5b (18) are what the 74-ID list left, which mostly compare control and treatment from different dates (ERA crossed every control date with every treatment date). No dates filled.
- AG0123 Numbers rows recoded to Abundance, bio_func_group Pests, products Sitophilus zeamais (5a) and Tribolium castaneum (5b); ontology columns follow.
- Fix given: delete the 74-ID block; write the date columns as if_else(..., ag_date, NA_character_).
- Still open: "MD_Rosen_24_Effec_Sc_1e+05" (JS0291); 89 duplicate effect_size_id in JO0114 (JO0114.xlsx has 3 ids for 92 rows).
