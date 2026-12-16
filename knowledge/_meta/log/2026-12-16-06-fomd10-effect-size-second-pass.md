2026-12-16 — **Second review of 04.fomd10_effect_size.R on today's five 03.fomd10_clean files; nothing changed by Claude** — no knowledge doc changed.
By Andrea, with Claude. Full report in Andrea's Downloads (`fomd10_effect_size_review_second_pass_2026-12-16.md`).

- The script currently stops at the read step. `harmonize_col_types()` agrees on spec guesses but `col_guess()` re-guesses per file, so Paut `C_out_sample_size` reads as character ("Unspecified"). Same cause silently turns Rosen LM0279 `ler_value_total` (9 values) into NA. Reading all as character and converting the numeric columns fixes it; only "Unspecified"/"Unespecified" text exists.
- Open, not fixed: JA_Mutig_11 single pLER taken as total LER (8 rows); 419 Rosen SE rows with "Unspecified" n get the group CV; 3 both-negative and 41 one-negative LRR means; LM0279 LER rows lack `ler_comparison_id`; 32/36 zero means set to NA when effect type is NA; LER effect repeated per crop row.
- 28 Sep issues (bias sign, raw CV averaging, dangling pipes, reported n in escalc) still open.
