# 2026-12-10 — Rosen ERA v53, rows with inorganic fertiliser in T and blank C_fert_subpractice

Who: Andrea (with Claude). Data is the run9 output of `added_to_10_MD_Rosen_24_Effec_Sc_new_2026.09.14.R`.

Found 124 studies where T_fert_subpractice includes `Inorganic Fertilizer` and C_fert_subpractice is blank.
In 122 of them both arms share a background fertiliser (`background_fert_subpractice`, mostly P and K) and C has no
other fertiliser. So the control is "background only", not "no fertiliser". ERA is inconsistent here, because other
rows with a background fertiliser use C = `No Fertilizers Applied`. How to code these is Andrea's decision (not made yet).
The other 2 studies (JO0120, CJ0131) have pooled controls that mix fertilised and unfertilised treatments.

Lists in Andrea's Downloads: `rosen_v53_T_inorganic_C_fert_blank_rows.csv`, `rosen_v53_T_inorganic_C_fert_blank_studies.csv`.

Docs updated: none.
