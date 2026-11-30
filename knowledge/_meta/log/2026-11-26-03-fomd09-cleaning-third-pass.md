2026-11-26 — **Third pass on `01.fomd09_cleaning.R` (MD_Paut); one regression from entry 02's fix, duplicated
practice_ids found; nothing changed by Claude** — no knowledge doc changed. By Andrea, with Claude.

- Andrea added the `stopifnot()` checks and `fix_num_text()` after `combine_09FOMD_verified()`. The fix from
  entry 02 used `as.character()`, which writes 100000 as `1e+05` (110 cells: crop densities in Biswa_22,
  Dua_17, Ilaki_23, Priya_23; organic amount in Alvar_16). A corrected version using
  `format(..., scientific = FALSE)` was tested: 0 scientific cells, 0 numeric changes.
- `practice_id` is reused for different treatments inside one study. Alvar_16 has C3 and C4 twice (Excel rows
  6–7 fertilised, 9–10 unfertilised), with the same outcome, so T2 and T3 both compare to an ambiguous "C3".
  Saidi_08 restarts IDs in its PLER block (rows 19–58), but IDs are unique within each outcome, and pairing
  matches only within the same `out_subindicator`, so this is not a problem (Andrea, same day).
