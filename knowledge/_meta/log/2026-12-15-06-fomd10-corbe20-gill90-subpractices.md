# 2026-12-15-06 — Corbe_20 Gill_90 subpractice review of the intended pairs

Read-only review of `09_FOMD_V3_JA_Gill,_90_Wheat_So.xlsm` (12:06 save) for MA_Corbe_20_Limit_Na. Andrea asked
which subpractices differ in each intended comparison (the lists she typed in FB, which still need to go into LM).

Findings, not fixed (Andrea to decide):

- **C6 (residue removed) changes design between years.** The three row blocks are years by `out_year_start` (MP):
  rows 3–9 = 1984, 10–16 = 1985, 17–23 = 1986. In 1984 C6 is managed as at-planting tillage (Conventional),
  in 1985 and 1986 it is zero tillage. So the single-factor residue comparison is C6 vs C5 in 1984 and C6 vs T1
  in 1985–86; the other C6 pairs mix tillage and residue.
- **Herbicide differs between arms in 1984 and 1985.** T1 and C1 (and C6 in 1985) get Roundup plus the base
  herbicide; the other arms do not. All arms get Stomp only in 1986. From the paper; noted, not flagged.
- **T1 residue coding.** `residues_subpractice01` (IO3, IO10, IO17) is "Crop Residue Unresolved (Non N fixing)",
  which the ontology defines as unknown fate, but the raw text says residue left on the surface. Possible
  alternative "Mulch Herb (Non N fixing)"; asked, not changed.

The workbook and the ontology were locked at times today; reads fell back to the scratchpad ontology copy.
