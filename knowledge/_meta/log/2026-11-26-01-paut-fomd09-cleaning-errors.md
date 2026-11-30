2026-11-26 — **Ran `01.fomd09_cleaning.R` on `MD_Paut,_24_A glo_Sc` and listed the data errors; nothing fixed** —
no knowledge doc changed. By Andrea, with Claude.

**What was run.** The script, top to bottom, with R 4.3.1, every error and warning logged. The final
`write_csv` (line 453, which writes into the shared `01.fomd09_clean/` folder) was skipped. 45 of 46 verified
files combined. The full error list went to Andrea's Downloads as
`fomd09_cleaning_errors_MD_Paut_2026-11-26.md`. No workbook was touched.

**Things found and not fixed** (fixes belong in the extraction files, by the extractors):

- `09_FOMD_V3_JA_Jinge_24_Enhan_Jo.xlsm` was locked ("Permission denied"), so the column-consistency check
  stops and the study is missing from the combined data.
- `JA_Gebru_15_﻿Eval_Jo` carries an invisible U+FEFF inside its `study_id`. Joins on `study_id` will miss it.
- Excel drag-fill increments in six studies (Begam_24 maize variety Pioneer 3396→3431; Rajpu_19 JKM 189→197;
  Kabir_17 cauliflower density 27778→27812 with unit `plants/m`; ADHIK_91 crop-sequence text; Banti_15 DAP
  295→300; Santi_18 exp_design years).
- `row_status` is blank in all rows of 25 studies sitting in `01_verified_papers`.
- Script bugs in `01.fomd09_cleaning.R`: `outc_var_value_l/u` typo (lines 341–342), check strings that
  never match (lines 206, 319, 414). The `04_FOMD_screening` read in `add_fomd09_bibliographic()` type-guesses
  four columns as logical, so 1,403 cells after row 1,359 load as NA (not used by the script today).
