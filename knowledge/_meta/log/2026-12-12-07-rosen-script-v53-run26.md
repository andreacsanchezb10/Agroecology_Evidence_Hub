2026-12-12 — Rosen ERA v53 script run26 (Andrea's 19:27 version, new HK0258.1, HK0242, AC0070, AC0063 fertilizer blocks, select quick check fixed) — no docs updated

- First try on the 19:12 version stopped: AC0063 T_fert_inorganic_category default was TRUE~C_fert_inorganic_category, and the HK grepl("0N") also matched 60N and 120N. Andrea fixed both (TRUE~T_..., grepl("-0N$")).
- No R errors at all; the select(study_id, ...) quick check now runs (out_year commented out).
- Final file 164,931 rows x 300, no duplicate effect_size_id. Changes against run25 only in AC0063, AC0070, HK0242, HK0258.1.
- HK0258.1 and HK0242: only the -0N arms are "No Fertilizers Applied"; 60N and 120N arms stay Inorganic Fertilizer; SB arms blank.
- AC0070 CPM controls now Inorganic, Urea 200 kg/ha, 92 kg N/ha (same as CRFM). AC0063 control inorganic NPK 250 + Urea 92; treatment Inorganic and Organic Fertilizers with Biochar kept in T_fert_organic_category.
- Decision (Andrea, 12 Dec): the final two write_csv lines save into the shared folders on purpose; no longer flagged.
- Answer (Andrea, 12 Dec): JS0245 control and all treatments, the "-Zai" arms included, have zai pits; Zai Pits on both arms is correct.
