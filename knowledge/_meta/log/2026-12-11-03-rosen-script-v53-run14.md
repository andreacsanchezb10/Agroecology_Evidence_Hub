# 2026-12-11 — Rosen ERA script, rerun after AC0168, JO0154 and AN0105 changes (v53)

Who: Andrea (with Claude). Follows `2026-12-11-02-rosen-script-v53-run13.md`.

Script saved 2026-12-11 14:59. Final output 165,073 rows before the AN0105 swap; 165,065 rows in the final csv.

Fixed and verified: the L981/L987 `if_else` defaults (C_varietal_crop_trait/type now differ from run12 only for
CJ0095 and AC0168); the AN0105 LM0129 copy block removed; the test-line `paste()` and intercrop notes commented out.
AC0168 crop diversity, densities, varieties, intercrop and fertiliser codes and JO0154 varieties/intercrop work;
AC0168 WUE CC F0 control values 0.5 and 2.4 now 2.5 (9 rows).

New problems: the AC0168 MC Cp F1 fertiliser block (L1928–1950) runs before `C_fert_inorganic_type_amount_unit` is
created by the rename at ~L2025, so the whole block fails (MC Cp F1 stays without fertiliser). AN0105 Milk Yield id fix
leaves 115372 twice, because the xlsx stores 1.1 as `1.1000000000000001` and the text match on "1.1" misses.
The `Sheet1` line (L3854) still fails and blocks the added_to_10 write.

Still open: the `select(study_id, ...)` test block (L3631–3667); final writes to shared folders; 9,263 exact duplicates.

Docs updated: none (audit only).
