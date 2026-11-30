2026-11-26 — **Second-pass review of `01.fomd09_cleaning.R` (MD_Paut); code issues found, nothing changed** —
no knowledge doc changed. By Andrea, with Claude.

**Corrections to entry 01 of today.** Three data findings in the first report were wrong and were removed
from the Downloads report: `Mt/ha` is a valid option in `01_suboutcome_units`; the "variance type with no
value" rows store the value in `out_var_value_product0x`, `_l/_u`, `pler_*` or `ler_var_value_total`;
`NA[0(NA)]` is what `add_fomd09_chem()` writes for "No … Applied" rows.

**Found and not fixed** (code changes shared with Andrea as text):

- `read_excel(col_types = "text")` turns numeric cells into 17-digit text (`19.600000000000001`,
  `557.70000000000005`). It affects about 4,100 cells in 43 studies and flows into every combined string
  column. Numbers are right when converted back, but `== "19.6"` style checks fail. Rounding to 15
  significant digits right after `combine_09FOMD_verified()` was tested: 0 numeric changes.
- `add_fomd09_weed()` and `add_fomd09_varietal()` overwrite their input columns, so running the line twice in
  an interactive session nests the result (`2(2(total))`, `Maize(Maize(SC627))`). Idempotent versions were
  tested.
- The verified-papers folder was being edited during the session: row counts changed between runs
  (2,092 → 2,095 → 2,127) and the Jinge_24 file was readable in one read and locked in the next.
- Country repeats (`Uganda..Uganda`) are not a problem: `dedupe_country()` handles them downstream in
  `02.fomd10_formating.R` and `03.fomd10_cleaning.R`.
