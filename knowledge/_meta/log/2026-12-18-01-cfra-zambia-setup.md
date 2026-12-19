# 2026-12-18 — CFRA Zambia analysis set up

**Who:** Andrea (with Claude).

**What:** Adapted the Kenya deep-dive script to Zambia. The proposal is
`Downloads/02.cfra_analysis_ZAM_proposed.R` (Andrea's machine); it replaces
`02.FOMD/05.meta_analysis/idrc-cfra_analysis/02.cfra_analysis_ZAM.R` once Andrea moves it in.
It was test-run end to end with outputs sent to a scratch folder, not to `02.cfra_analysis/Zambia/`.

**Zambia archetype layers** (`idrc-cfra_analysis/archetypes/zam/`, four ADM2 `.gpkg`, 115 districts,
column `District`) have **no `Criteria_Met_Count` and no `ASAL_County`**, unlike Kenya. Each scores
districts differently: 1A, 1B and 1C carry a `Combined_Priority_Index` (0–100); 1D carries a
`Priority_Class` / `base_class` and a `community_garden_focus` flag. The script's `read_arc()` adds
`NAME_1`, `priority_class`, `priority_label` and `priority_score` so the shared `cfra_fun/` functions work
unchanged.

**Decisions (Andrea's):**
- High-priority districts, 1A, 1B, 1C: `Combined_Priority_Index > 60`.
- High-priority districts, 1D: Critical (≥80%) or High (50–80%) Priority class. The Community Garden
  Focus districts are all Low or No Core Priority, so they are not included (shown as an outline on the map).
- Neighbouring countries for the agro-ecological-zone extension: Tanzania and Malawi (the other
  neighbours have no comparisons in the CFRA data).
- 1D renamed "1D - School-linked fruit and vegetables" (was the Kenya label "Arid micro-gardens").

**Found, not fixed:**
- The district counts and hectares in `ArchetypesZambia0110.docx` (e.g. 1B 42 districts, 512,719 ha;
  1C 39 districts, 6,733,714 ha) do not match the Nov 6 `.gpkg` files; only 1D (1,487 schools in 48
  districts) matches. The report likely predates the layers.
- Only four strong-evidence cells (1A: 1, 1B: 3, all cereal productivity); 1C and 1D have none.
  In 1B, residue retention and agroforestry draw largely on the same alley-cropping trials.
