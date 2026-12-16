# 2026-12-15-09 — Corbe_20 ninth pass (Gill_92 lists edited)

Reran 01→04 for MA_Corbe_20_Limit_Na after Andrea's 14:12 save of the Gill_92 workbook. The run now reads the live
ontology (13:22 save) read-only: the scratchpad copy was from 10:57, and copying it again was denied. No new `!!! ERROR` lines in 03 or 04.
The total is 510 effects (495 before), and only Gill_92 changed (118 → 133).

- **Fixed:** C10 "T5..T5..T6" became "T4..T5..T6" (rows 18 and 34). The repeated T5 had made duplicate C10-T5 effects
  (two copies in each year) and dropped C10-T4. Earlier passes missed this because no check looked for an ID repeated
  inside one list. A check for that has been added to the list of checks to run.
- **Open, row 13 (C8 1988):** out_comparison_treatment is blank, while row 29 (C8 1989) has C9..T4..T5..T6..C10,
  so C8 gives no effects in 1988.
- **Open, rows 5 and 21 (C3, LW block):** the new list C4..T1..T2..T3..C6 points to C6, which is CT+RR in the ELW
  weeding regime. The parallel ELW row C8 lists C10 (its own block's PEH), so C3 should probably list C5. As it
  stands, C3-C6 compares across the two weeding main plots.
