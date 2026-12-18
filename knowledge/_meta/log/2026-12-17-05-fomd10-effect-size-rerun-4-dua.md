2026-12-17 — Fifth check run of `04.fomd10_effect_size.R` (writes disabled), after Andrea decided that JA_Dua_17 LER uses only the 100% N sole crops as reference (the "0% N" row in `fun_ler_control_sets.R` is commented out) and rebuilt the Paut fomd10_clean file (15:16) — no docs updated.

- Decision (Andrea): Dua's 15 fertilised intercrops (60 to 97.5 kg N/ha) are compared only with sole crops at 100% N (potato 120, bean 50 kg N/ha). Against the unfertilised sole crops, the LER also counted the fertiliser effect (about 0.3 higher on every treatment).
- Verified: Dua now has 15 LER groups, each with 2 crops; LER 1.10 to 1.35; none NA. The 30 yield rows against the 0 kg N controls keep their yield effect sizes and have no LER id.
- Everything else is unchanged from the 14:27 run: same row counts, guard only JA_Mutig_11, SE recovery 419/195, sign correct, no group-CV extremes.
- Remaining errors: the dangling `select(` (lines 183–219) and the loose `filter(` (line 305). The `TO CHECK` notes on Dua at lines 223–224 are now out of date.
