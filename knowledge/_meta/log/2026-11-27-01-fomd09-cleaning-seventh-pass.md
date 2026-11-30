2026-11-27 — **Seventh pass on `01.fomd09_cleaning.R` (MD_Paut); one small year-entry issue in Bhard_21; nothing changed by Claude** — no knowledge doc changed.
By Andrea, with Claude.

- Bhard_21 (`09_FOMD_V3_JA_Bhard_21_Optim_Ag.xlsm`, rows 3–8): the rabi seasons 2018–19 and 2019–20 are entered
  as `out_year` = 2018 and `out_year_start` = 2019 (cols MO/MP), with `out_year_end` blank. Bhaga_24 enters the
  same kind of season as `out_year_start`/`out_year_end`. Pairing is not affected (C and T carry the same values).
  Andrea fixed it the same day. `out_year` is now blank, rows 3–6 have start/end 2018–2019 and 2019–2020, and
  rows 7–8 (Benefit Cost Ratio) have 2018–2020.
- Checked with nothing found: full-row duplicates, non-numeric text in value columns, sample sizes that are not
  positive integers, years outside the study period, coordinates out of range, and units mixed within a
  subindicator. Ranja_21 runoff in mm and in % rainfall is fine because every pairing branch matches on
  `out_subindicator_unit`.
