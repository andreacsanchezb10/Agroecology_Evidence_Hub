2026-11-27 — **Fourth pass on MD_Jones_21, first full 01→04 run on Jones; Green_02 rarefaction SD dominates weights, 180 effects without variance; nothing changed by Claude** — no knowledge doc changed.
By Andrea, with Claude. Full report in Andrea's Downloads (`fomd09_cleaning_review_MD_Jones_fourth_pass_2026-11-27.md`).

- Andrea has commented out the site columns for Physical in `pairing_spec_cols` (fun_pairing_CT.R, 13:46). On the
  current data this adds only the 36 Arias_12 pairs; Paut and Ogol_99 are unchanged. The split_ct self guard was not
  adopted; Perry_16 was fixed in the data instead.
- Jones runs through 02, 03 and 04 with all 1,332 pairs kept to the effect size file (no loss, no duplicate ids).
- Green_02 rarefied richness (rows 3–8) records the rarefaction SD of a single estimate as SD with n ≈ 100, so it is
  divided by n again: 11 pairs hold 81.6% of the Jones weight. Recording it as SE drops that to 4.7%.
- 180 effects have yi but vi NA: Physical and Economics have no CV rule (60), and Biodiversity groups with no reported
  SD (120). Rows without a rule use escalc ROM without the small-sample correction. Andrea's call.
- 02.fomd10_formating.R lines 226–236 (Kapoo_08 C9 vs T3 debug block) errors on Jones.
- Process note: 01_FOMD_ontologies.xlsx could not be opened by R at ~15:00 (locked, valid zip); the run used a
  scratch copy. The runner for 02–04 is `runchain.R` in the session scratchpad and redirects every read/write.
