# 2026-12-18 Rosen script: unknown site buffer check (ERA v53)

Asked to rerun and add unknown site buffers to the error list. Script (18 Dec 12:38), ontology and ERA/data fix files were
unchanged since run48, so no new run; checks applied to the run48 output.

- Unknown buffer: only NN0514.2 (18 rows; Burkina Faso, Fada N'Gourma "Unspecified", Banfora 5000). NN0514.1 (same paper,
  same sites and coordinates) has 5000..5000. Suggested adding `study_id=="NN0514.2"&C_site_buffer=="Unspecified..5000"~"5000..5000"`
  to the site-buffer case_when (~L636).
- Zambia, Ethiopia, Kenya: no unknown buffers (1,648 / 16,021 / 9,994 rows).
- Lat-long type "Missing" on 161,419 of 164,131 rows: ERA_data_short_v53.csv has site_latlong_type blank for all 166,223
  rows, so this comes from the source, not the script. Not a script error.
- Other errors unchanged from run48 (L2137 View(mismatch_report); one-sided fertilizer 10,532 / 117; exact dups 8,981 / 109).
