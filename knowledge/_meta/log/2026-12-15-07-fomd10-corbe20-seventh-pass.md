# 2026-12-15-07 — Corbe_20 seventh pass (Gill_90 lists fixed)

Reran 01→04 for MA_Corbe_20_Limit_Na after Andrea's 13:29 save of the Gill_90 workbook. No new `!!! ERROR`
lines in 03 or 04.

- Gill_90: the lists are now in LM, and FB and LK are cleared. C6 lists T1 only in 1985 and 1986 (rows 16, 23) and
  T1..C1..C4 in 1984 (row 9). Row 9 `residues_subpractice01` (IO9) changed to Crop Residue Incorporation
  (Non N fixing), so in 1984 the residue-removed plots are treated as managed like at-planting. Gill_90 goes from
  6 effects (all self pairs) to 38 effects, with no self or mirror pairs. All listed pairs are paired, both
  overall and per year. Total 495 effects. The other five studies are unchanged.
- Left open on row 9: `residues_subpractice_raw` (IN9) still says residue removed at harvest, which contradicts
  IO9. `planting_method` (FK9) says Zero-tillage Planter, while C5 in the same year (FK8) is Drill Planter.
  With IO9 changed, C6 in 1984 matches C5 except for these raw fields, so its three 1984 effects repeat the C5
  comparisons on a second set of plots (Andrea's call whether to keep them).
