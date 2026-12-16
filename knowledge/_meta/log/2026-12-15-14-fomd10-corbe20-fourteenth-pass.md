# 2026-12-15-14 — Corbe_20 fourteenth pass (Thier_13 edits)

Reran 01→04 for MA_Corbe_20_Limit_Na after Andrea's saves of Thier_13_Conse (15:02), Thier_13_Integ (15:10) and
`02.fomd10_formating.R` (15:11, its exploration blocks now point at the Thier studies). There are no new errors.
The total is 501 effects (499 before).

- Thier_13_Conse: `out_season_start` filled ("October") on the 2010 Soil Carbon Stocks T1 row, so C1-T1 and C2-T1
  for 2010 now pair (+2 effects, 84 → 86).
- Thier_13_Integ: C3 removed from the Balaka 2008 lists (no C3 row that year). Effects are unchanged (160).
- Open, Thier_13_Integ Barue 2008: rows 37 (C1, "C3..T1"), 38 (C2, "C1..C3..T1..C4..C5") and 40 (C4, "C3..C5..T1")
  still list C3, but Barue has no C3 row in 2008. These are the 3 rows in 02's `missing_yield_focal`.
- Lesson: both gaps showed up in 02's own unpaired tables (`missing_context`, `missing_yield_focal`) in earlier
  runs, but my c13 check works per study and subindicator, so a pair present in another year or site hides the gap.
  From now on, read those 02 tables on every pass.
