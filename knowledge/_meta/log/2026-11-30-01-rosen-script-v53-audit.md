2026-11-30 — **Audit of `added_to_10_MD_Rosen_24_Effec_Sc_new_2026.09.14.R` against ERA v53** (Andrea's request:
run it, list the dataset errors, list the code made obsolete by fixes at source). Nothing in the script or any data
folder was changed. The script was run from a copy with every write redirected to a scratch folder.

**Method.** Each top-level statement was run in turn and diffed (rows removed, cells changed). Every
`apply_replace_in_cols()` call and every `case_when` branch / `filter()` was counted separately. A fix that changes
0 cells on v53 is obsolete. v53 in: 166,223 rows / 1,808 studies. Out after the script's filters: 166,198.

**Script bugs that change current data**
- L2395–2402 (water harvesting): `TRUE ~ T_watharv_subpractice` inside the `C_` mutate copies T into C on every
  row. 6,364 rows / 81 studies lose their control label (e.g. "No Water Harvesting" → "Ridge & Furrow").
- L1306–1338 (agroforestry LM0264, HK0261, NN0241, NN0247, JO0177): `c("HK0261","NN0241",,"NN0247")` at L1327 is an
  R error, so the whole statement is skipped and ~400 rows keep the old labels.
- L1453 and L1463 repeat `"NA..NA..NA.." → "NA..NA..NA..NA"`, writing "NANA"/"NANANA" into fert N/P/K
  (e.g. JS0070, NN0484, JO0065), which then flows into the `_amount_unit` columns.
- L1058 and L1063 both run `"Unspecified" → "Unspecified Breed"`: 1,970 C / 1,967 T rows read "Unspecified Breed Breed".
- L2552: the "Pratylenchus thornei" bio_func_group rule runs before L2827 fixes the "Paratylenchus" spelling,
  so AC0082's 56 rows end with no bio_func_group.
- L3454–3460 write straight into `04.added_to_06…/` and `02.fomd10_formated/` (golden rule 1).
- L3163, L3218–3300: leftover scratch statements that error (undefined objects, `md.era.short.clean1`).

**Data errors still in v53** — NM0081 residues P "0.1; 0.1;" with 3 units (the L1940 fix no longer matches the new
format); 26 studies with fert amount/unit length mismatches (`mismatch_report`, 1,788 rows); 57 negative SEs
(NJ0122, AN0014, NN0489, DK0073, CJ0187, NJ0092; abs()'d at L3085); zero variances 222 C / 197 T rows in 13
studies; 2,888 rows with C == T; crops not in the ontology (Fallow, Unknown Plant, Other Fuel, Seed) and products
(Black Pepper Seed, Cookstove, Other Fuel); 6 subindicators with no `domain` (11,038 rows, mostly Feed Intake) and
23 with no `effect_size_type` (ontology gaps, Lolita's).

**Obsolete on v53 (0 cells changed)** — 42 replacement calls (all 15 residue label renames at L1874, chem
"Growth Promot*"/"Mechanical"/"()", ph, irrig "..."/" + "/"APRI", planting "..."/"NA", intercrop "&", watharv "; ",
crop "Cattle-Camel…", 10 product renames at L2827, some only shadowed by an earlier rename), and the branches
for EM1044 site_type/site_admin, CJ0131 chem, JO0188 residues and watharv, NN0376 product, the Pig/Goat animal
fill (L893), the crop variety fill (L674), `fill_buffer_by_group` (L477), the residue whitespace strip (L1892),
L2518–2519 (a regex with `fixed = TRUE`, never matched), and the first of the two DK0069 rules (L2047).
