2026-11-27 — **Second pass on MD_Jones_21 (cleaning + live pairing); a self-comparison, Arias_12 soil outcomes that never pair, Reda_05 treatments with no variance; nothing changed by Claude** — no knowledge doc changed.
By Andrea, with Claude. Full report in Andrea's Downloads (`fomd09_cleaning_review_MD_Jones_second_pass_2026-11-27.md`).

- Fixed since the first pass and checked on the data: Green_02 labels, Perfe_03 `time_raw`, the zero SEs, and N
  accepted as a control in `fun_pairing_CT.R`. Ichin_12 `out_year_end` is still 2009.
- Perry_16 C3 lists itself (col LM, rows 7, 12, 17, 22, 27), giving 5 pairs with effect 0. Proposed guard in
  `split_ct()`: also filter `out_comparison_treatment != practice_id`. Tested: removes exactly those 5 on Jones and
  changes nothing on Paut (Paut's Jinge_24 T1 lists itself too, but T rows are never read as controls).
- Arias_12 has one site per system, and Physical outcomes match on site, so its 36 soil comparisons never pair.
  Andrea to decide between one shared site in the workbook and skipping site matching for such studies.
- Reda_05: 29 Treatment Biomass Yield rows have no variance while the Controls have SE. `fun_cv_missing_calculation.R`
  then imputes both sides in 49 pairs. Andrea to check the paper.
- Pairing checks with nothing found: no Control row joined to two rows of one Treatment, no repeated pairs, no pair in
  two functions, no Mean vs Median inside a pair, and N never on the Treatment side. 706 of the 742 listed
  comparisons pair; the 36 missing are all Arias_12 soil.
