2026-12-17 — **Full run of 04.fomd10_effect_size.R after Andrea's fixes (writes disabled); nothing changed by Claude** — no knowledge doc changed.
By Andrea, with Claude.

- Applied and verified: text-first read (6 files incl. new Gelag_26, ids unique and kept at every step), SE to SD recovery with imputed n (419 C / 195 T), lnRR bias sign now `0.5*(cvT²/nT − cvC²/nC)`, LER n_crops_expected guard (hits only JA_Mutig_11, 8 rows).
- Still stops on the dangling `select(` after `fun_calculate_ler()` and the loose `filter(out_subpillar == "Efficiency")`.
- **Main open problem (28 Sep point 1, now measured):** zero means replaced by 0.0001 keep their SD, so their CV runs into thousands and drags group CVs up (Maize/Maize Crop Yield T CV ≈ 18). About 20k CV-route lnRR rows get a bias correction above 5 (max yi ≈ 4.7 million, JO0014). Keeping rows with a mean ≤ 0.0001 out of the CV averages (`filter(sd_was_reported, T_out_mean > 1e-4, C_out_mean > 1e-4)`) cut them to 129 in a test; decision is Andrea's.
- Not applied yet: `%in%` fix for zero means with NA effect type (32/36 means still lost), LM0279 LER rows still without `ler_comparison_id`.
