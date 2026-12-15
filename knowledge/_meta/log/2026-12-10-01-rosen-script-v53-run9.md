# 2026-12-10 — Rosen ERA script, rerun after site and AC0065 fixes (v53)

Who: Andrea (with Claude). Follows `2026-12-09-03-rosen-script-v53-site-fixes-audit.md`.

Script snapshot taken 2026-12-10 (3,601 lines). It parses and runs; output went to the scratchpad, not to shared folders.

Verified working: AC0065 (Figures 1b and 3b each get one filled row, 1a/1c/3a/3c removed); AC0172 empty rows removed;
LER `C_out_value = 1` on 9 LM0279 rows; site fixes for AG0005, AG0034, AN0067, DK0007, JO0085, LM0103, LM0265,
NN0165, NN0514.1 and the nine `Researcher Managed & Research Facility` studies; new removals (DM0025 duplicate yield
rows, AC0138, EM1100) and DM0025 years 2014–2017. Titles are now filled for all studies (the screening sheet was updated).

Still open: residues `0.00` / `0.000` single-value lines (75 C_residues_N, 909 C/T_residues_P rows still show `0.000()`);
2 leftover AC0065 Figure 3b rows with no control; HK0342 lat-long type has 1 part for 2 sites; NN0512 Zengeza admin
Unspecified; 44 studies with C_site_type Unspecified; 13 studies with lat-long type Unspecified; leftover test lines
(6 errors, ~L3289–3423); last 3 writes go to shared folders (L3594–3600).

Docs updated: none (audit only).
