2026-12-12 — Rosen ERA v53 script run25 (Andrea's 18:14 version, NJ0014 ^Ridges fix, new DK0045, EO0016, AG0048, JS0245 water harvesting and JS0011 harvest blocks) — no docs updated

- No new R errors; only the accepted select(study_id, ...) quick check (now L3945).
- Final file 164,931 rows x 300, no duplicate effect_size_id, no "Structure Structure" cells. Changes against run24 only in NJ0014, DK0045, EO0016, AG0048, JS0245, JS0011.
- NJ0014 tied-ridges rows back to "Tied Ridges". DK0045, EO0016 (Bunds to Tied Ridges), AG0048 controls now "No Water Harvesting Structure". JS0011 control harvest blanked on 153 rows.
- Question to Andrea: JS0245 now "Zai Pits" on both arms of all 5 rows, including the "0N-Zai" control and the "30N-Zai" and "60N-Zai" treatments. ERA wrote "-Zai" for arms without pits and "+Zai" for arms with pits; run24 had Zai Pits only on the "+Zai" treatments.
- One stray Rscript launched by mistake during setup was killed within seconds (it pointed at an old scratch run folder, nothing in the project touched).
- Decision (Andrea, 12 Dec): the final two write_csv lines (L4237, L4239) save into the shared 04.added_to_06 and 02.fomd10_formated folders on purpose; no longer flagged.
