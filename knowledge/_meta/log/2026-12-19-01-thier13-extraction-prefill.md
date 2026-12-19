2026-12-19 — JA_Thier_13_Maize_Fi (ss_id MA_Corbe_20_Limit_Na) pre-filled from the PDF, Tables 2 and 6 only, into
`%USERPROFILE%/Downloads/09_FOMD_JA_Thier_13_Maize_Fi_prefilled_2026.12.19.xlsm` (Andrea's Downloads; the extractor in
`03.extraction/AS/` was not touched). Not yet checked or moved. — no docs updated (no `sources/` doc exists for Corbeels).

Coding choices for the checker: arms per community CPM = C(2k-1), CAM = C(2k), CAML = Tk, control rows point to Tk in
`out_comparison_treatment` (same pattern as the verified Ngwira 2013 workbook). Table 2 coded `Crop Residue Yield` /
`Maize Stover` (stalk/straw ruling, T 29 Jul). Paper gives only LSD (P<0.05); `out_var_metric` = Unspecified and the LSD
written in `extraction_obs` of each row. Andrea to decide whether LSD should be stored differently.

Data quirks found, not fixed:
- The paper prints identical 2010 values for Linga and Matandika in Table 2 (5073/5651/5818, LSD 1214) and in Table 7
  (4866/6751/6581, LSD 580). Likely a copy error in the paper.
- Table 2 caption says residues were removed from CP plots; methods say they were buried under the new ridges.
- `added_to_06_MA_Corbe_20_Limit_Na.csv` uses Table 2 CAM biomass as next-season residue amounts; two differ from the
  PDF (Chipeni 2009: 3193 vs 3189; Malula 2011: 5235 vs 5232).
- The original extractor `AS/09_FOMD_JA_Thier_13_Maize_Fi.xlsm` holds two stray cells in row 3:
  `out_subindicator_unit` = `person-d/ha` and `crop_seq_subpractice01` (GH3) = `Agroforestry Fallow (N fixing)`.
  Both were removed in the Downloads copy only.
