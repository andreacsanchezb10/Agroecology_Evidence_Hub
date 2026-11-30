2026-11-27 — **Fifth pass on MD_Jones_21 (practice classification and value metrics); Perry_16 totals, Giano_06 and Ogol_99 weeding coding; nothing changed by Claude** — no knowledge doc changed.
By Andrea, with Claude. Full report in Andrea's Downloads (`fomd09_cleaning_review_MD_Jones_fifth_pass_2026-11-27.md`).

- Jones workbooks unchanged since pass 4; 01.fomd09_cleaning.R line 352 fixed. Output differs only in 6 nutrient
  management labels (ontology update).
- Perry_16 Abundance (rows 3–7) is a Total with n = 8 for N1 and 31–32 for the others; lnRR of totals is off by 1.35
  for the 4 N1 pairs.
- Pest management practice is built only from the chem columns (`fun_analysis_practice.R`, `.DOMAIN_GROUPS`);
  weed_method is not read. Ogol_98 shows the coding convention (weeding in chem_subpractice01 too).
  Giano_06 IB says "Hand Weeding" (not in list; 8 effects unclassified). Ogol_99 T4/T9 "Unweeding" only in HX, so the
  weeded/unweeded contrast is not classified.
- Still open: Green_02 rarefaction SD (high), 180 effects without vi, Kapoo_08 debug block in 02.
