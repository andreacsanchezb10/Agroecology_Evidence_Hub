# 2026-12-10 — Rosen ERA v53, exact duplicate rows

Who: Andrea (with Claude). Data is the run9 output of `added_to_10_MD_Rosen_24_Effec_Sc_new_2026.09.14.R`.

ERA v53 has 10,039 rows in 116 studies that are identical in every column except `effect_size_id`. All of them are
already duplicated in the raw `ERA_data_short_v53.csv`; the script creates none. The largest are EO0131, DK0037, NM0035,
JO0063, AG0035, CJ0123 and CJ0187. CJ0123 has 450 rows (90 distinct, each repeated 5 times). CJ0187's Phosphorus
Agronomic Efficiency rows are repeated 7 times. Whether to drop them all with one generic rule is Andrea's decision (not made yet).

Lists in Andrea's Downloads: `rosen_v53_exact_duplicate_rows_by_study.csv`, `rosen_v53_exact_duplicate_rows.csv`.

Docs updated: none. Candidate for `sources/ERA/` open issues.
