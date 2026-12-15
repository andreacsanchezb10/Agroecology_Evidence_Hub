# 2026-12-09 — Rosen ERA script, fixes verified (v53)

Who: Andrea (with Claude). Follows `2026-12-08-01-rosen-script-v53-recheck.md`.

Audited the script versions saved 2026-12-08 13:55 and 14:14.

- NN0489 block now runs (uses `C_out_year`/`T_out_year`). The 28 Crop Yield rows have mean and CV swapped back,
  years 2016/2017; the other 28 NN0489 Crop Yield rows are untouched. Negative SEs: 0 left. HK0007 T value filled.
- Capsicum/pepper renames (crop names ~L1017, products ~L2820) work in 9 studies. CJ0151 → "Hot Pepper Fresh
  Fruit" on all 96 rows, including the 24 Mg DM/ha yield rows (Andrea to confirm the dry rows).
- New products with no Product.Simple in the ontology: "Bell Pepper" (JO0140; AC0137's "Bell pepper" matches),
  "Pepper (Seed)" (AG0116; its product is a ".." list so the exact-match rule never fires).
- Obsolete blocks removed at 14:14 (Cattle-Camel, Pig/Goat fill, 4 chem renames, CJ0131, JO0188 x2, NN0376):
  final data identical to the 13:55 run, so the removal is safe.
- Still left: test lines ~L3125–3259 error; final writes (last 3 lines) go to shared folders, not Downloads;
  31 studies with blank title in `04_FOMD_screening`.
