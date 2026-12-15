# 2026-12-09 — Rosen ERA script, audit after obsolete-code cleanup (v53)

Who: Andrea (with Claude). Follows `2026-12-09-01-rosen-script-v53-fixes-verified.md`.

Script saved 2026-12-09 12:48 (3,352 lines). Andrea removed the obsolete calls listed on 12-08 and fixed the
AG0116/JO0140 pepper names.

- Final data identical to the previous good run except the intended pepper changes (AG0116 "Pepper (Seed)" and
  JO0140 now "Bell pepper"; both now match the product ontology). Output still 166,198 rows × 300 columns.
- A first audit attempt failed because `01_FOMD_ontologies.xlsx` was saved by someone at 12:37 during the run
  ("zip file cannot be opened"). Lesson: when auditing, read frozen copies of the ontology, screening and `10_`
  workbooks, not the live files.
- Still open: test lines ~L3054–3188 error; last 3 writes go to shared folders; NN0247 T_intercrop asymmetry
  (C list includes NN0247, T list does not) leaves one row "Intercrop" + "Alleycropping"; data issues unchanged
  (21 studies with zero variance, 1,788 fertiliser amount/unit mismatches, 2,860 C = T rows, 31 blank titles,
  ontology gaps).
