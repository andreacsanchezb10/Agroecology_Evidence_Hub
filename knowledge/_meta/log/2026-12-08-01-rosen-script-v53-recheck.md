# 2026-12-08 — Rosen ERA script, third audit run (v53)

Who: Andrea (with Claude). Follows `2026-11-30-01-rosen-script-v53-audit.md`.

Script `added_to_10_MD_Rosen_24_Effec_Sc_new_2026.09.14.R` unchanged since 2026-11-30 19:00. Rerun because
`04_FOMD_screening.xlsx` was updated on 2026-12-08 and was unreadable in the previous run.

- Screening workbook read correctly this time. Title join (L81) works; year/journal/doi fixes for EO0027,
  NJ0032 and EO0057 now apply. No other change in the final data compared with the 30 Nov run.
- Still open in the script: NN0489 block (L3053–3085) errors with "object 'out_year' not found", so negative
  SEs and HK0007 stay unfixed. The CJ0151 product fix (~L2794) matches 0 rows because the value is
  "Chili..Hot Peppers" by then. Leftover test lines L3148–3285 still error.
- Data gap found: 31 ERA studies (status I in `04_FOMD_screening`) have an empty `title` cell, e.g. JO1011,
  DM0025, NM0038, NN0461, AC0101/0103/0106/0135/0137, CJ0016/0052/0146, SA0059.1–.3, NN0137.1–.4.
  Not a code bug; titles need filling in the screening sheet.
- Note: `read_xlsx` on the screening workbook fails with "zip file cannot be opened" whenever it is open in
  Excel; copy the file or close it first.
