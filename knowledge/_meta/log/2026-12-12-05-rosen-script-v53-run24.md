2026-12-12 — Rosen ERA v53 script run24 (Andrea's 17:18 version, new EO0131, NJ0014, NJ0096 and AG0007 blocks) — no docs updated

- First try on the 15:06 version stopped after the diff showed `&&` in the NJ0096 C intercrop line and NJ0014 writing "No Water Harvesting Structure" before the replace; Andrea fixed both (17:18).
- No new R errors; only the accepted select(study_id, ...) quick check (now L3922).
- Final file 164,931 rows x 300, no duplicate effect_size_id, no "Structure Structure" cells. Changes against run23 only in NJ0014, NJ0096, AG0007.
- Open: the NJ0014 grepl("Ridges") also matches "Tied-ridges", so 16 rows that were "Tied Ridges" in run23 are now "Ridge & Furrow". Suggested matching "^Ridges" instead.
- NJ0096 C intercrop on sole maize rows now Monoculture (was blank); AG0007 control and Compaction/Mulching arms now No or Zero Tillage.
