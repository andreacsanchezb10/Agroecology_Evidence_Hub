2026-11-27 — **Eighth pass on MD_Jones_21 (yield system, partial LER, LER, yield CV imputation); Bossi_05 rotation gets LER values; nothing changed by Claude** — no knowledge doc changed.
By Andrea, with Claude. Full report in Andrea's Downloads (`fomd09_cleaning_review_MD_Jones_eighth_pass_2026-11-27.md`).

- No data or code change since pass 7.
- Any yield row with values in the product slots goes to the partial LER branch (`is_focal_row()` checks only
  out_value_product0*, pler_value_product0* and ler_value_total). Bossi_05 (maize after an 18-month Tephrosia fallow, a
  rotation) stores the fallow biomass in product slot 2, so it gets 4 LERs of 1.05–2.32 (LER = maize pLER, no sole
  Tephrosia). Moving the maize yield to out_value and clearing the slots (rows 45–52) sends the 4 pairs to the focal
  branch with the same lnRR (tested).
- Yield focal pairs always match on product; imputed yield CVs come from the same crop pair.
- Still open: Ogol_99 row 10, Perry_16 totals, 180 effects without vi, Kapoo_08 debug block.
