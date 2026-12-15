2026-12-11 — Rosen ERA v53 script, audit run17 (script saved 16:58) — no docs updated

- No new R errors; only the accepted select(study_id, ...) quick-check error remains (now L3674).
- New NJ0060 filter removes 20 rows (Conv tillage vs fert levels, No fert vs planting basins / rip line); final file 165,045 rows.
- New NJ0057 block: writes C_watharv_subpractice = "No Water Harvesting Structure", which is not an ontology term (ontology has "No Water Harvesting"); flagged to Andrea.
- NJ0057 control tillage set to "No or Zero Tillage" for RP rows while the control is "Flat cultivated land"; Andrea confirmed: flat land is zero tillage in the paper, code is correct. TR rows lost T "Conventional Tillage" (both arms blank now).
- Still open: final writes go to shared folders; exact duplicate rows.
