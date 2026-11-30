2026-11-27 — **First review of `01.fomd09_cleaning.R` on MD_Jones_21_A glo_Sc; natural habitats labelled N are never paired; nothing changed by Claude** — no knowledge doc changed.
By Andrea, with Claude. Full report in Andrea's Downloads (`fomd09_cleaning_review_MD_Jones_2026-11-27.md`).

- Arias_12, Glor_01 and Perfe_03 label natural habitats N1–N4 and store the comparisons on those rows.
  `fun_pairing_CT.R` and `02.fomd10_formating.R` take the control side with `grepl("C", practice_id)`, so
  these comparisons are silently dropped (33 rows; Glor_01 gives no pairs at all, because its C1–C3 have no
  comparison). The guide (§5.3) allows only C and T. Relabelling N as CN in the cleaning script fixes it
  (tested on the data). Andrea to choose between that and relabelling in the workbooks.
  Alternative tested the same day: change the 6 `grepl("C", practice_id)` filters in `fun_pairing_CT.R` to
  `grepl("^[CN]", practice_id)`. On Jones, pairs go from 1,178 to 1,243 with none lost (Glor_01 0 → 40,
  Arias_12 20 → 45). If N stays as a label, guide §5.3 needs updating. Andrea applied it to
  `fun_pairing_CT.R` the same day; on Paut it gives the same 2,307 pairs as before (Paut has only C and T ids).
- Perfe_03 `time_raw` (col AZ, rows 3–30) ends in a different year on almost every row (1998, 1999, 2009–2015),
  probably an Excel drag-fill; the paper is 1998. `time_raw` is a pairing key, so Perfe_03 gives only 4 pairs.
  With every year set to 1998 it gives 24 pairs, or 56 if N is also accepted.
- Green_02 swaps T1 (Inga) and T2 (Gliricidia) in rows 9, 10, 15 and 16.
- SE = 0 with a positive mean in 7 rows (Bossi_05, Khan_06_Manag, Khan_08). An SD of 0 counts as reported in
  `fun_cv_missing_calculation.R`. Ichin_12's `out_year_end` of 2009 is past the study end of 2008.
  Willi_11's T2→T1 comparison is never read (T rows are not used as controls).
- Fine: legacy renames, `new_verified/` holds identical copies that aren't read, and Reda_05's "Unespecified"
  is the drop-down spelling itself (typo in `09_look_up_levels`).
- Process note: during the seventh Paut pass (entry 2026-11-27-01) the runner saved its rds into the Hub
  folder, and the Paut checks read an older scratchpad copy. The stray file was moved out the same day. The
  Bhard_21 finding came from the raw workbook and stands.
