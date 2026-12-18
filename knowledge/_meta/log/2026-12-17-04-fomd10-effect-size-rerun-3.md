2026-12-17 — Fourth check run of `04.fomd10_effect_size.R` (writes disabled), after Andrea added the zero-placeholder filter (`T_out_mean > 1e-4, C_out_mean > 1e-4`) to both Step 2 CV averages, fixed `all_of`, and updated the Rosen fomd10_clean file (14:24) — no docs updated.

- Remaining errors: only the dangling `select(` (lines 183–219) and the loose `filter(` (line 305).
- Rosen now has about 500 fewer rows than the 12:00 run (Rosen update). Ids are unique and the id set is the same at every step.
- Pass: LER guard hits only JA_Mutig_11 (8); SE recovery 419 C / 195 T; bias sign correct; Gelag all yi.
- LM0279 now has `ler_comparison_id` on all 9 rows and gets Log LER yi (vi NA, no variance reported).
- AC0158 fixed: CVs now about 0.07–0.10.
- Group-CV extremes are gone: no CV-route row with a correction above 5 uses a group CV (127 left, all own CV; 45 of them with a 0.0001 mean, mostly NN0528 and JO0014). Treatment group CV max is 10.2 (median 0.87).
- |yi| > 5 now 2,095 (was about 16k). Of these, 1,421 LRR rows have a 0.0001 placeholder mean on one side, so the raw ratio itself is huge. This is the zero-handling question within lnRR, which is Andrea's call.
- Still not applied: the `%in%` zero-mean fix (32 C / 36 T, all rows without effect type, so no effect for now).
