2026-12-11 — Rosen ERA v53 script, audit run18 (script saved 17:36) — no docs updated

- Ontology now uses "No Water Harvesting Structure" (ontology saved 16:57); the script replaces "No Water Harvesting" with it.
- That replace (apply_replace_in_cols, fixed text) also hits NJ0057 cells already set to the new term, giving "No Water Harvesting Structure Structure" in 44 rows. Flagged to Andrea.
- DK0030 (UU and UM rows = untilled, now No or Zero Tillage) and EO0103 (T Conventional Tillage, fert codes) blocks work.
- Only remaining R error is the accepted select(study_id, ...) quick check (now L3703). Final file 165,045 rows, no duplicate IDs.
- Still open: final writes go to shared folders; exact duplicate rows.
