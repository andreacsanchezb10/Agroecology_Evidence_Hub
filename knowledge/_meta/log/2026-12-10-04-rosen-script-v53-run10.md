# 2026-12-10 — Rosen ERA script, rerun after efficiency-outcome removal (v53)

Who: Andrea (with Claude). Follows `2026-12-10-01-rosen-script-v53-run9.md`.

Script saved 2026-12-10 20:07. It parses and runs; final output 165,073 rows, 1,803 studies.

Decision by Andrea: outcomes with no control mean are removed (Phosphorus Agronomic Efficiency, Nitrogen Use
Efficiency (PNB Product), Nitrogen Use Efficiency (ARE AGB), plus AC0065 and CJ0032/CJ0158/JO0065/JO0096 Nitrogen
Agronomic Efficiency). No row now has an empty C_out_value. AC0172, CJ0032 and CJ0123 leave the dataset completely.
C_fert_subpractice set to `No Fertilizers Applied` for CJ0039, CJ0158, CJ0187 (and CJ0123, now gone).

Made obsolete by that removal (0 rows affected): the AC0065 Figure 1b/3b block, the study-specific ARE AGB filter,
the new duplicate ids 116578–116674 and 117081–117092, the CJ0187 and CJ0123 duplicate filters, and the CJ0123 year rule.

Still open: residues `0.000()` (75 + 909 + 909 rows); HK0342 lat-long type has 1 part for 2 sites; NN0512 Zengeza
admin Unspecified; 9,263 exact-duplicate rows from raw ERA; JO0096 control fert blank; 6 test-line errors; last 3
writes go to shared folders.

Docs updated: none (audit only).
